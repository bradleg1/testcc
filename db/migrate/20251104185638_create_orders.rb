class CreateOrders < ActiveRecord::Migration[8.1]
  def change
    create_table :orders do |t|
      t.references :supplier, null: false, foreign_key: true
      t.references :venue, null: false, foreign_key: true
      t.string :order_number
      t.date :order_date
      t.date :expected_delivery_date
      t.string :status
      t.decimal :subtotal
      t.decimal :tax_amount
      t.decimal :total_amount
      t.text :notes
      t.boolean :auto_generated

      t.timestamps
    end
  end
end
