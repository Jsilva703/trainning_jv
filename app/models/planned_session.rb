class PlannedSession < ApplicationRecord
  belongs_to :training_week
  has_one :user, through: :training_week
  has_many :session_logs, dependent: :destroy

  enum :sport, { run: "run", bike: "bike", swim: "swim", strength: "strength", mobility: "mobility", rest: "rest" }
  enum :intensity, { easy: "easy", moderate: "moderate", hard: "hard", recovery: "recovery" }
  enum :status, { planned: "planned", adjusted: "adjusted", completed: "completed", skipped: "skipped" }, default: "planned"

  validates :scheduled_on, :sport, :title, presence: true
  validates :duration_minutes, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
end
