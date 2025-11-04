class Product < ApplicationRecord
  # Associations
  belongs_to :supplier
  has_many :invoice_items, dependent: :destroy
  has_many :order_items, dependent: :destroy
  has_many :inventory_items, dependent: :destroy
  has_many :price_changes, dependent: :destroy

  # Validations
  validates :name, presence: true
  validates :sku, uniqueness: { scope: :supplier_id }, allow_blank: true
  validates :unit_price, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :active, inclusion: { in: [true, false] }

  # Callbacks
  after_update :track_price_change, if: :saved_change_to_unit_price?

  # Scopes
  scope :active, -> { where(active: true) }
  scope :by_category, ->(category) { where(category: category) }

  # Methods
  def display_name
    name
  end

  private

  def track_price_change
    return unless unit_price.present? && unit_price_before_last_save.present?

    old_price = unit_price_before_last_save
    new_price = unit_price
    change_percentage = ((new_price - old_price) / old_price * 100).round(2)

    # Create price change records for all venues that use this product
    inventory_items.includes(:venue).find_each do |inventory_item|
      PriceChange.create!(
        product: self,
        venue: inventory_item.venue,
        old_price: old_price,
        new_price: new_price,
        change_percentage: change_percentage,
        effective_date: Date.current,
        notified: false
      )
    end
  end
end
