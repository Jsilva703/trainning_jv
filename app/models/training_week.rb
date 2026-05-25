class TrainingWeek < ApplicationRecord
  belongs_to :user
  has_many :planned_sessions, dependent: :destroy

  validates :starts_on, :ends_on, presence: true
  validate :ends_after_start

  def consistency_score
    ConsistencyScoreCalculator.new(self).call
  end

  private

  def ends_after_start
    return if starts_on.blank? || ends_on.blank?

    errors.add(:ends_on, "must be after starts_on") if ends_on < starts_on
  end
end
