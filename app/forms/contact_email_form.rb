# frozen_string_literal: true

# Form for contact emails
class ContactEmailForm < ApplicationForm
  attribute :email, :string
  validates :email, presence: true, on: :deposit
  validates :email, format: {
    with: URI::MailTo::EMAIL_REGEXP,
    allow_blank: true,
    message: I18n.t('validations.fields.contact_email.email.invalid')
  }

  # Stripped when validating rather than with `normalizes` (on assignment): emails come from Cocina
  # when building the form, and changing them then would make the roundtrip check fail.
  before_validation :strip_whitespace

  private

  def strip_whitespace
    email&.strip!
  end
end
