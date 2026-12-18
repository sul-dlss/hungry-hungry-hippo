# frozen_string_literal: true

module Elements
  module Forms
    # Base for selects built with Rails' select_day / select_month helpers.
    # These are not called on a form builder, so the builder's machinery is provided here.
    class BasicSelectDatePartComponent < SdrViewComponents::Forms::BasicComponent
      # field_error_proc doesn't apply outside the form builder, so is-invalid is added here.
      def classes
        merge_classes('form-select', form.object.errors[field_name].present? ? 'is-invalid' : nil, @classes)
      end

      private

      def value
        form.object.public_send(field_name)
      end

      # The prefix is the form's object name, e.g., work[publication_date_attributes]
      def date_options
        { prompt: '', field_name:, prefix: form.object_name }
      end

      def html_options
        { class: classes, form: form.id, **args }
      end
    end
  end
end
