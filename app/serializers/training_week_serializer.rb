class TrainingWeekSerializer
  def initialize(training_week)
    @training_week = training_week
  end

  def as_json(*)
    {
      id: @training_week.id,
      starts_on: @training_week.starts_on,
      ends_on: @training_week.ends_on,
      theme: @training_week.theme,
      notes: @training_week.notes,
      consistency_score: @training_week.consistency_score,
      planned_sessions: @training_week.planned_sessions.order(:scheduled_on).map do |session|
        PlannedSessionSerializer.new(session).as_json
      end
    }
  end
end
