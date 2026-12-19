# frozen_string_literal: true

module Edit
  # Component for the work subtypes field
  class WorkSubtypesComponent < ApplicationComponent
    def initialize(form:, work_type:, label:, tooltip: nil, more_options: false, minimum_terms: 0, # rubocop:disable Metrics/ParameterLists
                   error_field_name: nil, required_subtypes: [], help_text: nil, legend_classes: [])
      @form = form
      @work_type = work_type
      @label = label
      @more_options = more_options
      @minimum_terms = minimum_terms
      @error_field_name = error_field_name
      @tooltip = tooltip
      @required_subtypes = required_subtypes
      @help_text = help_text
      @legend_classes = legend_classes
      super()
    end

    attr_reader :form, :work_type, :minimum_terms, :error_field_name, :tooltip, :required_subtypes, :help_text,
                :legend_classes

    def more_options?
      @more_options
    end

    def data
      {
        work_type_target: 'subtypeSection',
        work_type:
      }
    end

    def input_data
      {
        action: 'work-type#clearInvalidStatus'
      }
    end

    def work_subtypes
      @work_subtypes ||= WorkType.subtypes_for(work_type)
    end

    def more_types
      WorkType.more_types - work_subtypes - [work_type]
    end

    def collapse_id
      "more-options-#{work_type.parameterize}"
    end

    def term_phrase
      case minimum_terms
      when 2
        'two terms'
      when 1
        'one term'
      else
        raise ArgumentError, "minimum_terms must be 1 or 2, not #{minimum_terms}"
      end
    end

    def fieldset_aria
      SdrViewComponents::Forms::InvalidFeedbackSupport.arias_for(form:, field_name: error_field_name)
    end

    def disabled_params
      { disabled_values: required_subtypes, disabled_checkbox_classes: 'opacity-100 bg-dark',
        disabled_label_classes: 'opacity-100' }
    end

    def required_subtype_text
      required_subtype_labels = required_subtypes.map { |subtype| "\"#{subtype}\"" }
      "The collection manager has selected #{required_subtype_labels.to_sentence} as the " \
        "#{'subtype'.pluralize(required_subtypes.count)} for all deposits in this collection. You may select " \
        'additional subtypes below.'
    end

    def subtypes_required?
      minimum_terms.positive?
    end

    def label
      mark_label_required(label: @label, mark_required: subtypes_required?)
    end
  end
end
