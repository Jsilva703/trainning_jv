class EventTracker
  def self.track(event_name, actor: nil, organization: nil, metadata: {})
    EventLog.create!(
      event_name: event_name,
      actor: actor,
      organization: organization,
      metadata: metadata || {},
      occurred_at: Time.current
    )
  end
end
