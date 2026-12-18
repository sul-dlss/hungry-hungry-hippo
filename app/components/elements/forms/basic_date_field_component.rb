# frozen_string_literal: true

module Elements
  module Forms
    # Basic date input, rendered by DatepickerComponent.
    class BasicDateFieldComponent < SdrViewComponents::Forms::BasicComponent
      def call
        form.date_field field_name, class: classes, **args
      end

      def classes
        merge_classes('form-control', @classes)
      end
    end
  end
end
