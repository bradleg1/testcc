class Invoice < ApplicationRecord
  # Note: Multi-tenancy is handled through venue.company association

  # Associations
  belongs_to :supplier
  belongs_to :venue
  has_many :invoice_items, dependent: :destroy
  has_one :invoice_receipt, dependent: :destroy

  # Validations
  validates :invoice_number, presence: true, uniqueness: { scope: :supplier_id }
  validates :invoice_date, presence: true
  validates :status, presence: true, inclusion: { in: %w[draft pending approved rejected paid] }
  validates :subtotal, :tax_amount, :total_amount, numericality: { greater_than_or_equal_to: 0 }

  # Callbacks
  before_validation :calculate_totals, if: :invoice_items_changed?

  # Scopes
  scope :pending, -> { where(status: "pending") }
  scope :approved, -> { where(status: "approved") }
  scope :paid, -> { where(status: "paid") }
  scope :by_date_range, ->(start_date, end_date) { where(invoice_date: start_date..end_date) }

  # Methods
  def display_name
    invoice_number
  end

  def approve!
    update!(status: "approved")
    # TODO: Queue job to push to accounting platform
  end

  def mark_as_paid!
    update!(status: "paid")
  end

  def received?
    invoice_receipt.present?
  end

  def received_status
    invoice_receipt&.status
  end

  private

  def invoice_items_changed?
    invoice_items.any?(&:changed?)
  end

  def calculate_totals
    self.subtotal = invoice_items.sum(&:total_amount)
    self.total_amount = subtotal + tax_amount
  end
end
