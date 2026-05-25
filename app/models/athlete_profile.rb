class AthleteProfile < ApplicationRecord
  belongs_to :user

  enum :primary_sport, { running: "running", triathlon: "triathlon", both: "both" }
  enum :experience_level, { beginner: "beginner", intermediate: "intermediate", advanced: "advanced" }
  enum :main_obstacle, {
    work: "work",
    fatigue: "fatigue",
    sleep: "sleep",
    nutrition: "nutrition",
    organization: "organization",
    motivation: "motivation",
    injury_risk: "injury_risk"
  }

  validates :primary_sport, :experience_level, :main_goal, presence: true
  validates :available_days_per_week, numericality: { only_integer: true, greater_than_or_equal_to: 1, less_than_or_equal_to: 7 }
end
