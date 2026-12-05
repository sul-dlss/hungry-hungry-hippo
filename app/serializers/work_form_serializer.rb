# frozen_string_literal: true

# Legacy deserializer (see ApplicationSerializer) for WorkForm
class WorkFormSerializer < ApplicationSerializer
  def klass
    BaseWorkForm
  end
end
