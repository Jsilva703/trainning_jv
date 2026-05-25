class CreateIntegrationAccounts < ActiveRecord::Migration[8.0]
  def change
    create_table :integration_accounts do |t|
      t.references :user, null: false, foreign_key: true
      t.string :provider, null: false
      t.string :external_uid, null: false
      t.jsonb :scopes, null: false, default: []
      t.jsonb :metadata, null: false, default: {}
      t.datetime :connected_at, null: false

      t.timestamps
    end

    add_index :integration_accounts, %i[provider external_uid], unique: true
    add_index :integration_accounts, %i[user_id provider], unique: true
  end
end
