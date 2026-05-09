module Api
  module V1
    module Auth
      class RegistrationsController < Devise::RegistrationsController
        include RackSessionFix
        include ApiResponse

        respond_to :json
        skip_before_action :authenticate_api_v1_user!, only: [ :create ], raise: false

        private

        def sign_up_params
          params.require(:user).permit(:email, :password, :name)
        end

        def respond_with(resource, _opts = {})
          if resource.persisted?
            render_created(
              data: {
                id:             resource.id,
                email:          resource.email,
                name:           resource.name,
                points_balance: resource.points_balance
              },
              message: "Account created successfully"
            )
          else
            render_validation_error(resource, message: "Registration failed")
          end
        end
      end
    end
  end
end
