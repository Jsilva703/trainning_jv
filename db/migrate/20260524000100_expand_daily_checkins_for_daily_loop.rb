class ExpandDailyCheckinsForDailyLoop < ActiveRecord::Migration[8.0]
  def change
    add_column :daily_checkins, :fatigue_level, :integer, null: false, default: 3
    add_column :daily_checkins, :motivation_level, :integer, null: false, default: 3
    add_column :daily_checkins, :planned_training, :string, null: false, default: "none"
    add_column :daily_checkins, :training_completed, :string, null: false, default: "not_yet"
    add_column :daily_checkins, :training_perception, :string, null: false, default: "not_applicable"
    add_column :daily_checkins, :perceived_effort, :integer
  end
end
