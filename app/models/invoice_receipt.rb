class InvoiceReceipt < ApplicationRecord
  # Associations
  belongs_to :invoice
  belongs_to :received_by, class_name: "User"

  # Validations
  validates :received_date, presence: true
  validates :status, presence: true, inclusion: { in: %w[complete incomplete damaged] }

  # Serialization
  serialize :attachments, coder: JSON

  # Scopes
  scope :complete, -> { where(status: "complete") }
  scope :incomplete, -> { where(status: "incomplete") }
  scope :damaged, -> { where(status: "damaged") }

  # Methods
  def complete?
    status == "complete"
  end

  def has_issues?
    %w[incomplete damaged].include?(status)
  end
end
