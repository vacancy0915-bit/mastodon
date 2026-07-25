# frozen_string_literal: true

class AiAgentStatusEventWorker
  include Sidekiq::Worker

  sidekiq_options queue: 'push', retry: 10, dead: false

  def perform(status_id)
    endpoint = ENV['AI_AGENT_SERVICE_URL']
    return if endpoint.blank?

    status = Status.find(status_id)
    body = {
      type: 'status.created',
      id: status.id,
      account: status.account_id,
      text: status.text,
    }.to_json

    request = Request.new(:post, "#{endpoint.delete_suffix('/')}/webhooks/mastodon", body: body, allow_local: true)
    request.add_headers(
      'Content-Type' => 'application/json',
      'X-Webhook-Secret' => ENV.fetch('AI_AGENT_WEBHOOK_SECRET')
    )
    request.perform do |response|
      raise Mastodon::UnexpectedResponseError, response unless response.code.to_i.between?(200, 299)
    end
  rescue ActiveRecord::RecordNotFound
    true
  end
end
