class User < ApplicationRecord
  include Devise::JWT::RevocationStrategies::Denylist

  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable,
         :lockable, :jwt_authenticatable, jwt_revocation_strategy: JwtDenylist
  has_many :redemptions, dependent: :destroy
  has_many :point_ledger_entries, class_name: "PointLedger", dependent: :destroy
  has_many :redeemed_rewards, through: :redemptions, source: :reward

  validates :name, presence: true
  validates :points_balance, numericality: { greater_than_or_equal_to: 0 }

  def sufficient_points?(cost)
    points_balance >= cost
  end
end
