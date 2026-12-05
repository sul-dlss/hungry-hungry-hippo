# frozen_string_literal: true

# FormSerializer serializes every ApplicationForm. The legacy per-form serializers (see ApplicationSerializer)
# only deserialize jobs enqueued before it, and ActiveJob finds them by name, so they aren't registered.
Rails.application.config.active_job.custom_serializers << FormSerializer
