# frozen_string_literal: true

# Form for an Article work
class ArticleWorkForm < BaseWorkForm
  include FilesRequired

  # Removing blank keywords and contact emails has the effect of not requiring any.
  prunes_blank :keywords, :contact_emails

  before_validation do
    # Force doi_option to be 'no' for all ArticleWorkForm instances
    # since we do not assign DOIs for Article works.
    self.doi_option = 'no'
  end

  validates :article_version_identification,
            presence: { message: I18n.t('validations.fields.version_identification.required') },
            on: :deposit
end
