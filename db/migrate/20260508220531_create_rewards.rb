class CreateRewards < ActiveRecord::Migration[8.0]
  def change
    create_table :rewards do |t|
      t.references :category, null: false, foreign_key: true
      t.string  :name,           null: false
      t.text    :description
      t.integer :points_cost,    null: false
      t.integer :stock_quantity  # null = unlimited
      t.integer :status,         null: false, default: 0
      t.string  :image_url
      t.string  :metadata
      t.timestamps
    end

    add_index :rewards, [ :status, :category_id ]
    add_index :rewards, [ :status, :points_cost ]
    add_index :rewards, [ :status, :created_at ]
    add_index :rewards, :name
    add_index :rewards, :points_cost
  end
end
