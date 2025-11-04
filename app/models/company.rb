class Company < ApplicationRecord
  # Associations
  belongs_to :corporate_group
  has_many :users, dependent: :destroy
  has_many :venues, dependent: :destroy
  has_many :invoices, through: :venues
  has_many :orders, through: :venues
  has_many :inventory_items, through: :venues

  # Validations
  validates :name, presence: true
  validates :slug, presence: true, uniqueness: true
  validates :active, inclusion: { in: [true, false] }

  # Callbacks
  before_validation :generate_slug, if: -> { slug.blank? }

  # Scopes
  scope :active, -> { where(active: true) }

  # Methods
  def display_name
    name
  end

  def to_param
    slug
  end

  private

  def generate_slug
    self.slug = name.parameterize if name.present?
  end
end
