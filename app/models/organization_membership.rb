class OrganizationMembership < ApplicationRecord
  belongs_to :organization
  belongs_to :user

  enum :role, { athlete: "athlete", coach: "coach", support: "support", owner: "owner" }, default: "athlete"

  validates :user_id, uniqueness: { scope: :organization_id }
end
