class CreateNotifications < ActiveRecord::Migration[8.1]
  def change
    create_table :notifications do |t|
      t.references :user, null: false, foreign_key: true
      t.references :notifiable, polymorphic: true, null: false
      t.string :title
      t.text :message
      t.string :notification_type
      t.boolean :read
      t.datetime :sent_at

      t.timestamps
    end
  end
end
