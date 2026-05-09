module Api
  module V1
    class CategoriesController < BaseController
      def index
        pagy, categories = pagy(:offset, Category.active, limit: params.fetch(:per_page, 20))
        render_success(data: categories, meta: pagination_meta(pagy))
      end

      def show
        category = Category.active.find(params[:id])
        render_success(data: category)
      end
    end
  end
end
