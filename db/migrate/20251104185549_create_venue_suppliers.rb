class CreateVenueSuppliers < ActiveRecord::Migration[8.1]
  def change
    create_table :venue_suppliers do |t|
      t.references :venue, null: false, foreign_key: true
      t.references :supplier, null: false, foreign_key: true
      t.boolean :primary_contact
      t.text :notes

      t.timestamps
    end
  end
end
