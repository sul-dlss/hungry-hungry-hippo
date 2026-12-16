# frozen_string_literal: true

# FormSerializer serializes every ApplicationForm passed to a job.
Rails.application.config.active_job.custom_serializers << FormSerializer
