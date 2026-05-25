class AuditLogger
  def self.log(action, actor:, organization: nil, auditable: nil, metadata: {}, request: nil)
    AuditLog.create!(
      action: action,
      actor: actor,
      organization: organization,
      auditable: auditable,
      metadata: metadata || {},
      ip_address: request&.remote_ip,
      user_agent: request&.user_agent,
      occurred_at: Time.current
    )
  end
end
