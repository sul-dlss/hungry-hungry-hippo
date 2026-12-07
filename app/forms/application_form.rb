# frozen_string_literal: true

# The base class for all form classes
class ApplicationForm < Voids::Base
  # Strong parameters: permitted_params, immutable_attributes (override in subclasses, e.g., to keep
  # 'druid' from being permitted), and params_from for controllers.
  include Voids::PermittedParams

  # @return [Array<String>] a list of validation errors for this form and any nested forms.
  #   The errors are formatted as "<model name> <attribute>: <error_type>", where nested
  #   errors are keyed by association and index, e.g., "Work contributors[0].first_name: ...".
  #   This method is primarily intended for reporting validation errors to Ahoy.
  def loggable_errors
    errors.map { |error| "#{model_name} #{error.attribute}: #{error.type}" }
  end

  # Used for looking up locales.
  def locales_key
    self.class.to_s.underscore
  end
end
