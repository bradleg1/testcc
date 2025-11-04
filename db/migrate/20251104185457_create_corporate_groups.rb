class CreateCorporateGroups < ActiveRecord::Migration[8.1]
  def change
    create_table :corporate_groups do |t|
      t.string :name
      t.text :description
      t.boolean :active

      t.timestamps
    end
  end
end
