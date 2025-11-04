class CreateInvoices < ActiveRecord::Migration[8.1]
  def change
    create_table :invoices do |t|
      t.references :supplier, null: false, foreign_key: true
      t.references :venue, null: false, foreign_key: true
      t.string :invoice_number
      t.date :invoice_date
      t.date :due_date
      t.decimal :subtotal
      t.decimal :tax_amount
      t.decimal :total_amount
      t.string :status
      t.text :notes

      t.timestamps
    end
  end
end
