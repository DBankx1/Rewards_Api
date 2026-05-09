class Reward < ApplicationRecord
  belongs_to :category
  has_many :redemptions

  enum :status, { active: 0, inactive: 1, out_of_stock: 2, archived: 3 }, prefix: true

  validates :name,        presence: true
  validates :points_cost, presence: true, numericality: { greater_than: 0 }
  validates :status,      presence: true

  scope :available,      -> { status_active.where("stock_quantity IS NULL OR stock_quantity > 0") }
  scope :by_category,    ->(cat_id) { where(category_id: cat_id) }
  scope :search,         ->(q) { where("name LIKE ? OR description LIKE ?", "%#{sanitize_sql_like(q)}%", "%#{sanitize_sql_like(q)}%") }
  scope :cost_between,   ->(min, max) { where(points_cost: min..max) }
  scope :sorted_by,      ->(field, dir = :asc) { order(sanitize_sort(field) => dir) }

  def in_stock?
    stock_quantity.nil? || stock_quantity > 0
  end

  def self.sanitize_sort(field)
    %w[points_cost name created_at].include?(field.to_s) ? field.to_sym : :created_at
  end
end
