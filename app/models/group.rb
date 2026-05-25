class Group < ApplicationRecord
  belongs_to :organization, optional: true
  belongs_to :owner, class_name: "User"

  has_many :group_memberships, dependent: :destroy
  has_many :users, through: :group_memberships
  has_many :community_posts, dependent: :destroy

  enum :focus, {
    consistency: "consistency",
    first_5k: "first_5k",
    first_10k: "first_10k",
    half_marathon: "half_marathon",
    marathon: "marathon",
    sprint_triathlon: "sprint_triathlon",
    olympic_triathlon: "olympic_triathlon",
    half_ironman: "half_ironman",
    iron_man: "iron_man"
  }, default: "consistency"

  validates :name, :focus, presence: true
end
