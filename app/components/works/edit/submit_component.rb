# frozen_string_literal: true

module Works
  module Edit
    # Component for rendering a submit button
    class SubmitComponent < ApplicationComponent
      def initialize(work:, collection:, form: nil, classes: [], data: {}, deposit_label: 'Deposit') # rubocop:disable Metrics/ParameterLists
        @form = form
        @work = work
        @collection = collection
        @classes = classes
        @data = data
        @deposit_label = deposit_label
        super()
      end

      attr_reader :form, :work, :collection, :classes, :data, :deposit_label

      def call
        render SdrViewComponents::Forms::SubmitComponent.new(form_id: form&.id, label:, classes:, data:, value:)
      end

      def render?
        review_permissions? || deposit_permissions?
      end

      def label
        if approve_and_deposit?
          'Approve and deposit'
        elsif review?
          'Submit for review'
        else
          deposit_label
        end
      end

      def value
        review? ? 'review' : 'deposit'
      end

      def review?
        collection.review_enabled? && !review_permissions?
      end

      def review_permissions?
        @review_permissions ||= helpers.allowed_to?(:review?, collection)
      end

      def approve_and_deposit?
        work&.pending_review? && review_permissions?
      end

      def deposit_permissions?
        helpers.allowed_to?(:deposit?, work || collection, with: WorkPolicy)
      end
    end
  end
end
