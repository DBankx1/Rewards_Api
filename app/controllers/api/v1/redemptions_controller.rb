module Api
  module V1
    class RedemptionsController < BaseController
      def index
        if params[:status].present? && !Redemption.statuses.key?(params[:status])
          return render_bad_request(message: "Invalid status: #{params[:status]}")
        end

        scope = current_api_v1_user.redemptions.history.includes(:reward)
        scope = scope.where(status: params[:status]) if params[:status].present?

        pagy, redemptions = pagy(:offset, scope, limit: params.fetch(:per_page, 20))
        render_list(data: redemptions.map { |r| redemption_summary(r) }, meta: pagination_meta(pagy))
      end

      def create
        reward = Reward.find(redemption_params[:reward_id])

        result = Redemptions::CreateService.call(
          user: current_api_v1_user,
          reward: reward,
          idempotency_key: redemption_params.fetch(:idempotency_key, SecureRandom.uuid)
        )

        if result.success?
          render_created(data: result.redemption)
        else
          render_error(code: result.error_code || "REDEMPTION_FAILED", message: result.error, status: :unprocessable_entity)
        end
      end

      def show
        redemption = current_api_v1_user.redemptions.find(params[:id])
        render_success(data: redemption_summary(redemption))
      end

      private

      def redemption_summary(redemption)
        redemption.as_json(except: :idempotency_key).merge("reward_name" => redemption.reward.name)
      end

      def redemption_params
        params.require(:redemption).permit(:reward_id, :idempotency_key)
      end
    end
  end
end
