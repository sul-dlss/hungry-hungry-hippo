# frozen_string_literal: true

module Elements
  module Forms
    # Basic month select, rendered by SelectMonthFieldComponent.
    class BasicSelectMonthComponent < BasicSelectDatePartComponent
      def call
        select_month(value, date_options, html_options)
      end
    end
  end
end
