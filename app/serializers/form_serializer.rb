# frozen_string_literal: true

require 'voids/form_serializer'

# Serializer for ApplicationForm objects to be used with ActiveJob (see Voids::FormSerializer).
# A job gets back the same form class that was enqueued.
class FormSerializer < Voids::FormSerializer
  # Checks if an argument should be serialized by this serializer.
  def klass
    ApplicationForm
  end
end
