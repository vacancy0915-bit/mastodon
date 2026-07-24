# frozen_string_literal: true

class CreateAccessGrants < ActiveRecord::Migration[8.1]
  def change
    create_table :access_grants do |t|
      t.references :owner_account, null: false, foreign_key: { to_table: :accounts }
      t.references :target_account, null: false, foreign_key: { to_table: :accounts }
      t.string :resource_type, null: false
      t.bigint :resource_id, null: false
      t.integer :permission_level, null: false, default: 0
      t.timestamps
    end

    add_index :access_grants, [:target_account_id, :resource_type, :resource_id], name: :index_access_grants_on_target_and_resource
    add_index :access_grants, [:owner_account_id, :target_account_id, :resource_type, :resource_id], unique: true, name: :index_access_grants_uniqueness
  end
end
