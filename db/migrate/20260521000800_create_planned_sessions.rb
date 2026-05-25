class CreatePlannedSessions < ActiveRecord::Migration[8.0]
  def change
    create_table :planned_sessions do |t|
      t.references :training_week, null: false, foreign_key: true
      t.date :scheduled_on, null: false
      t.string :sport, null: false
      t.string :title, null: false
      t.text :description
      t.integer :duration_minutes, null: false, default: 0
      t.string :intensity, null: false, default: "easy"
      t.string :status, null: false, default: "planned"
      t.text :adjustment_reason

      t.timestamps
    end

    add_index :planned_sessions, %i[training_week_id scheduled_on]
  end
end
