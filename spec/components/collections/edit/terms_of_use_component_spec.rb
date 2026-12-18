# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Collections::Edit::TermsOfUseComponent, type: :component do
  subject(:component) { described_class.new(form:) }

  let(:form) { ActionView::Helpers::FormBuilder.new(:collection, collection_form, vc_test_view_context, {}) }
  let(:collection_form) { CollectionForm.new(custom_rights_statement_option: 'provided') }

  it 'renders each radio before its label, with the textareas inside their radio containers' do
    render_inline(component)

    expect(page).to have_css('fieldset[data-controller="radio"] legend', text: 'Include a custom use statement?')
    %w[no provided depositor_selects].each do |value|
      expect(page).to have_css("div.form-check > input#collection_custom_rights_statement_option_#{value}:first-child" \
                               '[data-radio-target="radio"][data-action="radio#toggle"] ' \
                               '+ label.form-check-label')
    end
    expect(page).to have_css('div.form-check.pt-2:has(#collection_custom_rights_statement_option_provided) ' \
                             'textarea#collection_provided_custom_rights_statement')
    expect(page).to have_css('div.form-check.pt-2:has(#collection_custom_rights_statement_option_depositor_selects) ' \
                             'textarea#collection_custom_rights_statement_instructions')
  end

  context 'when the use statement option is invalid' do
    let(:collection_form) { CollectionForm.new(custom_rights_statement_option: 'bogus').tap(&:validate) }

    it 'renders one error for the group and points each radio at it' do
      render_inline(component)

      expect(page).to have_css('.invalid-feedback#collection_custom_rights_statement_option_error', count: 1)
      expect(page).to have_css('input[type="radio"][aria-invalid="true"]' \
                               '[aria-describedby="collection_custom_rights_statement_option_error"]', count: 3)
    end
  end
end
