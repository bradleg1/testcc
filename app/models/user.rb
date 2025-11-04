class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  # Multi-tenancy
  acts_as_tenant :company

  # Associations
  belongs_to :company
  has_many :notifications, dependent: :destroy
  has_many :invoice_receipts, foreign_key: :received_by_id

  # Validations
  validates :first_name, presence: true
  validates :last_name, presence: true
  validates :role, presence: true, inclusion: { in: %w[user manager admin ceo board] }
  validates :active, inclusion: { in: [true, false] }

  # Serialization
  serialize :permissions, coder: JSON

  # Scopes
  scope :active, -> { where(active: true) }
  scope :admins, -> { where(role: %w[admin ceo board]) }
  scope :ceo_and_board, -> { where(role: %w[ceo board]) }

  # Methods
  def full_name
    "#{first_name} #{last_name}"
  end

  def admin?
    %w[admin ceo board].include?(role)
  end

  def ceo_or_board?
    %w[ceo board].include?(role)
  end

  def can_view_corporate_group?
    ceo_or_board?
  end

  def corporate_group
    company&.corporate_group
  end
end
