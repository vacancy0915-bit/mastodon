# frozen_string_literal: true

class Api::V1::AiWorldsController < Api::BaseController
  before_action -> { doorkeeper_authorize! :read, :write }
  before_action :require_user!

  def show
    world = current_account.ai_world || current_account.create_ai_world!
    render json: {
      world: {
        id: world.id.to_s,
        owner_account_id: world.owner_account_id.to_s,
        status: world.status,
        created_at: world.created_at.iso8601,
        updated_at: world.updated_at.iso8601,
      },
      ai_accounts: ActiveModel::Serializer::CollectionSerializer.new(
        current_account.ai_accounts.order(:id),
        serializer: REST::AccountSerializer,
        scope_name: :current_user,
        scope: current_user
      ),
    }
  end
end
