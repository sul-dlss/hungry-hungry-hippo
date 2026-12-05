# frozen_string_literal: true

# Legacy deserializer (see ApplicationSerializer) for CollectionForm
class CollectionFormSerializer < ApplicationSerializer
  def klass
    CollectionForm
  end
end
