class CreateDailyCheckins < ActiveRecord::Migration[8.0]
  def change
    create_table :daily_checkins do |t|
      t.references :user, null: false, foreign_key: true
      t.date :checked_on, null: false
      t.integer :energy_level, null: false
      t.integer :sleep_quality, null: false
      t.integer :stress_level, null: false
      t.integer :muscle_soreness, null: false
      t.integer :available_minutes
      t.string :mood
      t.text :notes

      t.timestamps
    end

    add_index :daily_checkins, %i[user_id checked_on], unique: true
  end
end
