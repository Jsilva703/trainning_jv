class CreateSessionLogs < ActiveRecord::Migration[8.0]
  def change
    create_table :session_logs do |t|
      t.references :planned_session, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.string :outcome, null: false
      t.integer :actual_duration_minutes
      t.integer :perceived_effort
      t.text :notes

      t.timestamps
    end
  end
end
