module AuthenticationHelper
  def authenticate_user(user)
    post "/api/v1/auth/sign_in", params: { user: { email: user.email, password: "password123" } }
    token = response.headers["Authorization"]
    { "Authorization" => token } if token
  end
end

RSpec.configure do |config|
  config.include AuthenticationHelper, type: :request
end
