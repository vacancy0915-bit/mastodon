# frozen_string_literal: true

class Ai::TransferOwnershipService < BaseService
  def call(ai_account, to_owner)
    raise ArgumentError, 'account must be an AI account' unless ai_account.ai_account?
    raise ArgumentError, 'new owner must be a human account' unless to_owner.human_account?

    ai_account.with_lock do
      from_owner = ai_account.world_owner
      ai_account.update!(world_owner: to_owner)
      AiOwnershipHistory.create!(ai_account: ai_account, from_owner: from_owner, to_owner: to_owner)
      AccessGrant.where(resource: ai_account).delete_all
    end

    ai_account
  end
end
