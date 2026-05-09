module Api
  module V1
    module Auth
      class RegistrationsController < Devise::RegistrationsController
        include RackSessionFix
        respond_to :json
        skip_before_action :authenticate_api_v1_user!, only: [ :create ], raise: false

        private

        def sign_up_params
          params.require(:user).permit(:email, :password, :name)
        end

        def respond_with(resource, _opts = {})
          if resource.persisted?
            render json: {
              data: {
                id:             resource.id,
                email:          resource.email,
                name:           resource.name,
                points_balance: resource.points_balance
              },
              message: "Account created successfully"
            }, status: :created
          else
            render json: {
              error:   "Registration failed",
              details: resource.errors.full_messages
            }, status: :unprocessable_entity
          end
        end
      end
    end
  end
end
