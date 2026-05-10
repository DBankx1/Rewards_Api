require "rails_helper"

RSpec.describe "Api::V1::Auth::Sessions", type: :request do
  let!(:user) { create(:user) }
  let(:valid_params)   { { user: { email: user.email, password: "password123" } } }
  let(:invalid_params) { { user: { email: user.email, password: "wrongpassword" } } }

  describe "POST /api/v1/auth/sign_in" do
    context "with valid credentials" do
      before { post "/api/v1/auth/sign_in", params: valid_params }

      it "returns ok" do
        expect(response).to have_http_status(:ok)
      end

      it "returns a JWT token in the Authorization header" do
        expect(response.headers["Authorization"]).to be_present
        expect(response.headers["Authorization"]).to start_with("Bearer ")
      end

      it "returns user data in the response body" do
        data = JSON.parse(response.body)["data"]
        expect(data["id"]).to eq(user.id)
        expect(data["email"]).to eq(user.email)
        expect(data["name"]).to eq(user.name)
        expect(data["points_balance"]).to eq(user.points_balance)
      end

      it "returns a success message" do
        expect(JSON.parse(response.body)["message"]).to eq("Logged in successfully")
      end

      it "resets failed_attempts on the user" do
        user.update!(failed_attempts: 2)
        post "/api/v1/auth/sign_in", params: valid_params
        expect(user.reload.failed_attempts).to eq(0)
      end
    end

    context "with an invalid password" do
      before { post "/api/v1/auth/sign_in", params: invalid_params }

      it "returns unauthorized" do
        expect(response).to have_http_status(:unauthorized)
      end

      it "returns INVALID_CREDENTIALS error code" do
        expect(JSON.parse(response.body)["error"]["code"]).to eq("INVALID_CREDENTIALS")
      end

      it "does not return a JWT token" do
        expect(response.headers["Authorization"]).to be_nil
      end

      it "includes remaining attempts in the response details" do
        details = JSON.parse(response.body)["error"]["details"]
        expect(details["attempts_left"]).to be_present
      end

      it "increments failed_attempts on the user" do
        expect { post "/api/v1/auth/sign_in", params: invalid_params }
          .to change { user.reload.failed_attempts }.by(1)
      end
    end

    context "with an unknown email" do
      before { post "/api/v1/auth/sign_in", params: { user: { email: "nobody@example.com", password: "whatever" } } }

      it "returns unauthorized" do
        expect(response).to have_http_status(:unauthorized)
      end

      it "returns a generic error message (no account enumeration)" do
        expect(JSON.parse(response.body)["error"]["message"]).to eq("Invalid email or password")
      end

      it "does not return a JWT token" do
        expect(response.headers["Authorization"]).to be_nil
      end
    end

    context "with a locked account" do
      # locked_at within the 30-minute unlock window makes access_locked? return true
      let!(:locked_user) { create(:user, locked_at: 1.minute.ago, failed_attempts: 5) }

      before { post "/api/v1/auth/sign_in", params: { user: { email: locked_user.email, password: "password123" } } }

      it "returns locked status (423)" do
        expect(response).to have_http_status(:locked)
      end

      it "returns ACCOUNT_LOCKED error code" do
        expect(JSON.parse(response.body)["error"]["code"]).to eq("ACCOUNT_LOCKED")
      end

      it "returns lock timing details" do
        details = JSON.parse(response.body)["error"]["details"]
        expect(details["locked_at"]).to be_present
        expect(details["unlock_at"]).to be_present
        expect(details["retry_in"]).to be >= 0
      end

      it "does not return a JWT token" do
        expect(response.headers["Authorization"]).to be_nil
      end
    end

    context "when failed attempts reach the lockout threshold" do
      it "locks the account after maximum_attempts failures" do
        Devise.maximum_attempts.times do
          post "/api/v1/auth/sign_in", params: invalid_params
        end
        expect(user.reload.access_locked?).to be true
      end

      it "returns ACCOUNT_LOCKED on the locking request" do
        Devise.maximum_attempts.times do
          post "/api/v1/auth/sign_in", params: invalid_params
        end
        expect(JSON.parse(response.body)["error"]["code"]).to eq("ACCOUNT_LOCKED")
      end
    end

    context "with missing parameters" do
      it "returns bad request when the user param is absent" do
        post "/api/v1/auth/sign_in", params: {}
        expect(response).to have_http_status(:bad_request)
      end
    end
  end

  describe "DELETE /api/v1/auth/sign_out" do
    let(:auth_headers) do
      post "/api/v1/auth/sign_in", params: valid_params
      { "Authorization" => response.headers["Authorization"] }
    end

    context "when authenticated" do
      before { delete "/api/v1/auth/sign_out", headers: auth_headers }

      it "returns ok" do
        expect(response).to have_http_status(:ok)
      end

      it "returns a success message" do
        expect(JSON.parse(response.body)["message"]).to eq("Logged out successfully")
      end
    end

    context "token revocation after sign out" do
      it "rejects the same JWT on subsequent requests" do
        headers = auth_headers
        delete "/api/v1/auth/sign_out", headers: headers
        get "/api/v1/profile", headers: headers
        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "without a token" do
      it "returns ok with nothing-to-log-out message (destroy has no auth guard)" do
        delete "/api/v1/auth/sign_out"
        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body)["message"]).to eq("Nothing to log out")
      end
    end
  end
end
