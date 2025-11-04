class Order < ApplicationRecord
  # Note: Multi-tenancy is handled through venue.company association

  # Associations
  belongs_to :supplier
  belongs_to :venue
  has_many :order_items, dependent: :destroy

  # Validations
  validates :order_number, presence: true, uniqueness: { scope: :venue_id }
  validates :order_date, presence: true
  validates :status, presence: true, inclusion: { in: %w[draft pending sent confirmed received cancelled] }
  validates :subtotal, :tax_amount, :total_amount, numericality: { greater_than_or_equal_to: 0 }

  # Callbacks
  before_validation :generate_order_number, if: -> { order_number.blank? }
  before_validation :calculate_totals, if: :order_items_changed?

  # Scopes
  scope :auto_generated, -> { where(auto_generated: true) }
  scope :manual, -> { where(auto_generated: false) }
  scope :pending, -> { where(status: "pending") }
  scope :sent, -> { where(status: "sent") }

  # Methods
  def display_name
    order_number
  end

  def send_to_supplier!
    update!(status: "sent")
    # TODO: Queue job to email supplier
  end

  def confirm!
    update!(status: "confirmed")
  end

  def receive!
    update!(status: "received")
  end

  # Auto-generate order based on inventory levels and historical patterns
  def self.generate_auto_order(venue:, supplier:)
    order = create!(
      venue: venue,
      supplier: supplier,
      order_date: Date.current,
      status: "draft",
      auto_generated: true,
      tax_amount: 0,
      notes: "Auto-generated based on inventory levels and historical patterns"
    )

    # Find products that need reordering
    inventory_items = venue.inventory_items
                          .joins(:product)
                          .where(products: { supplier_id: supplier.id })
                          .where("inventory_items.quantity <= inventory_items.reorder_point")

    inventory_items.find_each do |inventory_item|
      suggested_quantity = calculate_suggested_quantity(inventory_item)

      order.order_items.create!(
        product: inventory_item.product,
        description: inventory_item.product.name,
        quantity: suggested_quantity,
        unit_price: inventory_item.product.unit_price,
        total_amount: suggested_quantity * inventory_item.product.unit_price
      )
    end

    order.calculate_totals
    order.save!
    order
  end

  private

  def generate_order_number
    last_order = venue.orders.order(created_at: :desc).first
    number = last_order ? last_order.order_number.split("-").last.to_i + 1 : 1
    self.order_number = "ORD-#{venue.id}-#{number.to_s.rjust(6, "0")}"
  end

  def order_items_changed?
    order_items.any?(&:changed?)
  end

  def calculate_totals
    self.subtotal = order_items.sum(&:total_amount)
    self.total_amount = subtotal + tax_amount
  end

  def self.calculate_suggested_quantity(inventory_item)
    # Simple algorithm: calculate average usage over last 30 days
    # In production, this would be more sophisticated
    product = inventory_item.product
    venue = inventory_item.venue

    # Calculate average order quantity from last 90 days
    recent_orders = OrderItem.joins(:order)
                            .where(orders: { venue_id: venue.id, status: "received" })
                            .where(product_id: product.id)
                            .where("orders.order_date > ?", 90.days.ago)

    avg_quantity = recent_orders.average(:quantity) || inventory_item.minimum_quantity || 10

    # Round up to nearest reasonable unit (e.g., case quantity)
    (avg_quantity * 1.2).ceil
  end
end
