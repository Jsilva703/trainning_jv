class PrepareOrganizationsForMultiTenant < ActiveRecord::Migration[8.0]
  def up
    add_column :organizations, :plan_type, :string, null: false, default: "solo"
    add_column :organizations, :active, :boolean, null: false, default: true

    change_column_default :organization_memberships, :role, from: "member", to: "athlete"
    execute <<~SQL.squish
      UPDATE organization_memberships
      SET role = 'athlete'
      WHERE role = 'member'
    SQL

    add_index :organizations, :active
    add_index :organizations, :plan_type
    add_index :organization_memberships, [:organization_id, :role]
  end

  def down
    remove_index :organization_memberships, [:organization_id, :role]
    remove_index :organizations, :plan_type
    remove_index :organizations, :active

    execute <<~SQL.squish
      UPDATE organization_memberships
      SET role = 'member'
      WHERE role = 'athlete'
    SQL
    change_column_default :organization_memberships, :role, from: "athlete", to: "member"

    remove_column :organizations, :active
    remove_column :organizations, :plan_type
  end
end
