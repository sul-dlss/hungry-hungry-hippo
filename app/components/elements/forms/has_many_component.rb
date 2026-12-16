# frozen_string_literal: true

module Elements
  module Forms
    # Encapsulates a has_many (repeatable) form, including adding and removing nested models.
    # NOTE: Use the `NestedComponentPresenter` to invoke this component; do not directly instantiate it.
    class HasManyComponent < ApplicationComponent
      renders_one :before_section # Optional

      def initialize(form:, model_class:, field_name:, form_component:, hidden_label: false, bordered: true, # rubocop:disable Metrics/ParameterLists, Metrics/MethodLength, Metrics/AbcSize
                     reorderable: false, single_field: false, fieldset_classes: [], skip_tooltip: false,
                     fieldset_id: nil, hide_add_button: false, add_button_data: {}, column_classes: ['col'],
                     separated: false, nested_buttons_classes: [], render_empty: true, label_text: nil, tooltip: nil,
                     mark_required: false)
        @form = form
        @model_class = model_class
        @field_name = field_name
        @form_component = form_component
        @hidden_label = hidden_label
        @bordered = bordered
        @reorderable = reorderable
        @single_field = single_field
        @fieldset_classes = fieldset_classes
        @fieldset_id = fieldset_id
        # We need to be able to skip tooltips in nested components because
        # related link tooltips in the collection and work design are in
        # different spots. In the collection design, the tooltip has been
        # rendered in a parent element of the DOM, so rendering the tooltip
        # within this component would cause repetition and confusion.
        @skip_tooltip = skip_tooltip
        @hide_add_button = hide_add_button
        @add_button_data = add_button_data
        @add_button_data[:action] = merge_actions('click->nested-form#add', @add_button_data[:action])
        @column_classes = column_classes
        @separated = separated
        @nested_buttons_classes = nested_buttons_classes
        @render_empty = render_empty
        @label_text = label_text
        @tooltip = tooltip
        @mark_required = mark_required
        # Associations declared with `prepopulate:` get blank members to fill in, as in Argo B3.
        # Prepopulating tops up rather than replaces, so rendering several of a form's associations is fine.
        form.object.prepopulate!
        super()
      end

      attr_reader :form, :model_class, :field_name, :form_component, :hidden_label, :fieldset_classes, :fieldset_id,
                  :add_button_data, :column_classes, :mark_required

      def label_text
        @label_text || nested_form_translation(:legend)
      end

      def tooltip
        return if skip_tooltip?

        @tooltip || nested_form_translation(:tooltip_html)
      end

      def help_text
        nested_form_translation(:help_html)
      end

      def render_empty?
        @render_empty
      end

      def skip_tooltip?
        @skip_tooltip
      end

      def bordered?
        @bordered
      end

      def separated?
        @separated
      end

      def add_button_label
        "+ Add another #{model_class.model_name.singular.humanize(capitalize: false)}"
      end

      def container_classes
        merge_classes(%w[container], bordered? ? [] : %w[p-0])
      end

      def row_classes
        extra_classes = []
        extra_classes = %w[p-3 border border-3 border-light-subtle border-opacity-75 mb-3] if bordered?
        extra_classes = %w[border-top border-bottom align-items-center] if separated?

        merge_classes(%w[row form-instance], extra_classes)
      end

      def nested_buttons_classes
        merge_classes(@nested_buttons_classes, %w[col-md-auto d-flex],
                      single_field? ? %w[align-items-stretch] : %w[flex-column])
      end

      def add_button_classes
        'my-0'
      end

      def reorderable?
        @reorderable
      end

      def fieldset_data
        {
          controller: ['nested-form', reorderable? ? 'nested-form-reorder' : nil].compact.join(' '),
          nested_form_selector_value: '.form-instance',
          nested_form_add_when_empty_value: !hide_add_button?
        }
      end

      def single_field?
        # whether there is a single visible field in the form, to determine button placement
        @single_field
      end

      def hide_add_button?
        @hide_add_button
      end

      # A component can hide the delete button by providing a `hide_repeatable_nested_delete_button?`
      # method that returns true.
      # This can be used for a required field that the user cannot delete.
      def hide_delete_button?(form_component_instance:)
        form_component_instance.try(:hide_delete_button?) || false
      end

      def delete_button_label(form_component_instance:)
        form_component_instance.try(:delete_button_label) || 'Clear'
      end

      def template_model
        model_class.new.tap do |form_instance|
          form_instance.prepopulate! if form_instance.respond_to?(:prepopulate!)
        end
      end

      def nested_form_translation(key)
        helpers.t("#{form.object.locales_key}.nested_forms.#{field_name}.#{key}", default: nil) ||
          helpers.t("form.nested_forms.#{field_name}.#{key}", default: nil)
      end
    end
  end
end
