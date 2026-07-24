# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Ai::TransferOwnershipService do
  it 'transfers the AI and records its ownership history' do
    old_owner = Fabricate(:account)
    new_owner = Fabricate(:account)
    ai_account = Fabricate(:account, account_type: :ai, world_owner: old_owner)

    described_class.new.call(ai_account, new_owner)

    expect(ai_account.reload.world_owner).to eq(new_owner)
    expect(AiOwnershipHistory.last).to have_attributes(ai_account: ai_account, from_owner: old_owner, to_owner: new_owner)
  end
end
