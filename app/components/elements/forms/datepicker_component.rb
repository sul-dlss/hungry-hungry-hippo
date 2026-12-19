# frozen_string_literal: true

module Elements
  module Forms
    # Component for form date fields. SVC has no date field, so this stays local.
    class DatepickerComponent < SdrViewComponents::Forms::FieldComponent
      def initialize(**args)
        # H3 renders help text after the error message.
        super(variant: :help_text_below, **args)
      end

      def input_component
        BasicDateFieldComponent.new(form:, field_name:, **input_args)
      end
    end
  end
end
