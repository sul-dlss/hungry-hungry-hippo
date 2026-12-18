# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Elements::Forms::DatepickerComponent, type: :component do
  let(:form) { ActionView::Helpers::FormBuilder.new(:work, work_form, vc_test_view_context, {}) }
  let(:work_form) { WorkForm.new }
  let(:field_name) { :release_date }

  it 'creates a date field with a label' do
    render_inline(described_class.new(form:, field_name:, label_text: 'Release date', container_classes: 'ms-2'))

    expect(page).to have_css('div.ms-2 > label.form-label:not(.visually-hidden)[for="work_release_date"]',
                             text: 'Release date')
    expect(page).to have_css('div.ms-2 > input[type="date"]#work_release_date.form-control:not(.is-invalid)')
    expect(page).to have_no_css('.field-container')
    expect(page).to have_no_css('p.form-text')
    expect(page).to have_no_css('div.invalid-feedback')
  end

  it 'hides the label' do
    render_inline(described_class.new(form:, field_name:, label_text: 'Release date', label_hidden: true))

    expect(page).to have_css('label.visually-hidden', text: 'Release date')
  end

  it 'passes input arguments to the date field' do
    render_inline(described_class.new(form:, field_name:, label_text: 'Release date', input_min: '2026-01-01',
                                      input_max: '2027-01-01'))

    expect(page).to have_css('input[type="date"][min="2026-01-01"][max="2027-01-01"]')
  end

  it 'describes the field with help text' do
    render_inline(described_class.new(form:, field_name:, label_text: 'Release date', help_text: 'Pick a date'))

    expect(page).to have_css('input[aria-describedby="work_release_date_help"]')
    expect(page).to have_css('p.form-text#work_release_date_help', text: 'Pick a date')
  end

  context 'when the field has an error' do
    before do
      work_form.errors.add(field_name, 'must be in the future')
    end

    it 'renders the error before the help text' do
      render_inline(described_class.new(form:, field_name:, label_text: 'Release date', help_text: 'Pick a date'))

      expect(page).to have_css('input.form-control.is-invalid[aria-invalid="true"]')
      expect(page).to have_css('input + div.invalid-feedback#work_release_date_error', text: 'must be in the future')
      expect(page).to have_css('div.invalid-feedback + div > p.form-text', text: 'Pick a date')
    end
  end
end
