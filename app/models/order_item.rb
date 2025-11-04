class OrderItem < ApplicationRecord
  # Associations
  belongs_to :order
  belongs_to :product, optional: true

  # Validations
  validates :description, presence: true
  validates :quantity, :unit_price, numericality: { greater_than: 0 }
  validates :total_amount, numericality: { greater_than_or_equal_to: 0 }

  # Callbacks
  before_validation :calculate_total

  private

  def calculate_total
    self.total_amount = quantity * unit_price if quantity && unit_price
  end
end
