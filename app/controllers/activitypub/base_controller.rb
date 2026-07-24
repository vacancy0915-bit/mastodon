# frozen_string_literal: true

class ActivityPub::BaseController < Api::BaseController
  include SignatureVerification
  include AccountOwnedConcern

  skip_before_action :require_authenticated_user!
  skip_before_action :require_not_suspended!
  skip_around_action :set_locale
  before_action :reject_federation!

  private

  def reject_federation!
    head :not_found if ENV.fetch('DISABLE_FEDERATION', 'true') == 'true'
  end

  def skip_temporary_suspension_response?
    false
  end
end
