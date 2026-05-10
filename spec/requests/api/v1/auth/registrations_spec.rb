require "rails_helper"

RSpec.describe "Api::V1::Auth::Registrations", type: :request do
  let(:valid_params) do
    {
      user: {
        name:                  "Jane Doe",
        email:                 "jane@example.com",
        password:              "password123",
        password_confirmation: "password123"
      }
    }
  end

  describe "POST /api/v1/auth/register" do
    context "with valid parameters" do
      before { post "/api/v1/auth/register", params: valid_params }

      it "returns created status" do
        expect(response).to have_http_status(:created)
      end

      it "returns the new user's data" do
        data = JSON.parse(response.body)["data"]
        expect(data["email"]).to eq("jane@example.com")
        expect(data["name"]).to eq("Jane Doe")
        expect(data["points_balance"]).to eq(0)
        expect(data["id"]).to be_present
      end

      it "returns a success message" do
        expect(JSON.parse(response.body)["message"]).to eq("Account created successfully")
      end

      it "persists the new user in the database" do
        expect(User.find_by(email: "jane@example.com")).to be_present
      end

      it "sets the initial points balance to zero" do
        user = User.find_by(email: "jane@example.com")
        expect(user.points_balance).to eq(0)
      end
    end

    context "with a duplicate email" do
      before do
        create(:user, email: "jane@example.com")
        post "/api/v1/auth/register", params: valid_params
      end

      it "returns unprocessable entity" do
        expect(response).to have_http_status(:unprocessable_entity)
      end

      it "returns a VALIDATION_ERROR code" do
        expect(JSON.parse(response.body)["error"]["code"]).to eq("VALIDATION_ERROR")
      end

      it "includes the validation error details" do
        details = JSON.parse(response.body)["error"]["details"]
        expect(details).to be_an(Array)
        expect(details.join).to match(/email/i)
      end

      it "does not create a second user" do
        expect(User.where(email: "jane@example.com").count).to eq(1)
      end
    end

    context "with a missing name" do
      before { post "/api/v1/auth/register", params: valid_params.deep_merge(user: { name: "" }) }

      it "returns unprocessable entity" do
        expect(response).to have_http_status(:unprocessable_entity)
      end

      it "mentions the name field in the error details" do
        details = JSON.parse(response.body)["error"]["details"]
        expect(details.join).to match(/name/i)
      end
    end

    context "with an invalid email format" do
      before { post "/api/v1/auth/register", params: valid_params.deep_merge(user: { email: "not-an-email" }) }

      it "returns unprocessable entity" do
        expect(response).to have_http_status(:unprocessable_entity)
      end

      it "mentions the email field in the error details" do
        details = JSON.parse(response.body)["error"]["details"]
        expect(details.join).to match(/email/i)
      end
    end

    context "with a password that is too short" do
      before { post "/api/v1/auth/register", params: valid_params.deep_merge(user: { password: "abc", password_confirmation: "abc" }) }

      it "returns unprocessable entity" do
        expect(response).to have_http_status(:unprocessable_entity)
      end

      it "mentions the password field in the error details" do
        details = JSON.parse(response.body)["error"]["details"]
        expect(details.join).to match(/password/i)
      end
    end

    context "with missing user parameters" do
      it "returns bad request when the user param is absent" do
        post "/api/v1/auth/register", params: {}
        expect(response).to have_http_status(:bad_request)
      end
    end
  end
end
