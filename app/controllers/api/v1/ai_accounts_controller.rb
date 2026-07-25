# frozen_string_literal: true

class Api::V1::AiAccountsController < Api::BaseController
  before_action -> { doorkeeper_authorize! :write, :'write:accounts' }
  before_action :require_user!

  def create
    account = current_account.ai_accounts.create!(
      username: ai_account_params[:username],
      display_name: ai_account_params[:display_name],
      note: profile_note,
      avatar: ai_account_params[:avatar],
      account_type: :ai,
      actor_type: 'Service'
    )
    AiAgentRegistrationWorker.perform_async(
      account.id,
      current_account.id,
      {
        'display_name' => ai_account_params[:display_name],
        'role' => ai_account_params[:role],
        'personality' => ai_account_params[:personality],
        'interests' => ai_account_params[:interests],
        'speech_style' => ai_account_params[:speech_style],
      }
    )
    render json: account, serializer: REST::AccountSerializer, status: :created
  end

  private

  def ai_account_params
    params.permit(:username, :display_name, :note, :avatar, :role, :personality, :interests, :speech_style)
  end

  def profile_note
    [
      ai_account_params[:note],
      ("角色：#{ai_account_params[:role]}" if ai_account_params[:role].present?),
      ("性格：#{ai_account_params[:personality]}" if ai_account_params[:personality].present?),
      ("兴趣：#{ai_account_params[:interests]}" if ai_account_params[:interests].present?),
      ("说话风格：#{ai_account_params[:speech_style]}" if ai_account_params[:speech_style].present?),
    ].compact_blank.join("\n\n")
  end
end
