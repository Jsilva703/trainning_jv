class PrepareIntegrationAccountsForStravaFoundation < ActiveRecord::Migration[8.0]
  def change
    add_column :integration_accounts, :encrypted_access_token, :text
    add_column :integration_accounts, :encrypted_refresh_token, :text
    add_column :integration_accounts, :token_expires_at, :datetime
    add_column :integration_accounts, :sync_status, :string, null: false, default: "idle"
    add_column :integration_accounts, :last_synced_at, :datetime
    add_column :integration_accounts, :last_sync_error, :text
    add_column :integration_accounts, :webhook_failures_count, :integer, null: false, default: 0

    add_index :integration_accounts, [:provider, :sync_status]
    add_index :integration_accounts, :token_expires_at
  end
end
