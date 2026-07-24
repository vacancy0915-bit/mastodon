# frozen_string_literal: true

class Permission::AllowedResourcesQuery
  def initialize(account)
    @account = account
  end

  def account_ids
    [
      @account.id,
      *@account.ai_accounts.pluck(:id),
      *account_grants.pluck(:resource_id),
    ].uniq
  end

  def status_ids
    status_grants.pluck(:resource_id)
  end

  private

  def grants
    @grants ||= AccessGrant.where(target_account: @account).allowing(:view)
  end

  def account_grants
    grants.where(resource_type: 'Account')
  end

  def status_grants
    grants.where(resource_type: 'Status')
  end
end
