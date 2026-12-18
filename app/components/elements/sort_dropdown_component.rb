# frozen_string_literal: true

module Elements
  # Component for rendering a dropdown of sorting options.
  class SortDropdownComponent < ApplicationComponent
    renders_many :sort_options, lambda { |label:, link:|
      SdrViewComponents::Elements::Navigation::DropdownLinkComponent.new(label:, link:)
    }

    def initialize(classes: [])
      @classes = classes
      super()
    end

    def classes
      merge_classes('dropdown', @classes)
    end
  end
end
