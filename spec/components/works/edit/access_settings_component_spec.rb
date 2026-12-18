# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Works::Edit::AccessSettingsComponent, type: :component do
  let(:form) { ActionView::Helpers::FormBuilder.new(nil, work_form, vc_test_view_context, {}) }
  let(:work_form) do
    WorkForm.new(access: 'stanford', release_option: work_release_option, release_date: work_release_date,
                 max_release_date: work_max_release_date)
  end
  let(:collection) do
    instance_double(Collection, depositor_selects_access?: depositor_select_access,
                                immediate_release_option?: immediate_release,
                                max_release_date:)
  end

  let(:immediate_release) { true }
  let(:depositor_select_access) { false }
  let(:max_release_date) { Time.zone.today + 1.year }
  let(:work_release_option) { 'immediate' }
  let(:work_release_date) { nil }
  let(:work_max_release_date) { max_release_date }

  context 'when the depositor selects access' do
    let(:depositor_select_access) { true }

    it 'renders the select' do
      render_inline(described_class.new(form:, collection:))

      expect(page).to have_select('Who can download the files?', options: ['Stanford Community', 'Everyone'])
    end
  end

  context 'when the collection specifies access' do
    it 'states the access and renders a hidden field' do
      render_inline(described_class.new(form:, collection:))

      expect(page).to have_css('h3', text: with_required_field_mark('Download access'))
      expect(page).to have_text('The files in your deposit will be downloadable by the Stanford Community.')
      expect(page).to have_field('access', type: 'hidden', with: 'stanford')
    end
  end

  context 'when the collection specifies immediate release' do
    it 'states the immediate release and renders a hidden field' do
      render_inline(described_class.new(form:, collection:))

      expect(page).to have_text('Your files will be available shortly after the deposit is completed.')
      expect(page).to have_field('release_option', type: 'hidden', with: 'immediate')
      expect(page).to have_no_css('fieldset')
      expect(page).to have_css('h3', text: with_required_field_mark('Release date'))
      expect(page).to have_no_css('label', text: 'Release date')
    end
  end

  context 'when the collection specifies immediate release and the work already has a release date' do
    let(:work_release_date) { Time.zone.today + 2.years }
    let(:work_release_option) { 'delay' }

    it 'allows the user to choose, but the date cannot be changed' do
      render_inline(described_class.new(form:, collection:))

      expect(page).to have_field('release_option', type: 'radio', with: 'delay', checked: true)
      expect(page).to have_css('label[for="release_option_delay"]', text: "On #{work_release_date}")
      expect(page).to have_field('release_date', type: 'hidden', with: work_release_date.iso8601)
      expect(page).to have_no_css("div[data-controller='datepicker']")
      expect(page).to have_field('max_release_date', type: 'hidden', with: work_max_release_date.iso8601)
    end
  end

  context 'when the depositor selects release date and work already has a release date after the release duration' do
    let(:immediate_release) { false }
    let(:work_release_date) { Time.zone.today + 2.years }
    let(:work_max_release_date) { work_release_date }
    let(:work_release_option) { 'delay' }

    it 'renders the radio buttons and datepicker with a maximum date of the release date' do
      render_inline(described_class.new(form:, collection:))

      expect(page).to have_text('Select when the files in your deposit will be downloadable')
      expect(page).to have_field('release_option', type: 'radio', with: 'immediate')
      expect(page).to have_field('release_option', type: 'radio', with: 'delay', checked: true)
      expect(page).to have_field('release_date', type: :date, with: work_release_date.iso8601)
      expect(page).to have_text("Date must be before #{work_release_date.strftime('%m/%d/%Y')}")
      expect(page).to have_field('max_release_date', type: 'hidden', with: work_max_release_date.iso8601)
    end
  end

  context 'when the depositor selects release date' do
    let(:immediate_release) { false }

    it 'renders the radio buttons and datepicker' do
      render_inline(described_class.new(form:, collection:))

      expect(page).to have_text('Select when the files in your deposit will be downloadable')
      expect(page).to have_field('release_option', type: 'radio', with: 'immediate', checked: true)
      expect(page).to have_field('release_option', type: 'radio', with: 'delay')
      expect(page).to have_field('release_date', type: :date)
      expect(page).to have_text("Date must be before #{work_max_release_date.strftime('%m/%d/%Y')}")
      expect(page).to have_field('max_release_date', type: 'hidden', with: work_max_release_date.iso8601)
      expect(page).to have_css('fieldset legend', text: 'Release date')
      expect(page).to have_css('fieldset input[type="radio"][name="release_option"]', count: 2)
      expect(page).to have_css('.form-check:has(input[value="delay"]) input[type="date"][name="release_date"]')
    end
  end

  context 'when the release option is invalid' do
    let(:immediate_release) { false }

    before { work_form.errors.add(:release_option, 'is not included in the list') }

    it 'renders one error for the radio buttons' do
      render_inline(described_class.new(form:, collection:))

      expect(page).to have_css('input[type="radio"][aria-invalid="true"][aria-describedby="release_option_error"]',
                               count: 2)
      expect(page).to have_css('.invalid-feedback#release_option_error', text: 'is not included in the list', count: 1)
    end
  end

  context 'when showing individual file visibility option' do
    it 'shows the individual file visibility option' do
      render_inline(described_class.new(form:, collection:))

      expect(page).to have_css('h3', exact_text: 'Individual file visibility')
      expect(page).to have_text('You can prevent individual files from being displayed on the public webpage')
    end
  end

  context 'when not showing individual file visibility option' do
    it 'does not show the individual file visibility option' do
      render_inline(described_class.new(form:, collection:, individual_file_visibility_option: false))

      expect(page).to have_no_text('You can prevent individual files from being displayed on the public webpage')
    end
  end
end
