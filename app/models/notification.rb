class Notification < ApplicationRecord
  # Associations
  belongs_to :user
  belongs_to :notifiable, polymorphic: true

  # Validations
  validates :title, :message, :notification_type, presence: true
  validates :read, inclusion: { in: [true, false] }

  # Scopes
  scope :unread, -> { where(read: false) }
  scope :read_notifications, -> { where(read: true) }
  scope :by_type, ->(type) { where(notification_type: type) }
  scope :recent, -> { order(sent_at: :desc).limit(50) }

  # Methods
  def mark_as_read!
    update!(read: true)
  end

  def mark_as_unread!
    update!(read: false)
  end

  def self.notify_price_change(price_change)
    venue = price_change.venue
    venue.company.users.active.find_each do |user|
      create!(
        user: user,
        notifiable: price_change,
        title: "Price Change Alert",
        message: "#{price_change.product.name} price changed by #{price_change.change_percentage.round(2)}%",
        notification_type: "price_change",
        read: false,
        sent_at: Time.current
      )
    end
  end

  def self.notify_low_stock(inventory_item)
    venue = inventory_item.venue
    venue.company.users.active.admins.find_each do |user|
      create!(
        user: user,
        notifiable: inventory_item,
        title: "Low Stock Alert",
        message: "#{inventory_item.product.name} is low in stock at #{venue.name}",
        notification_type: "low_stock",
        read: false,
        sent_at: Time.current
      )
    end
  end
end
