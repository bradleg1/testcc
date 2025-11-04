class CorporateGroup < ApplicationRecord
  # Associations
  has_many :companies, dependent: :destroy
  has_many :venues, through: :companies
  has_many :users, through: :companies

  # Validations
  validates :name, presence: true, uniqueness: true
  validates :active, inclusion: { in: [true, false] }

  # Scopes
  scope :active, -> { where(active: true) }

  # Methods
  def display_name
    name
  end

  # Aggregate data across all companies in the group
  def total_invoices
    Invoice.joins(venue: { company: :corporate_group }).where(corporate_group: { id: id })
  end

  def total_orders
    Order.joins(venue: { company: :corporate_group }).where(corporate_group: { id: id })
  end

  def total_inventory_value
    InventoryItem.joins(venue: { company: :corporate_group })
                 .where(corporate_group: { id: id })
                 .joins(:product)
                 .sum("inventory_items.quantity * products.unit_price")
  end
end
