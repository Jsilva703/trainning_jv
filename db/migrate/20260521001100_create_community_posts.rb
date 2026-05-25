class CreateCommunityPosts < ActiveRecord::Migration[8.0]
  def change
    create_table :community_posts do |t|
      t.references :group, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.string :kind, null: false, default: "checkin"
      t.text :body, null: false

      t.timestamps
    end

    add_index :community_posts, %i[group_id created_at]
  end
end
