# frozen_string_literal: true

module Elements
  module Forms
    # Basic day of the month select, rendered by SelectDayFieldComponent.
    class BasicSelectDayComponent < BasicSelectDatePartComponent
      def call
        select_day(value, date_options, html_options)
      end
    end
  end
end
