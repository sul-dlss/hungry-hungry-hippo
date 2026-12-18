# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Collections::Edit::AccessSettingsComponent, type: :component do
  subject(:component) { described_class.new(form:) }

  let(:form) { ActionView::Helpers::FormBuilder.new(:collection, collection_form, vc_test_view_context, {}) }
  let(:collection_form) { CollectionForm.new }

  it 'renders each radio with its own label' do
    render_inline(component)

    %w[release_option_immediate release_option_depositor_selects
       access_world access_stanford access_depositor_selects
       doi_option_yes doi_option_no doi_option_depositor_selects].each do |id|
      expect(page).to have_css("div.form-check input[type='radio'][id='collection_#{id}']")
      expect(page).to have_css("div.form-check label.form-check-label[for='collection_#{id}']")
    end
  end

  it 'keeps the release duration select inside the depositor selects radio container' do
    render_inline(component)

    expect(page).to have_css('div.form-check.d-flex:has(#collection_release_option_depositor_selects) ' \
                             'label.order-1[for="collection_release_option_depositor_selects"]')
    expect(page).to have_css('div.form-check.d-flex:has(#collection_release_option_depositor_selects) ' \
                             'div.order-2 select#collection_release_duration')
  end

  context 'with invalid radio values' do
    let(:collection_form) { CollectionForm.new(release_option: 'bogus', access: 'bogus', doi_option: 'bogus') }

    before { collection_form.validate }

    it 'renders one error per group and describes each radio by it' do
      render_inline(component)

      %w[release_option access doi_option].each do |field|
        expect(page).to have_css("div.invalid-feedback#collection_#{field}_error", count: 1)
        expect(page).to have_css("input[type='radio'][name='collection[#{field}]']" \
                                 "[aria-invalid='true'][aria-describedby='collection_#{field}_error']",
                                 minimum: 2)
      end
    end
  end
end
