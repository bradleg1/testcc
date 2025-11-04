class CreateCompanies < ActiveRecord::Migration[8.1]
  def change
    create_table :companies do |t|
      t.references :corporate_group, null: false, foreign_key: true
      t.string :name
      t.string :slug
      t.boolean :active
      t.text :settings

      t.timestamps
    end
  end
end
