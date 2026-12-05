# frozen_string_literal: true

# Legacy deserializer (see ApplicationSerializer) for ContributorForm
class ContributorFormSerializer < ApplicationSerializer
  def klass
    ContributorForm
  end
end
