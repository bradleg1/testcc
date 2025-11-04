class CreateProducts < ActiveRecord::Migration[8.1]
  def change
    create_table :products do |t|
      t.references :supplier, null: false, foreign_key: true
      t.string :name
      t.string :sku
      t.text :description
      t.decimal :unit_price
      t.string :unit_of_measure
      t.string :category
      t.boolean :active

      t.timestamps
    end
  end
end
