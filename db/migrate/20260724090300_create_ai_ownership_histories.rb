# frozen_string_literal: true

class CreateAiOwnershipHistories < ActiveRecord::Migration[8.1]
  def change
    create_table :ai_ownership_histories do |t|
      t.references :ai_account, null: false, foreign_key: { to_table: :accounts }
      t.references :from_owner, foreign_key: { to_table: :accounts }
      t.references :to_owner, null: false, foreign_key: { to_table: :accounts }
      t.timestamps
    end
  end
end
