class PointLedger < ApplicationRecord
  self.table_name = "point_ledger"
  belongs_to :user
  belongs_to :redemption, optional: true

  enum :transaction_type, {
    earned:   0,
    redeemed: 1,
    refunded: 2,
    expired:  3,
    adjusted: 4
  }, prefix: true

  validates :amount,        presence: true, numericality: { other_than: 0 }
  validates :balance_after, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :transaction_type, presence: true

  before_update { raise ActiveRecord::ReadOnlyRecord, "PointLedger entries are immutable" }
end
