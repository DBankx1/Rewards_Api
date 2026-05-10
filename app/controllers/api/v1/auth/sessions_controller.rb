module Api
  module V1
    module Auth
      class SessionsController < Devise::SessionsController
        include RackSessionFix
        include ApiResponse

        respond_to :json
        skip_before_action :authenticate_api_v1_user!, only: [ :create ], raise: false
        skip_before_action :verify_signed_out_user, raise: false

        def create
          user = User.find_by(email: sign_in_params[:email].to_s.downcase.strip)

          if user.nil?
            return render_unauthorized(message: "Invalid email or password")
          end

          if user.access_locked?
            return render_locked_error(user)
          end

          authenticated = user.valid_for_authentication? do
            user.valid_password?(sign_in_params[:password])
          end

          if authenticated
            sign_in(resource_name, user)
            render_success(
              data: {
                id:             user.id,
                email:          user.email,
                name:           user.name,
                points_balance: user.points_balance
              },
              message: "Logged in successfully"
            )

          else

            user.reload

            if user.access_locked?
              render_locked_error(user)
            else
              attempts_left = Devise.maximum_attempts - user.failed_attempts
              render_error(
                code: "INVALID_CREDENTIALS",
                message: "Invalid email or password",
                details: { attempts_left: [ attempts_left, 0 ].max },
                status: :unauthorized
              )
            end
          end
        end

        def destroy
          # Non-raising authenticate so Warden has an active user to sign out.
          # sign_out returns false for stateless JWT unless we authenticate first.
          warden.authenticate(scope: resource_name)
          signed_out = (Devise.sign_out_all_scopes ? sign_out : sign_out(resource_name))
          render_success(message: signed_out ? "Logged out successfully" : "Nothing to log out")
        end

        private

        def sign_in_params
          params.require(:user).permit(:email, :password)
        end

        def render_locked_error(user)
          if Devise.unlock_strategy == :time && user.locked_at.present?
            unlock_at    = user.locked_at + Devise.unlock_in
            seconds_left = [ (unlock_at - Time.current).ceil, 0 ].max
            render_error(
              code: "ACCOUNT_LOCKED",
              message: "Account locked due to too many failed attempts",
              details: {
                locked_at: user.locked_at,
                unlock_at: unlock_at,
                retry_in: seconds_left
              },
              status: :locked
            )
          else
            render_error(
              code: "ACCOUNT_LOCKED",
              message: "Account locked due to too many failed attempts",
              details: { locked_at: user.locked_at },
              status: :locked
            )
          end
        end
      end
    end
  end
end
