require "rails_helper"

RSpec.describe "Api::V1::Rewards", type: :request do
  let!(:user) { create(:user) }
  let!(:category) { create(:category, active: true) }
  let!(:available_reward) { create(:reward, :active, category: category, points_cost: 100) }
  let!(:inactive_reward) { create(:reward, :inactive, category: category, points_cost: 200) }
  let!(:out_of_stock_reward) { create(:reward, :out_of_stock, category: category, points_cost: 300) }
  let(:auth_headers) do
    post "/api/v1/auth/sign_in", params: { user: { email: user.email, password: "password123" } }
    { "Authorization" => response.headers["Authorization"] }
  end

  describe "GET /api/v1/rewards" do
    context "when authenticated" do
      before { get "/api/v1/rewards", headers: auth_headers }

      it "returns only available rewards" do
        expect(response).to have_http_status(:ok)
        rewards = JSON.parse(response.body)["data"]
        expect(rewards.size).to eq(1)
        expect(rewards.first["id"]).to eq(available_reward.id)
      end

      it "includes pagination meta" do
        meta = JSON.parse(response.body)["meta"]
        expect(meta).to include("current_page", "total_pages", "total_count", "per_page")
      end
    end

    context "when not authenticated" do
      before { get "/api/v1/rewards" }

      it "returns unauthorized" do
        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "with filtering" do
      let!(:another_category) { create(:category, active: true) }
      let!(:reward_in_another_category) { create(:reward, :active, category: another_category, points_cost: 150) }
      let!(:expensive_reward) { create(:reward, :active, category: category, points_cost: 500) }

      it "filters by category_id" do
        get "/api/v1/rewards", params: { category_id: another_category.id }, headers: auth_headers
        rewards = JSON.parse(response.body)["data"]
        expect(rewards.size).to eq(1)
        expect(rewards.first["id"]).to eq(reward_in_another_category.id)
      end

      it "filters by cost range" do
        get "/api/v1/rewards", params: { min_cost: 50, max_cost: 200 }, headers: auth_headers
        rewards = JSON.parse(response.body)["data"]
        expect(rewards.size).to eq(2) # available_reward (100) and reward_in_another_category (150)
      end

      it "searches by name" do
        available_reward.update(name: "Special Reward")
        get "/api/v1/rewards", params: { q: "special" }, headers: auth_headers
        rewards = JSON.parse(response.body)["data"]
        expect(rewards.size).to eq(1)
        expect(rewards.first["id"]).to eq(available_reward.id)
      end
    end

    context "with sorting" do
      let!(:cheap_reward) { create(:reward, :active, category: category, points_cost: 50) }
      let!(:new_reward) { create(:reward, :active, category: category, points_cost: 250) }

      it "sorts by points_cost asc" do
        get "/api/v1/rewards", params: { sort_by: "points_cost", sort_dir: "asc" }, headers: auth_headers
        rewards = JSON.parse(response.body)["data"]
        expect(rewards.map { |r| r["points_cost"] }).to eq([ 50, 100, 250 ])
      end

      it "sorts by points_cost desc" do
        get "/api/v1/rewards", params: { sort_by: "points_cost", sort_dir: "desc" }, headers: auth_headers
        rewards = JSON.parse(response.body)["data"]
        expect(rewards.map { |r| r["points_cost"] }).to eq([ 250, 100, 50 ])
      end
    end

    context "with pagination" do
      let!(:rewards) { create_list(:reward, 5, :active, category: category) }

      it "respects per_page parameter" do
        get "/api/v1/rewards", params: { per_page: 2 }, headers: auth_headers
        expect(JSON.parse(response.body)["data"].size).to eq(2)
      end
    end
  end

  describe "GET /api/v1/rewards/:id" do
    context "when authenticated" do
      context "with available reward" do
        before { get "/api/v1/rewards/#{available_reward.id}", headers: auth_headers }

        it "returns the reward" do
          expect(response).to have_http_status(:ok)
          reward = JSON.parse(response.body)["data"]
          expect(reward["id"]).to eq(available_reward.id)
          expect(reward["name"]).to eq(available_reward.name)
        end
      end

      context "with inactive reward" do
        before { get "/api/v1/rewards/#{inactive_reward.id}", headers: auth_headers }

        it "returns not found" do
          expect(response).to have_http_status(:not_found)
        end
      end

      context "with out of stock reward" do
        before { get "/api/v1/rewards/#{out_of_stock_reward.id}", headers: auth_headers }

        it "returns not found" do
          expect(response).to have_http_status(:not_found)
        end
      end

      context "with non-existent reward" do
        before { get "/api/v1/rewards/99999", headers: auth_headers }

        it "returns not found" do
          expect(response).to have_http_status(:not_found)
        end
      end
    end

    context "when not authenticated" do
      before { get "/api/v1/rewards/#{available_reward.id}" }

      it "returns unauthorized" do
        expect(response).to have_http_status(:unauthorized)
      end
    end
  end
end
