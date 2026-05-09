module Api
  module V1
    module Auth
      class SessionsController < Devise::SessionsController
        include RackSessionFix
        respond_to :json
        skip_before_action :authenticate_api_v1_user!, only: [ :create ], raise: false
        skip_before_action :verify_signed_out_user, raise: false

        def create
          user = User.find_by(email: sign_in_params[:email].to_s.downcase.strip)

          if user.nil?
            return render json: { error: "Invalid email or password" }, status: :unauthorized
          end

          if user.access_locked?
            return render json: locked_response(user), status: :locked
          end

          # valid_for_authentication? wraps valid_password? and handles
          # increment, lock, and reset automatically via Devise::Lockable
          authenticated = user.valid_for_authentication? do
            user.valid_password?(sign_in_params[:password])
          end

          if authenticated
            sign_in(resource_name, user)
            render json: {
              data: {
                id:             user.id,
                email:          user.email,
                name:           user.name,
                points_balance: user.points_balance
              },
              message: "Logged in successfully"
            }, status: :ok

          else
            # can add rate limit option here with rack attack

            user.reload

            if user.access_locked?
              render json: locked_response(user), status: :locked
            else
              attempts_left = Devise.maximum_attempts - user.failed_attempts
              render json: {
                error:         "Invalid email or password",
                attempts_left: [ attempts_left, 0 ].max
              }, status: :unauthorized
            end
          end
        end

        def destroy
          signed_out = (Devise.sign_out_all_scopes ? sign_out : sign_out(resource_name))
          render json: {
            message: signed_out ? "Logged out successfully" : "Nothing to log out"
          }, status: :ok
        end

        private

        def sign_in_params
          params.require(:user).permit(:email, :password)
        end

        def locked_response(user)
          if Devise.unlock_strategy == :time && user.locked_at.present?
            unlock_at    = user.locked_at + Devise.unlock_in
            seconds_left = [ (unlock_at - Time.current).ceil, 0 ].max
            {
              error:      "Account locked due to too many failed attempts",
              locked_at:  user.locked_at,
              unlock_at:  unlock_at,
              retry_in:   seconds_left
            }
          else
            {
              error:     "Account locked due to too many failed attempts",
              locked_at: user.locked_at
            }
          end
        end
      end
    end
  end
end
