module Api
  module V1
    class BaseController < ApplicationController
      include Pagy::Method
      include ApiResponse

      before_action :authenticate_api_v1_user!

      rescue_from ActiveRecord::RecordNotFound do |e|
        render_error(code: "NOT_FOUND", message: e.message, status: :not_found)
      end

      rescue_from ActionController::ParameterMissing do |e|
        render_error(code: "BAD_REQUEST", message: e.message, status: :bad_request)
      end

      private

      def current_api_v1_user
        @current_api_v1_user ||= super
      end

      def pagination_meta(pagy)
        { current_page: pagy.page, total_pages: pagy.pages, total_count: pagy.count, per_page: pagy.limit }
      end
    end
  end
end
