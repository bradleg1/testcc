class Venue < ApplicationRecord
  # Multi-tenancy
  acts_as_tenant :company

  # Associations
  belongs_to :company
  has_many :venue_suppliers, dependent: :destroy
  has_many :suppliers, through: :venue_suppliers
  has_many :invoices, dependent: :destroy
  has_many :orders, dependent: :destroy
  has_many :inventory_items, dependent: :destroy
  has_many :price_changes, dependent: :destroy

  # Validations
  validates :name, presence: true
  validates :active, inclusion: { in: [true, false] }

  # Scopes
  scope :active, -> { where(active: true) }

  # Methods
  def display_name
    name
  end

  def corporate_group
    company&.corporate_group
  end
end
