class SessionLog < ApplicationRecord
  belongs_to :planned_session
  belongs_to :user

  enum :outcome, {
    completed: "completed",
    adjusted_completed: "adjusted_completed",
    skipped: "skipped",
    rest_taken: "rest_taken"
  }

  validates :outcome, presence: true
  validates :perceived_effort, allow_nil: true, numericality: { only_integer: true, greater_than_or_equal_to: 1, less_than_or_equal_to: 10 }
end
