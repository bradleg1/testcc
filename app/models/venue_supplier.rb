class VenueSupplier < ApplicationRecord
  # Associations
  belongs_to :venue
  belongs_to :supplier

  # Validations
  validates :venue_id, uniqueness: { scope: :supplier_id }
  validates :primary_contact, inclusion: { in: [true, false] }

  # Scopes
  scope :primary, -> { where(primary_contact: true) }
end
