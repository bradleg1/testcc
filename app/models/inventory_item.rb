class InventoryItem < ApplicationRecord
  # Note: Multi-tenancy is handled through venue.company association
  # Associations
  belongs_to :venue
  belongs_to :product

  # Validations
  validates :quantity, numericality: { greater_than_or_equal_to: 0 }
  validates :minimum_quantity, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :reorder_point, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :product_id, uniqueness: { scope: :venue_id }

  # Scopes
  scope :low_stock, -> { where("quantity <= reorder_point") }
  scope :out_of_stock, -> { where(quantity: 0) }

  # Methods
  def low_stock?
    reorder_point.present? && quantity <= reorder_point
  end

  def out_of_stock?
    quantity.zero?
  end

  def current_value
    quantity * (product.unit_price || 0)
  end

  # Update quantity from CSV import or third-party integration
  def self.import_from_csv(file, venue)
    require "csv"
    CSV.foreach(file.path, headers: true) do |row|
      product = Product.find_by(sku: row["sku"]) || Product.find_by(name: row["product_name"])
      next unless product

      inventory_item = find_or_initialize_by(venue: venue, product: product)
      inventory_item.update!(
        quantity: row["quantity"],
        last_count_date: Date.current,
        notes: "Imported from CSV on #{Date.current}"
      )
    end
  end
end
