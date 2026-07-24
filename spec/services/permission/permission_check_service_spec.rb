# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Permission::PermissionCheckService do
  subject(:allowed) { described_class.call(viewer, resource, action) }

  let(:owner) { Fabricate(:account) }
  let(:viewer) { Fabricate(:account) }
  let(:ai_account) { Fabricate(:account, account_type: :ai, world_owner: owner) }
  let(:resource) { ai_account }
  let(:action) { :view }

  it 'allows the owner to access their AI' do
    expect(described_class.call(owner, ai_account, :view)).to be true
  end

  it 'denies an account without a grant' do
    expect(allowed).to be false
  end

  it 'allows an account with a sufficient grant' do
    Fabricate(:access_grant, owner_account: owner, target_account: viewer, resource: ai_account, permission_level: :interact)

    expect(allowed).to be true
    expect(described_class.call(viewer, ai_account, :favourite)).to be true
  end

  it 'does not allow interaction with a view-only grant' do
    Fabricate(:access_grant, owner_account: owner, target_account: viewer, resource: ai_account, permission_level: :view)

    expect(described_class.call(viewer, ai_account, :comment)).to be false
  end

  it 'applies an account grant to private-world statuses by that AI' do
    status = Fabricate(:status, account: ai_account, visibility: :private_world)
    Fabricate(:access_grant, owner_account: owner, target_account: viewer, resource: ai_account)

    expect(described_class.call(viewer, status, :view)).to be true
  end
end
