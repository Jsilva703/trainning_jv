class DailyRecommendation < ApplicationRecord
  belongs_to :user
  belongs_to :daily_checkin
  belongs_to :planned_session, optional: true

  enum :recommended_action, {
    keep_plan: "keep_plan",
    reduce_intensity: "reduce_intensity",
    reduce_duration: "reduce_duration",
    switch_to_recovery: "switch_to_recovery",
    rest: "rest",
    minimum_viable_workout: "minimum_viable_workout",
    move_session: "move_session",
    celebrate_consistency: "celebrate_consistency"
  }, prefix: true

  enum :risk_level, { low: "low", medium: "medium", high: "high" }
  enum :suggested_intensity, { rest: "rest", recovery: "recovery", easy: "easy", moderate: "moderate", hard: "hard" }, prefix: true
  enum :consistency_context, { rebuilding: "rebuilding", steady: "steady", strong: "strong" }, prefix: true

  validates :recommended_on, :recommended_action, :fatigue_score, :risk_level,
    :title, :message, :reason, :suggested_intensity, :generated_at, presence: true
  validates :fatigue_score, numericality: { only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 100 }
  validates :recommended_on, uniqueness: { scope: :user_id }

  def accepted?
    accepted_at.present?
  end

  def dismissed?
    dismissed_at.present?
  end
end
