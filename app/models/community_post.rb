class CommunityPost < ApplicationRecord
  belongs_to :group
  belongs_to :user

  enum :kind, { checkin: "checkin", weekly_win: "weekly_win", comeback: "comeback", question: "question" }, default: "checkin"

  validates :body, presence: true, length: { maximum: 1_000 }
end
