# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Elements::Forms::SelectMonthFieldComponent, type: :component do
  let(:form) do
    ActionView::Helpers::FormBuilder.new('work[publication_date_attributes]', date_form, vc_test_view_context,
                                         { html: { id: 'work-form' } })
  end
  let(:date_form) { DateForm.new(year: 2020, month: 3, day: 4) }
  let(:field_name) { :month }

  it 'creates field with label' do
    render_inline(described_class.new(form:, field_name:, label_text: 'Month',
                                      input_data: { action: 'form-date#update' }))

    expect(page).to have_css('div:not([class]) > label.form-label:not(.visually-hidden)' \
                             '[for="work_publication_date_attributes_month"]', text: 'Month')
    expect(page).to have_css('label + select#work_publication_date_attributes_month.form-select:not(.is-invalid)' \
                             '[name="work[publication_date_attributes][month]"][form="work-form"]' \
                             '[data-action="form-date#update"]:not([aria-invalid])')
    expect(page).to have_css('option[value=""]', text: '')
    expect(page).to have_css('option[value="1"]', text: 'January')
    expect(page).to have_css('option[value="3"][selected]')
    expect(page.all('option').length).to eq(13)
    expect(page).to have_no_css('p.form-text')
    expect(page).to have_no_css('div.invalid-feedback')
  end

  context 'when help text is provided' do
    it 'creates field with help text' do
      render_inline(described_class.new(form:, field_name:, label_text: 'Month', help_text: 'About this field'))

      expect(page).to have_css('label + div > p.form-text#work_publication_date_attributes_month_help',
                               text: 'About this field')
      expect(page).to have_css('div + select[aria-describedby="work_publication_date_attributes_month_help"]')
    end
  end

  context 'when field has an error' do
    before do
      date_form.errors.add(field_name, 'is required')
    end

    it 'creates field with invalid feedback' do
      render_inline(described_class.new(form:, field_name:, label_text: 'Month', mark_required: true))

      expect(page).to have_css('select.form-select.is-invalid[aria-invalid="true"][aria-required="true"]' \
                               '[aria-describedby="work_publication_date_attributes_month_error"]')
      expect(page).to have_css('select + div.invalid-feedback.is-invalid#work_publication_date_attributes_month_error',
                               text: 'is required')
    end
  end
end
