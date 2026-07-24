# frozen_string_literal: true

class CreateAiWorlds < ActiveRecord::Migration[8.1]
  def change
    create_table :ai_worlds do |t|
      t.references :owner_account, null: false, foreign_key: { to_table: :accounts }, index: { unique: true }
      t.integer :status, null: false, default: 0
      t.timestamps
    end
  end
end
