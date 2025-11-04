class CreateInvoiceReceipts < ActiveRecord::Migration[8.1]
  def change
    create_table :invoice_receipts do |t|
      t.references :invoice, null: false, foreign_key: true
      t.date :received_date
      t.string :status
      t.references :received_by, null: false, foreign_key: { to_table: :users }
      t.text :notes
      t.text :attachments

      t.timestamps
    end
  end
end
