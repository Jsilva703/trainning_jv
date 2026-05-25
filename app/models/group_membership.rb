class GroupMembership < ApplicationRecord
  belongs_to :group
  belongs_to :user

  enum :role, { member: "member", moderator: "moderator", owner: "owner" }, default: "member"

  validates :user_id, uniqueness: { scope: :group_id }
end
