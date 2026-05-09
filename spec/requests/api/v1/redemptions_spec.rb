require "rails_helper"

RSpec.describe "Api::V1::Redemptions", type: :request do
  let!(:user) { create(:user, points_balance: 1000) }
  let!(:category) { create(:category, active: true) }
  let!(:reward) { create(:reward, :active, category: category, points_cost: 100, stock_quantity: 10) }
  let!(:other_user) { create(:user) }
  let!(:other_user_redemption) { create(:redemption, :completed, user: other_user, reward: reward) }
  let(:auth_headers) do
    post "/api/v1/auth/sign_in", params: { user: { email: user.email, password: "password123" } }
    { "Authorization" => response.headers["Authorization"] }
  end

  describe "GET /api/v1/redemptions" do
    let!(:completed_redemption) { create(:redemption, :completed, user: user, reward: reward) }
    let!(:reversed_redemption) { create(:redemption, :reversed, user: user, reward: reward) }
    let!(:pending_redemption) { create(:redemption, :pending, user: user, reward: reward) }

    context "when authenticated" do
      before { get "/api/v1/redemptions", headers: auth_headers }

      it "returns user's completed and reversed redemptions" do
        expect(response).to have_http_status(:ok)
        redemptions = JSON.parse(response.body)["data"]
        expect(redemptions.size).to eq(2)
        ids = redemptions.map { |r| r["id"] }
        expect(ids).to include(completed_redemption.id, reversed_redemption.id)
        expect(ids).not_to include(pending_redemption.id, other_user_redemption.id)
      end

      it "includes reward data" do
        redemptions = JSON.parse(response.body)["data"]
        redemption = redemptions.first
        expect(redemption["reward_id"]).to eq(reward.id)
      end

      it "includes pagination meta" do
        meta = JSON.parse(response.body)["meta"]
        expect(meta).to include("current_page", "total_pages", "total_count", "per_page")
      end
    end

    context "when not authenticated" do
      before { get "/api/v1/redemptions" }

      it "returns unauthorized" do
        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "with pagination" do
      let!(:redemptions) { create_list(:redemption, 5, :completed, user: user, reward: reward) }

      it "respects per_page parameter" do
        get "/api/v1/redemptions", params: { per_page: 2 }, headers: auth_headers
        expect(JSON.parse(response.body)["data"].size).to eq(2)
      end
    end
  end

  describe "POST /api/v1/redemptions" do
    let(:valid_params) { { redemption: { reward_id: reward.id } } }
    let(:params_with_key) { { redemption: { reward_id: reward.id, idempotency_key: "test-key" } } }

    context "when authenticated" do
      context "with valid redemption" do
        before { post "/api/v1/redemptions", params: valid_params, headers: auth_headers }

        it "returns created status" do
          expect(response).to have_http_status(:created)
        end

        it "returns the redemption" do
          redemption = JSON.parse(response.body)["data"]
          expect(redemption["user_id"]).to eq(user.id)
          expect(redemption["reward_id"]).to eq(reward.id)
          expect(redemption["status"]).to eq("processing")
        end

        it "deducts points from user" do
          expect(user.reload.points_balance).to eq(900)
        end

        it "decrements reward stock" do
          expect(reward.reload.stock_quantity).to eq(9)
        end

        it "enqueues fulfillment job" do
          expect(RedemptionFulfillmentJob).to have_been_enqueued
        end
      end

      context "with insufficient points" do
        let(:expensive_reward) { create(:reward, :active, category: category, points_cost: 2000) }
        let(:params) { { redemption: { reward_id: expensive_reward.id } } }

        before { post "/api/v1/redemptions", params: params, headers: auth_headers }

        it "returns unprocessable entity" do
          expect(response).to have_http_status(:unprocessable_entity)
        end

        it "returns error message" do
          error = JSON.parse(response.body)["error"]["message"]
          expect(error).to match(/Insufficient points/i)
        end

        it "does not deduct points" do
          expect(user.reload.points_balance).to eq(1000)
        end
      end

      context "with unavailable reward" do
        let(:out_of_stock_reward) { create(:reward, :out_of_stock, category: category, points_cost: 100) }
        let(:params) { { redemption: { reward_id: out_of_stock_reward.id } } }

        before { post "/api/v1/redemptions", params: params, headers: auth_headers }

        it "returns unprocessable entity" do
          expect(response).to have_http_status(:unprocessable_entity)
        end

        it "returns error message" do
          error = JSON.parse(response.body)["error"]["message"]
          expect(error).to match(/Reward is unavailable/i)
        end
      end

      context "with idempotency key" do
        let(:headers) do
          post "/api/v1/auth/sign_in", params: { user: { email: user.email, password: "password123" } }
          { "Authorization" => response.headers["Authorization"] }
        end

        it "creates only one redemption for duplicate keys" do
          expect {
            2.times { post "/api/v1/redemptions", params: params_with_key, headers: headers }
          }.to change(Redemption, :count).by(1)
        end
      end

      context "with missing reward_id" do
        let(:invalid_params) { { redemption: {} } }

        before { post "/api/v1/redemptions", params: invalid_params, headers: auth_headers }

        it "returns bad request" do
          expect(response).to have_http_status(:bad_request)
        end
      end
    end

    context "when not authenticated" do
      before { post "/api/v1/redemptions", params: valid_params }

      it "returns unauthorized" do
        expect(response).to have_http_status(:unauthorized)
      end
    end
  end

  describe "GET /api/v1/redemptions/:id" do
    let!(:redemption) { create(:redemption, :completed, user: user, reward: reward) }

    context "when authenticated" do
      context "with user's redemption" do
        before { get "/api/v1/redemptions/#{redemption.id}", headers: auth_headers }

        it "returns the redemption" do
          expect(response).to have_http_status(:ok)
          redemption = JSON.parse(response.body)["data"]
          expect(redemption["id"]).to eq(redemption.id)
          expect(redemption["user_id"]).to eq(user.id)
        end
      end

      context "with other user's redemption" do
        before { get "/api/v1/redemptions/#{other_user_redemption.id}", headers: auth_headers }

        it "returns not found" do
          expect(response).to have_http_status(:not_found)
        end
      end

      context "with non-existent redemption" do
        before { get "/api/v1/redemptions/99999", headers: auth_headers }

        it "returns not found" do
          expect(response).to have_http_status(:not_found)
        end
      end
    end

    context "when not authenticated" do
      before { get "/api/v1/redemptions/#{redemption.id}" }

      it "returns unauthorized" do
        expect(response).to have_http_status(:unauthorized)
      end
    end
  end
end
