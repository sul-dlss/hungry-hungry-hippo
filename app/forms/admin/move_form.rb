# frozen_string_literal: true

module Admin
  # Admin form object for moving a work to a different collection.
  class MoveForm < ApplicationForm
    attribute :collection_druid, :string
    normalizes :collection_druid, with: lambda { |druid|
      druid.blank? || druid.starts_with?('druid:') ? druid : "druid:#{druid}"
    }
    validates_with Admin::MoveFormValidator

    attribute :content_id, :integer
    attribute :work_form

    # Set by the controller, not submitted.
    def self.immutable_attributes
      [:work_form]
    end

    def collection
      return @collection if defined?(@collection)

      @collection = Collection.find_by(druid: collection_druid)
    end
  end
end
