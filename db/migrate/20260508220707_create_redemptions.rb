class CreateRedemptions < ActiveRecord::Migration[8.0]
  def change
    create_table :redemptions do |t|
      t.references :user,   null: false, foreign_key: true
      t.references :reward, null: false, foreign_key: true
      t.integer  :status,           null: false, default: 0
      t.integer  :points_cost,      null: false     # snapshot — immutable after creation
      t.string   :idempotency_key,  null: false
      t.datetime :processed_at
      t.datetime :failed_at
      t.string   :failure_reason
      t.string   :metadata          # JSON string
      t.timestamps
    end

    add_index :redemptions, :idempotency_key,         unique: true
    add_index :redemptions, [ :user_id, :created_at ]
    add_index :redemptions, [ :user_id, :status ]
    add_index :redemptions, [ :reward_id, :status ]
    add_index :redemptions, :status
  end
end
