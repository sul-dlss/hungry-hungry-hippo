# frozen_string_literal: true

module Elements
  module Forms
    # Component for form month fields. SVC has no equivalent, so this stays local.
    class SelectMonthFieldComponent < SdrViewComponents::Forms::FieldComponent
      def input_component
        BasicSelectMonthComponent.new(form:, field_name:, **input_args)
      end
    end
  end
end
