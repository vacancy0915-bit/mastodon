# frozen_string_literal: true

class AiOwnershipHistory < ApplicationRecord
  belongs_to :ai_account, class_name: 'Account'
  belongs_to :from_owner, class_name: 'Account', optional: true
  belongs_to :to_owner, class_name: 'Account'

  validates :ai_account, :to_owner, presence: true
end
