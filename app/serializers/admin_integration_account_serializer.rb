class AdminIntegrationAccountSerializer
  def initialize(integration_account)
    @integration_account = integration_account
  end

  def as_json(*)
    {
      id: @integration_account.id,
      user_id: @integration_account.user_id,
      provider: @integration_account.provider,
      external_uid: @integration_account.external_uid,
      sync_status: @integration_account.sync_status,
      token_expires_at: @integration_account.token_expires_at,
      last_synced_at: @integration_account.last_synced_at,
      last_sync_error: @integration_account.last_sync_error,
      webhook_failures_count: @integration_account.webhook_failures_count,
      connected_at: @integration_account.connected_at
    }
  end
end
