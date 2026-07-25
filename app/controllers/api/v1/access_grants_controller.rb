# frozen_string_literal: true

class Api::V1::AccessGrantsController < Api::BaseController
  before_action -> { doorkeeper_authorize! :read, :write }
  before_action :require_user!
  before_action :set_grant, only: :destroy

  def index
    render json: current_account.issued_access_grants.order(id: :desc).map { |grant| serialize_grant(grant) }
  end

  def create
    resource = find_resource
    grant = current_account.issued_access_grants.create!(
      target_account_id: grant_params[:target_account_id],
      resource: resource,
      permission_level: grant_params[:permission_level]
    )
    render json: serialize_grant(grant), status: :created
  end

  def destroy
    @grant.destroy!
    head :no_content
  end

  private

  def set_grant
    @grant = current_account.issued_access_grants.find(params[:id])
  end

  def find_resource
    raise ActiveRecord::RecordNotFound unless AccessGrant::RESOURCE_TYPES.include?(grant_params[:resource_type])

    grant_params[:resource_type].constantize.find(grant_params[:resource_id])
  end

  def grant_params
    params.permit(:target_account_id, :resource_type, :resource_id, :permission_level)
  end

  def serialize_grant(grant)
    {
      id: grant.id,
      target_account_id: grant.target_account_id.to_s,
      resource_type: grant.resource_type,
      resource_id: grant.resource_id.to_s,
      permission_level: grant.permission_level,
      created_at: grant.created_at.iso8601,
    }
  end
end
