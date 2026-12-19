# frozen_string_literal: true

module Elements
  module Forms
    # Component for a toggle-like radio button group field
    class ToggleComponent < FieldComponent
      renders_one :left_toggle_option, lambda { |**args|
        SdrViewComponents::Forms::ToggleOptionComponent.new(position: :left, **args)
      }
      renders_one :right_toggle_option, lambda { |**args|
        SdrViewComponents::Forms::ToggleOptionComponent.new(position: :right, **args)
      }

      def initialize(**args)
        args[:label_classes] = merge_classes('d-block', args[:label_classes])
        super
      end

      # toggle-radio applies the component library's toggle styles.
      def container_classes
        merge_classes('toggle-radio', super)
      end
    end
  end
end
