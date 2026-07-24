# frozen_string_literal: true

class Api::V1::Timelines::HomeController < Api::V1::Timelines::BaseController
  before_action -> { doorkeeper_authorize! :read, :'read:statuses' }
  before_action :require_user!

  PERMITTED_PARAMS = %i(local limit).freeze

  def show
    with_read_replica do
      @statuses = load_statuses
      @relationships = StatusRelationshipsPresenter.new(@statuses, current_user&.account_id)
    end

    render json: @statuses,
           each_serializer: REST::StatusSerializer,
           relationships: @relationships
  end

  private

  def load_statuses
    preloaded_home_statuses
  end

  def preloaded_home_statuses
    preload_collection home_statuses, Status
  end

  def home_statuses
    allowed = Permission::AllowedResourcesQuery.new(current_account)
    statuses = Status.where(account_id: allowed.account_ids).or(Status.where(id: allowed.status_ids))
    statuses = statuses.where(Status.arel_table[:id].lt(params[:max_id])) if params[:max_id].present?
    statuses = statuses.where(Status.arel_table[:id].gt(params[:since_id])) if params[:since_id].present?
    statuses = statuses.where(Status.arel_table[:id].gt(params[:min_id])) if params[:min_id].present?

    statuses.recent.limit(limit_param(DEFAULT_STATUSES_LIMIT) * 2).select { |status| status.visible_to?(current_account) }.first(limit_param(DEFAULT_STATUSES_LIMIT))
  end

  def next_path
    api_v1_timelines_home_url next_path_params
  end

  def prev_path
    api_v1_timelines_home_url prev_path_params
  end
end
