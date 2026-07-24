# frozen_string_literal: true

class AiWorld < ApplicationRecord
  belongs_to :owner_account, class_name: 'Account', inverse_of: :ai_world

  enum :status, { active: 0, suspended: 1 }, default: :active, validate: true

  validates :owner_account_id, uniqueness: true
  validate :owner_must_be_human

  private

  def owner_must_be_human
    errors.add(:owner_account, :invalid) unless owner_account&.human_account?
  end
end
