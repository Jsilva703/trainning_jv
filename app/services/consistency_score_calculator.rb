class ConsistencyScoreCalculator
  def initialize(training_week)
    @training_week = training_week
  end

  def call
    sessions = @training_week.planned_sessions.includes(:session_logs)
    return 0 if sessions.empty?

    points = sessions.sum { |session| points_for(session) }
    max_points = sessions.count * 10

    ((points.to_f / max_points) * 100).round
  end

  private

  def points_for(session)
    log = session.session_logs.order(created_at: :desc).first

    return 10 if session.completed? || log&.completed? || log&.adjusted_completed?
    return 8 if session.rest? || log&.rest_taken?
    return 6 if session.adjusted?
    return 2 if log&.skipped? || session.skipped?

    4
  end
end
