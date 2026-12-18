# frozen_string_literal: true

require 'rails_helper'

RSpec.describe RelatedWorks::EditComponent, type: :component do
  let(:form) { ActionView::Helpers::FormBuilder.new('related_work', RelatedWorkForm.new, vc_test_view_context, {}) }

  before { render_inline(described_class.new(form:)) }

  it 'renders the use_citation radios in a radio-controlled fieldset' do
    expect(page).to have_css('fieldset[data-controller="radio"] legend', text: 'Related work')
    expect(page).to have_field('Full link for a related work', type: 'radio', with: 'false')
    expect(page).to have_field('Enter full citation for related work', type: 'radio', with: 'true')
    expect(page).to have_css('label[for="related_work_use_citation_false"] em')
  end

  it 'keeps each input inside its radio form-check' do
    identifier_check = page.find('input#related_work_use_citation_false').ancestor('.form-check')
    expect(identifier_check).to have_field('related_work_identifier', type: 'text')
    expect(identifier_check).to have_css('input[data-radio-target="radio"][data-action="radio#toggle"]')

    citation_check = page.find('input#related_work_use_citation_true').ancestor('.form-check')
    expect(citation_check).to have_css('textarea#related_work_citation')
  end
end
