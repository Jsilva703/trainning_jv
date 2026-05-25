class Organization < ApplicationRecord
  has_many :organization_memberships, dependent: :destroy
  has_many :users, through: :organization_memberships
  has_many :groups, dependent: :destroy

  enum :plan_type, { solo: "solo", team: "team", pro: "pro", enterprise: "enterprise" }, default: "solo"

  validates :name, presence: true
  validates :slug, presence: true, uniqueness: true
  validates :plan_type, presence: true

  scope :active, -> { where(active: true) }
end
