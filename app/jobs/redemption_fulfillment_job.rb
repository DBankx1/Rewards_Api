class RedemptionFulfillmentJob < ApplicationJob
  queue_as :redemptions
  retry_on StandardError, wait: :polynomially_longer, attempts: 3

  def perform(redemption_id)
    redemption = Redemption.find(redemption_id)

    return if redemption.status_completed?

    ActiveRecord::Base.transaction do
      # can add fufillment logic here to either send_email or call third party api
      redemption.update!(
        status:       :completed,
        processed_at: Time.current
      )
    end

  rescue ActiveRecord::RecordNotFound
    Rails.logger.error("RedemptionFulfillmentJob: Redemption #{redemption_id} not found")
  rescue => e
    redemption&.update(status: :failed, failed_at: Time.current, failure_reason: e.message)
    raise
  end
end
