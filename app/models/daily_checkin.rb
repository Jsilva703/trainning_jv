class DailyCheckin < ApplicationRecord
  belongs_to :user
  has_one :daily_recommendation, dependent: :destroy

  enum :planned_training, {
    none: "none",
    easy: "easy",
    moderate: "moderate",
    hard: "hard",
    long: "long",
    recovery: "recovery",
    strength: "strength",
    mobility: "mobility"
  }, prefix: true

  enum :training_completed, {
    not_yet: "not_yet",
    completed_as_planned: "completed_as_planned",
    completed_adjusted: "completed_adjusted",
    skipped: "skipped",
    replaced_with_recovery: "replaced_with_recovery"
  }, prefix: true

  enum :training_perception, {
    not_applicable: "not_applicable",
    easier_than_expected: "easier_than_expected",
    as_expected: "as_expected",
    harder_than_expected: "harder_than_expected",
    too_hard: "too_hard"
  }, prefix: true

  enum :mood, {
    calm: "calm",
    tired: "tired",
    stressed: "stressed",
    motivated: "motivated",
    unmotivated: "unmotivated",
    sore: "sore"
  }, prefix: true

  validates :checked_on, presence: true, uniqueness: { scope: :user_id }
  validates :energy_level, :sleep_quality, :fatigue_level, :stress_level, :muscle_soreness, :motivation_level,
    numericality: { only_integer: true, greater_than_or_equal_to: 1, less_than_or_equal_to: 5 }
  validates :available_minutes, allow_nil: true,
    numericality: { only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 240 }
  validates :perceived_effort, allow_nil: true,
    numericality: { only_integer: true, greater_than_or_equal_to: 1, less_than_or_equal_to: 10 }
  validates :notes, length: { maximum: 500 }

  scope :recent, -> { order(checked_on: :desc) }

  def fatigue_score
    DailyLoop::FatigueScoreCalculator.new(self).call
  end

  def fatigue_risk
    DailyLoop::FatigueScoreCalculator.new(self).risk_level
  end
end
