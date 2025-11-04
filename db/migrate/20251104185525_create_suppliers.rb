class CreateSuppliers < ActiveRecord::Migration[8.1]
  def change
    create_table :suppliers do |t|
      t.string :name
      t.string :contact_name
      t.string :email
      t.string :phone
      t.text :address
      t.string :tax_id
      t.string :payment_terms
      t.boolean :active

      t.timestamps
    end
  end
end
