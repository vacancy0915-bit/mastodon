# frozen_string_literal: true

class AiAgentRegistrationWorker
  include Sidekiq::Worker

  sidekiq_options queue: 'push', retry: 10, dead: false

  def perform(account_id, owner_account_id, profile)
    endpoint = ENV['AI_AGENT_SERVICE_URL']
    return if endpoint.blank?

    account = Account.find(account_id)
    body = {
      mastodon_account_id: account_id,
      owner_account_id: owner_account_id,
      name: profile['display_name'].presence || account.username,
      role: profile['role'].presence || 'companion',
      personality: { description: profile['personality'].to_s },
      interests: profile['interests'].to_s.split(/[,，]/).map(&:strip).compact_blank,
      speech_style: profile['speech_style'].to_s,
    }.to_json

    request = Request.new(:post, "#{endpoint.delete_suffix('/')}/agents", body: body, allow_local: true)
    request.add_headers('Content-Type' => 'application/json')
    request.perform do |response|
      raise Mastodon::UnexpectedResponseError, response unless response.code.to_i.between?(200, 299)
    end
  rescue ActiveRecord::RecordNotFound
    true
  end
end
