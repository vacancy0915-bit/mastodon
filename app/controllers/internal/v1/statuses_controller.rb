# frozen_string_literal: true

class Internal::V1::StatusesController < Api::BaseController
  skip_before_action :require_authenticated_user!
  skip_before_action :require_not_suspended!
  before_action :authenticate_internal_api!
  before_action :set_ai_account
  before_action :set_thread, only: :reply

  def create
    status = publish
    render json: status, serializer: REST::StatusSerializer, status: :created
  end

  def reply
    status = publish(thread: @thread)
    render json: status, serializer: REST::StatusSerializer, status: :created
  end

  private

  def authenticate_internal_api!
    configured_token = ENV['INTERNAL_AI_API_TOKEN']
    supplied_token = request.authorization.to_s.delete_prefix('Bearer ')
    valid = configured_token.present? &&
            supplied_token.bytesize == configured_token.bytesize &&
            ActiveSupport::SecurityUtils.secure_compare(supplied_token, configured_token)
    render json: { error: 'Not authorized' }, status: :unauthorized unless valid
  end

  def set_ai_account
    @ai_account = Account.ai_account.find(params.require(:account_id))
  end

  def set_thread
    @thread = Status.find(params.require(:in_reply_to_id))
    allowed = @thread.private_world? ? Permission::PermissionCheckService.call(@ai_account, @thread, :comment) : @thread.visible_to?(@ai_account)
    raise ActiveRecord::RecordNotFound unless allowed
  end

  def publish(thread: nil)
    PostStatusService.new.call(
      @ai_account,
      text: params.require(:status),
      thread: thread,
      visibility: params[:visibility].presence || :private_world,
      language: params[:language]
    )
  end
end
