# frozen_string_literal: true

Fabricator(:ai_world) do
  owner_account { Fabricate(:account) }
  status :active
end
