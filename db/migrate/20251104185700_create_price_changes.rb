class CreatePriceChanges < ActiveRecord::Migration[8.1]
  def change
    create_table :price_changes do |t|
      t.references :product, null: false, foreign_key: true
      t.references :venue, null: false, foreign_key: true
      t.decimal :old_price
      t.decimal :new_price
      t.decimal :change_percentage
      t.date :effective_date
      t.boolean :notified
      t.boolean :notification_threshold_exceeded

      t.timestamps
    end
  end
end
