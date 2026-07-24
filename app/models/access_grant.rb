# frozen_string_literal: true

class AccessGrant < ApplicationRecord
  PERMISSION_LEVELS = { view: 0, interact: 1, manage: 2 }.freeze
  RESOURCE_TYPES = %w(Account Status AiWorld).freeze

  belongs_to :owner_account, class_name: 'Account', inverse_of: :issued_access_grants
  belongs_to :target_account, class_name: 'Account', inverse_of: :received_access_grants
  belongs_to :resource, polymorphic: true

  enum :permission_level, PERMISSION_LEVELS, default: :view, validate: true

  validates :resource_type, inclusion: { in: RESOURCE_TYPES }
  validates :resource_id, uniqueness: { scope: [:owner_account_id, :target_account_id, :resource_type] }
  validate :owner_controls_resource

  scope :allowing, ->(level) { where(permission_level: PERMISSION_LEVELS.fetch(level.to_sym)..) }

  private

  def owner_controls_resource
    return if resource.blank?

    controlled = case resource
                 when Account
                   resource.id == owner_account_id || resource.world_owner_id == owner_account_id
                 when Status
                   resource.account_id == owner_account_id || resource.account.world_owner_id == owner_account_id
                 when AiWorld
                   resource.owner_account_id == owner_account_id
                 end

    errors.add(:resource, :invalid) unless controlled
  end
end
