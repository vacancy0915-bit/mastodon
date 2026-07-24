# frozen_string_literal: true

class Permission::PermissionCheckService < BaseService
  ACTION_LEVELS = {
    show: :view,
    view: :view,
    comment: :interact,
    favourite: :interact,
    interact: :interact,
    manage: :manage,
  }.freeze

  def self.call(user_or_account, resource, action = :view)
    new.call(user_or_account, resource, action)
  end

  def call(user_or_account, resource, action = :view)
    account = user_or_account.respond_to?(:account) ? user_or_account.account : user_or_account
    return false if account.nil? || resource.nil?

    owner = resource_owner(resource)
    return true if owner&.id == account.id
    return true if resource.is_a?(Account) && resource.id == account.id

    required_level = ACTION_LEVELS.fetch(action.to_sym, :manage)
    grants_for(account, resource).allowing(required_level).exists?
  end

  private

  def resource_owner(resource)
    case resource
    when Account
      resource.ai_account? ? resource.world_owner : resource
    when Status
      resource.account.ai_account? ? resource.account.world_owner : resource.account
    when AiWorld
      resource.owner_account
    end
  end

  def grants_for(account, resource)
    grants = AccessGrant.where(target_account: account)
    direct = grants.where(resource_type: resource.class.base_class.name, resource_id: resource.id)

    case resource
    when Status
      direct.or(grants.where(resource_type: 'Account', resource_id: resource.account_id))
    when Account
      direct
    when AiWorld
      direct.or(grants.where(resource_type: 'Account', resource_id: resource.owner_account.ai_accounts.select(:id)))
    else
      direct
    end
  end
end
