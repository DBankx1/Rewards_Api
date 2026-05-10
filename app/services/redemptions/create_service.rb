module Redemptions
  class CreateService < ApplicationService
    Result = Struct.new(:success?, :redemption, :error, :error_code, keyword_init: true)

    def initialize(user:, reward:, idempotency_key:)
      @user            = user
      @reward          = reward
      @idempotency_key = idempotency_key
    end

    def call
      existing = Redemption.find_by(idempotency_key: @idempotency_key)
      return Result.new(success?: existing.status_completed?, redemption: existing, error: existing.failure_reason, error_code: existing.status_completed? ? nil : "PREVIOUS_FAILURE") if existing

      redemption = nil

      ActiveRecord::Base.transaction do
        @user.with_lock do
          validate_redemption!

          redemption = Redemption.create!(
            user:             @user,
            reward:           @reward,
            status:           :pending,
            points_cost:      @reward.points_cost,
            idempotency_key:  @idempotency_key
          )

          deduct_points!(redemption)
          decrement_stock!

          redemption.update!(status: :processing)
        end
      end

      # Enqueue async fulfillment AFTER the transaction commits
      RedemptionFulfillmentJob.perform_later(redemption.id)

      Result.new(success?: true, redemption: redemption.reload, error: nil, error_code: nil)

    rescue AccountLockedError, InsufficientPointsError, RewardUnavailableError => e
      error_code = case e
                   when AccountLockedError      then "ACCOUNT_LOCKED"
                   when InsufficientPointsError then "INSUFFICIENT_POINTS"
                   when RewardUnavailableError  then "REWARD_UNAVAILABLE"
                   end
      Result.new(success?: false, redemption: nil, error: e.message, error_code: error_code)
    rescue ActiveRecord::RecordInvalid => e
      Result.new(success?: false, redemption: nil, error: e.message, error_code: "VALIDATION_ERROR")
    end

    private

    def validate_redemption!
      # Account lock check must come first — a locked user must not redeem even with a live JWT
      raise AccountLockedError,      "Account is locked"    if @user.access_locked?
      raise InsufficientPointsError, "Insufficient points" unless @user.sufficient_points?(@reward.points_cost)
    end

    def deduct_points!(redemption)
      new_balance = @user.points_balance - @reward.points_cost

      @user.update!(points_balance: new_balance)

      PointLedger.create!(
        user:             @user,
        redemption:       redemption,
        transaction_type: :redeemed,
        amount:           -@reward.points_cost,
        balance_after:    new_balance,
        description:      "Redeemed: #{@reward.name}"
      )
    end

    # Availability check lives inside the reward lock so that status and stock are read
    # from a fresh DB snapshot under exclusive access, preventing a TOCTOU race where
    # another thread could exhaust stock between our check and the decrement.
    def decrement_stock!
      @reward.with_lock do
        raise RewardUnavailableError, "Reward is unavailable" unless @reward.status_active? && @reward.in_stock?
        return if @reward.stock_quantity.nil?

        @reward.decrement!(:stock_quantity)
        @reward.update!(status: :out_of_stock) if @reward.stock_quantity.zero?
      end
    end
  end

  AccountLockedError      = Class.new(StandardError)
  InsufficientPointsError = Class.new(StandardError)
  RewardUnavailableError  = Class.new(StandardError)
end
