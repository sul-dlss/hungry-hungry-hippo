# frozen_string_literal: true

# Deserializes ActiveJob arguments that H3's per-form serializers (WorkFormSerializer and friends) wrote
# before FormSerializer replaced them, so that jobs enqueued (or awaiting a retry) across a deploy still run.
# ActiveJob finds these serializers by the name stored in each argument, so they need not be registered,
# and they no longer serialize anything.
# TODO: Remove these legacy serializers once no jobs serialized in the old format remain.
class ApplicationSerializer < ActiveJob::Serializers::ObjectSerializer
  def serialize?(_argument)
    false
  end

  def deserialize(hash)
    klass.new(**hash.except('_aj_serialized'))
  end

  def klass
    raise NotImplementedError, 'Override this in any subclasses'
  end
end
