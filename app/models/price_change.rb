class PriceChange < ApplicationRecord
  # Note: Multi-tenancy is handled through venue.company association

  # Associations
  belongs_to :product
  belongs_to :venue

  # Validations
  validates :old_price, :new_price, :change_percentage, presence: true
  validates :old_price, :new_price, numericality: { greater_than_or_equal_to: 0 }
  validates :effective_date, presence: true

  # Callbacks
  after_create :create_notification, if: :notification_threshold_exceeded?

  # Scopes
  scope :unnotified, -> { where(notified: false) }
  scope :threshold_exceeded, -> { where(notification_threshold_exceeded: true) }
  scope :by_date_range, ->(start_date, end_date) { where(effective_date: start_date..end_date) }

  # Configuration - can be moved to settings
  NOTIFICATION_THRESHOLD = 10.0 # Notify if price changes by more than 10%

  # Methods
  def price_increased?
    new_price > old_price
  end

  def price_decreased?
    new_price < old_price
  end

  def abs_change_percentage
    change_percentage.abs
  end

  def mark_as_notified!
    update!(notified: true)
  end

  private

  def notification_threshold_exceeded?
    abs_change_percentage > NOTIFICATION_THRESHOLD
  end

  def create_notification
    # Create notifications for all users at the venue's company
    venue.company.users.active.find_each do |user|
      Notification.create!(
        user: user,
        notifiable: self,
        title: "Price Change Alert",
        message: "#{product.name} price changed from $#{old_price} to $#{new_price} (#{change_percentage.round(2)}%)",
        notification_type: "price_change",
        read: false,
        sent_at: Time.current
      )
    end

    update_column(:notified, true)
  end
end
