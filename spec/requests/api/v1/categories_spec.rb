require "rails_helper"

RSpec.describe "Api::V1::Categories", type: :request do
  let!(:user) { create(:user) }
  let!(:active_category) { create(:category, active: true) }
  let!(:inactive_category) { create(:category, active: false) }
  let(:auth_headers) do
    post "/api/v1/auth/sign_in", params: { user: { email: user.email, password: "password123" } }
    expect(response).to have_http_status(:ok)
    token = response.headers["Authorization"]
    raise "No token" unless token
    { "Authorization" => token }
  end

  describe "GET /api/v1/categories" do
    context "when authenticated" do
      before { get "/api/v1/categories", headers: auth_headers }

      it "returns only active categories" do
        expect(response).to have_http_status(:ok)
        categories = JSON.parse(response.body)["data"]
        expect(categories.size).to eq(1)
        expect(categories.first["id"]).to eq(active_category.id)
      end

      it "includes pagination meta" do
        meta = JSON.parse(response.body)["meta"]
        expect(meta).to include("current_page", "total_pages", "total_count", "per_page")
      end
    end

    context "when not authenticated" do
      before { get "/api/v1/categories" }

      it "returns unauthorized" do
        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "with pagination" do
      let!(:categories) { create_list(:category, 5, active: true) }

      it "respects per_page parameter" do
        get "/api/v1/categories", params: { per_page: 2 }, headers: auth_headers
        expect(JSON.parse(response.body)["data"].size).to eq(2)
      end
    end
  end

  describe "GET /api/v1/categories/:id" do
    context "when authenticated" do
      context "with active category" do
        before { get "/api/v1/categories/#{active_category.id}", headers: auth_headers }

        it "returns the category" do
          expect(response).to have_http_status(:ok)
          category = JSON.parse(response.body)
          expect(category["data"]["id"]).to eq(active_category.id)
          expect(category["data"]["name"]).to eq(active_category.name)
        end
      end

      context "with inactive category" do
        before { get "/api/v1/categories/#{inactive_category.id}", headers: auth_headers }

        it "returns not found" do
          expect(response).to have_http_status(:not_found)
        end
      end

      context "with non-existent category" do
        before { get "/api/v1/categories/99999", headers: auth_headers }

        it "returns not found" do
          expect(response).to have_http_status(:not_found)
        end
      end
    end

    context "when not authenticated" do
      before { get "/api/v1/categories/#{active_category.id}" }

      it "returns unauthorized" do
        expect(response).to have_http_status(:unauthorized)
      end
    end
  end
end
