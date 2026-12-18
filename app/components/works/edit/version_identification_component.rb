# frozen_string_literal: true

module Works
  module Edit
    # Component for rendering the article version identification field.
    class VersionIdentificationComponent < ApplicationComponent
      def initialize(form:, **args)
        @form = form
        @args = args
        super()
      end

      attr_reader :form, :args

      def call
        render SdrViewComponents::Forms::SelectFieldComponent
          .new(form:,
               field_name: :article_version_identification,
               options: BaseWorkForm::ARTICLE_VERSION_IDENTIFICATION_OPTIONS,
               label_text: I18n.t('article_form.fields.version_identification.label'),
               label_tooltip: I18n.t('article_form.fields.version_identification.tooltip_html'),
               input_style: 'max-width: 500px;',
               label_classes: 'fw-bold',
               label_mark_required: true,
               mark_required: true,
               prompt: 'Select...',
               container_classes: 'mb-4',
               **args)
      end
    end
  end
end
