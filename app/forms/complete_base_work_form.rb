# frozen_string_literal: true

# Base form for a Work that validates completeness.
# Completeness (as defined here) are required for Works or GitHub Repositories, but not Articles.
class CompleteBaseWorkForm < BaseWorkForm
  validate :contributor_presence, on: :deposit

  prunes_blank :keywords, keep_all_if_all_blank: true

  prunes_blank :contact_emails, keep_all_if_all_blank: -> { works_contact_email.blank? }

  validates :abstract,
            presence: { message: I18n.t('work_form.fields.abstract.validations.blank') },
            on: :deposit

  validates :license,
            presence: { message: I18n.t('work_form.fields.license.validations.blank') },
            on: :deposit

  validates :work_type, presence: { message: I18n.t('work_form.fields.work_type.validations.required') }, on: :deposit

  def contributor_presence
    return if contributors.any? { |contributor| !contributor.empty? }

    errors.add(:contributors, I18n.t('work_form.fields.contributors.validations.minimum'))
  end
end
