class Supplier < ApplicationRecord
  # Associations
  has_many :venue_suppliers, dependent: :destroy
  has_many :venues, through: :venue_suppliers
  has_many :products, dependent: :destroy
  has_many :invoices, dependent: :destroy
  has_many :orders, dependent: :destroy

  # Validations
  validates :name, presence: true
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP, allow_blank: true }
  validates :active, inclusion: { in: [true, false] }

  # Scopes
  scope :active, -> { where(active: true) }

  # Methods
  def display_name
    name
  end
end
