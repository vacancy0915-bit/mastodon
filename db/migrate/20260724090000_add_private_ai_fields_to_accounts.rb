# frozen_string_literal: true

class AddPrivateAiFieldsToAccounts < ActiveRecord::Migration[8.1]
  def change
    add_column :accounts, :account_type, :integer, default: 0, null: false
    add_reference :accounts, :world_owner, foreign_key: { to_table: :accounts }, index: true
  end
end
