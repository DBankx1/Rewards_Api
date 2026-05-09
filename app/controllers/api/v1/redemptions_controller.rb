module Api
  module V1
    class RedemptionsController < BaseController
      def index
        pagy, redemptions = pagy(:offset,
          current_api_v1_user.redemptions.history.includes(:reward),
          limit: params.fetch(:per_page, 20)
        )
        render_success(data: redemptions, meta: pagination_meta(pagy))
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
        render_success(data: redemption)
      end

      private

      def redemption_params
        params.require(:redemption).permit(:reward_id, :idempotency_key)
      end
    end
  end
end
