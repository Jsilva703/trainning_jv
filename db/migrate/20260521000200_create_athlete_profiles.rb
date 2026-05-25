class CreateAthleteProfiles < ActiveRecord::Migration[8.0]
  def change
    create_table :athlete_profiles do |t|
      t.references :user, null: false, foreign_key: true, index: false
      t.string :primary_sport, null: false
      t.string :experience_level, null: false
      t.string :main_goal, null: false
      t.string :main_obstacle, null: false
      t.integer :available_days_per_week, null: false, default: 3
      t.jsonb :preferred_training_windows, null: false, default: []
      t.jsonb :work_schedule, null: false, default: {}
      t.decimal :typical_sleep_hours, precision: 3, scale: 1

      t.timestamps
    end

    add_index :athlete_profiles, :user_id, unique: true
  end
end
