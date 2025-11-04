class CreateVenues < ActiveRecord::Migration[8.1]
  def change
    create_table :venues do |t|
      t.references :company, null: false, foreign_key: true
      t.string :name
      t.text :address
      t.string :phone
      t.string :email
      t.boolean :active

      t.timestamps
    end
  end
end
