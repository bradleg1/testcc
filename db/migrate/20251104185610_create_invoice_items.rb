class CreateInvoiceItems < ActiveRecord::Migration[8.1]
  def change
    create_table :invoice_items do |t|
      t.references :invoice, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true
      t.string :description
      t.decimal :quantity
      t.decimal :unit_price
      t.decimal :tax_amount
      t.decimal :total_amount

      t.timestamps
    end
  end
end
