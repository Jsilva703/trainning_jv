class CreateTrainingWeeks < ActiveRecord::Migration[8.0]
  def change
    create_table :training_weeks do |t|
      t.references :user, null: false, foreign_key: true
      t.date :starts_on, null: false
      t.date :ends_on, null: false
      t.string :theme
      t.text :notes

      t.timestamps
    end

    add_index :training_weeks, %i[user_id starts_on], unique: true
  end
end
