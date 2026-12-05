# frozen_string_literal: true

# Legacy deserializer (see ApplicationSerializer) for WorkReportForm
class WorkReportFormSerializer < ApplicationSerializer
  def klass
    Admin::WorkReportForm
  end
end
