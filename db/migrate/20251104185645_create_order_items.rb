class CreateOrderItems < ActiveRecord::Migration[8.1]
  def change
    create_table :order_items do |t|
      t.references :order, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true
      t.string :description
      t.decimal :quantity
      t.decimal :unit_price
      t.decimal :total_amount

      t.timestamps
    end
  end
end
