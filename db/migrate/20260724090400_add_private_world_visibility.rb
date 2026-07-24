# frozen_string_literal: true

class AddPrivateWorldVisibility < ActiveRecord::Migration[8.1]
  def up
    # Visibility is backed by an integer enum, so no physical column change is
    # required. Keeping this migration makes the rollout order explicit.
  end

  def down; end
end
