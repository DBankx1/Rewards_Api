class Redemption < ApplicationRecord
  belongs_to :user
  belongs_to :reward
  has_one :ledger_entry, class_name: "PointLedger"

  enum :status, {
    pending:    0,
    processing: 1,
    completed:  2,
    failed:     3,
    reversed:   4
  }, prefix: true

  validates :points_cost,     presence: true, numericality: { greater_than: 0 }
  validates :idempotency_key, presence: true, uniqueness: true
  validates :status,          presence: true

  before_validation :set_idempotency_key, on: :create

  scope :for_user,   ->(user) { where(user: user) }
  scope :recent,     -> { order(created_at: :desc) }
  scope :history,    -> { status_completed.or(status_reversed).order(created_at: :desc) }

  private

  def set_idempotency_key
    self.idempotency_key ||= SecureRandom.uuid
  end
end
