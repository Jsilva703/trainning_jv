class PlannedSessionSerializer
  def initialize(session)
    @session = session
  end

  def as_json(*)
    {
      id: @session.id,
      scheduled_on: @session.scheduled_on,
      sport: @session.sport,
      title: @session.title,
      description: @session.description,
      duration_minutes: @session.duration_minutes,
      intensity: @session.intensity,
      status: @session.status,
      adjustment_reason: @session.adjustment_reason
    }
  end
end
