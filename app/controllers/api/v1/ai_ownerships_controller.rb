# frozen_string_literal: true

class Api::V1::AiOwnershipsController < Api::BaseController
  before_action -> { doorkeeper_authorize! :write, :'write:accounts' }
  before_action :require_user!

  def update
    ai_account = current_account.ai_accounts.find(params[:id])
    new_owner = Account.human_account.find(params.require(:to_owner_account_id))
    Ai::TransferOwnershipService.new.call(ai_account, new_owner)
    render json: ai_account, serializer: REST::AccountSerializer
  end
end
