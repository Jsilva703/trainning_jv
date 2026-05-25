class CreateEventLogs < ActiveRecord::Migration[8.0]
  def change
    create_table :event_logs do |t|
      t.string :event_name, null: false
      t.references :actor, foreign_key: { to_table: :users }
      t.references :organization, foreign_key: true
      t.jsonb :metadata, null: false, default: {}
      t.datetime :occurred_at, null: false

      t.timestamps
    end

    add_index :event_logs, [:event_name, :occurred_at]
    add_index :event_logs, :occurred_at
  end
end
