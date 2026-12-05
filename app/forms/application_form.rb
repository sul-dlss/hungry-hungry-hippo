# frozen_string_literal: true

# The base class for all form classes
class ApplicationForm < Voids::Base
  class << self
    # Override in subclasses if needed, e.g., to prevent the 'druid' param from being permitted
    def immutable_attributes
      []
    end

    # Use in controllers to validate expected parameters for forms.
    # Nested attributes list the nested form's own permitted params, e.g.,
    # `contributors_attributes: [:first_name, ..., { affiliations_attributes: [...] }]`.
    def permitted_params
      user_editable_attributes + nested_association_attributes
    end

    # Use in controllers to read the form's submitted params: {} if absent, or, if required, a
    # 400 Bad Request (ActionController::ParameterMissing).
    # permit rather than expect, since expect drops fields_for nested attributes.
    def params_from(params, required: false)
      param_key = model_name.param_key
      form_params = required ? params.require(param_key) : params.fetch(param_key, {})
      # A malformed submission (e.g., `work=invalid`) is a 400, as with params.expect.
      raise ActionController::ParameterMissing, param_key unless form_params.is_a?(ActionController::Parameters)

      form_params.permit(permitted_params)
    end

    private

    def user_editable_attributes
      (attribute_names.map(&:to_sym) - immutable_attributes.map(&:to_sym)).map do |attribute_name|
        # Could not find a way to determine when attribute is an array.
        # This approach is based on the assumption that every attribute will
        # have a type EXCEPT for arrays.
        type_for_attribute(attribute_name).type.nil? ? { attribute_name => [] } : attribute_name
      end
    end

    # Associations whose target class does not respond to permitted_params are not
    # user-editable via forms and are skipped.
    def nested_association_attributes
      associations.filter_map do |association_name, association|
        target_class = association[:class_name].constantize
        next unless target_class.respond_to?(:permitted_params)

        { "#{association_name}_attributes": target_class.permitted_params }
      end
    end
  end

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
