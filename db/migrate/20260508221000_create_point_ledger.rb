class CreatePointLedger < ActiveRecord::Migration[8.0]
  def change
    create_table :point_ledger do |t|
      t.references :user, null: false, foreign_key: true
      t.references :redemption, foreign_key: true
      t.integer  :transaction_type, null: false
      t.integer  :amount, null: false
      t.integer  :balance_after, null: false
      t.text     :description
      t.string   :metadata
      t.datetime :created_at, null: false
    end

    add_index :point_ledger, [ :user_id, :created_at ]
    add_index :point_ledger, [ :user_id, :transaction_type ]
  end
end
