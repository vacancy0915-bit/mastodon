# frozen_string_literal: true

Fabricator(:access_grant) do
  owner_account  { Fabricate(:account) }
  target_account { Fabricate(:account) }
  resource       { |attrs| Fabricate(:account, account_type: :ai, world_owner: attrs[:owner_account]) }
  permission_level :view
end
