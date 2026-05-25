class CreateDailyRecommendations < ActiveRecord::Migration[8.0]
  def change
    create_table :daily_recommendations do |t|
      t.references :user, null: false, foreign_key: true
      t.references :daily_checkin, null: false, foreign_key: true
      t.references :planned_session, foreign_key: true
      t.date :recommended_on, null: false
      t.string :recommended_action, null: false
      t.integer :fatigue_score, null: false
      t.string :risk_level, null: false
      t.string :consistency_context, null: false, default: "steady"
      t.string :title, null: false
      t.text :message, null: false
      t.text :reason, null: false
      t.integer :suggested_duration_minutes
      t.string :suggested_intensity, null: false, default: "easy"
      t.datetime :generated_at, null: false
      t.datetime :accepted_at
      t.datetime :dismissed_at

      t.timestamps
    end

    add_index :daily_recommendations, %i[user_id recommended_on], unique: true
  end
end
