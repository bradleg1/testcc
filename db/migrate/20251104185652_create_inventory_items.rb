class CreateInventoryItems < ActiveRecord::Migration[8.1]
  def change
    create_table :inventory_items do |t|
      t.references :venue, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true
      t.decimal :quantity
      t.decimal :minimum_quantity
      t.decimal :reorder_point
      t.date :last_count_date
      t.text :notes

      t.timestamps
    end
  end
end
