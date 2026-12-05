# frozen_string_literal: true

# Legacy deserializer (see ApplicationSerializer) for Admin::CollectionReportForm
class CollectionReportFormSerializer < ApplicationSerializer
  def klass
    Admin::CollectionReportForm
  end
end
