module Api
  module V1
    module Users
      class ProfilesController < Api::V1::BaseController
        def show
          render_success(data: current_api_v1_user)
        end
      end
    end
  end
end
