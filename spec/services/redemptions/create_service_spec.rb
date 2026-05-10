require "rails_helper"

RSpec.describe Redemptions::CreateService do
  subject(:result) { described_class.call(user: user, reward: reward, idempotency_key: key) }

  let(:user)   { create(:user, points_balance: 5_000) }
  let(:reward) { create(:reward, points_cost: 1_000, stock_quantity: 5, status: :active) }
  let(:key)    { SecureRandom.uuid }

  context "when the redemption is valid" do
    it "returns a successful result" do
      expect(result.success?).to be true
    end

    it "deducts points from the user" do
      expect { result }.to change { user.reload.points_balance }.by(-1_000)
    end

    it "creates a point ledger entry" do
      expect { result }.to change(PointLedger, :count).by(1)
    end

    it "creates a redemption record" do
      expect { result }.to change(Redemption, :count).by(1)
    end

    it "decrements reward stock" do
      expect { result }.to change { reward.reload.stock_quantity }.by(-1)
    end

    it "enqueues a fulfillment job" do
      expect { result }.to have_enqueued_job(RedemptionFulfillmentJob)
    end
  end

  context "when the user has insufficient points" do
    let(:user) { create(:user, points_balance: 500) }

    it "returns a failed result" do
      expect(result.success?).to be false
      expect(result.error).to match(/insufficient points/i)
    end

    it "returns INSUFFICIENT_POINTS error code" do
      expect(result.error_code).to eq("INSUFFICIENT_POINTS")
    end

    it "does not change the user balance" do
      expect { result }.not_to change { user.reload.points_balance }
    end
  end

  context "when the reward is out of stock" do
    let(:reward) { create(:reward, :out_of_stock, points_cost: 1_000) }

    it "returns a failed result" do
      expect(result.success?).to be false
    end

    it "returns REWARD_UNAVAILABLE error code" do
      expect(result.error_code).to eq("REWARD_UNAVAILABLE")
    end
  end

  context "when the user account is locked" do
    # locked_at within the 30-minute unlock window makes access_locked? return true
    let(:user) { create(:user, points_balance: 5_000, locked_at: 1.minute.ago, failed_attempts: 5) }

    it "returns a failed result" do
      expect(result.success?).to be false
    end

    it "returns ACCOUNT_LOCKED error code" do
      expect(result.error_code).to eq("ACCOUNT_LOCKED")
    end

    it "returns a descriptive error message" do
      expect(result.error).to match(/account is locked/i)
    end

    it "does not deduct points from the locked user" do
      expect { result }.not_to change { user.reload.points_balance }
    end

    it "does not create a redemption record" do
      expect { result }.not_to change(Redemption, :count)
    end
  end

  context "with idempotency" do
    it "returns the same redemption for duplicate keys" do
      result1 = described_class.call(user: user, reward: reward, idempotency_key: key)
      result2 = described_class.call(user: user, reward: reward, idempotency_key: key)
      expect(result1.redemption.id).to eq(result2.redemption.id)
    end

    it "does not double-deduct points" do
      expect {
        2.times { described_class.call(user: user, reward: reward, idempotency_key: key) }
      }.to change { user.reload.points_balance }.by(-1_000)  # deducted only once
    end
  end
end
