# frozen_string_literal: true

class Api::V1::AiWorldsController < Api::BaseController
  before_action -> { doorkeeper_authorize! :read, :write }
  before_action :require_user!

  def show
    world = current_account.ai_world || current_account.create_ai_world!
    render json: world.as_json(only: [:id, :owner_account_id, :status, :created_at, :updated_at])
  end
end
