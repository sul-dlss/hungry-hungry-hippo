# frozen_string_literal: true

module Elements
  module Forms
    # Component for form day of the month fields. SVC has no equivalent, so this stays local.
    class SelectDayFieldComponent < SdrViewComponents::Forms::FieldComponent
      def input_component
        BasicSelectDayComponent.new(form:, field_name:, **input_args)
      end
    end
  end
end
