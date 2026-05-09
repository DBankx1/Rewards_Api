module Api
  module V1
    class RewardsController < BaseController
      def index
        rewards = Reward.available
                        .includes(:category)
        rewards = rewards.by_category(params[:category_id]) if params[:category_id].present?
        rewards = rewards.search(params[:q])                 if params[:q].present?
        rewards = rewards.cost_between(params[:min_cost], params[:max_cost]) if params[:min_cost] && params[:max_cost]
        rewards = rewards.sorted_by(params[:sort_by], params[:sort_dir] || "asc")

        pagy, rewards = pagy(:offset, rewards, limit: params.fetch(:per_page, 20))

        render json: {
          data: rewards,
          meta: pagination_meta(pagy)
        }
      end

      def show
        reward = Reward.available.find(params[:id])
        render json: reward
      end
    end
  end
end
