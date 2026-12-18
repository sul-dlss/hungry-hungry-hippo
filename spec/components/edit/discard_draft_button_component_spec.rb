# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Edit::DiscardDraftButtonComponent, type: :component do
  let(:presenter) { WorkPresenter.new(work_form:, version_status:, work:) }
  let(:work_form) { WorkForm.new(druid: druid_fixture) }
  let(:work) { create(:work, user:) }
  let(:version_status) { instance_double(VersionStatus, discardable?: discardable) }
  let(:user) { create(:user) }

  before do
    allow(Current).to receive_messages(user:, groups: [])
  end

  context 'when discardable' do
    let(:discardable) { true }

    it 'renders the button in a delete form' do
      render_inline(described_class.new(presenter:, classes: 'ms-2 text-nowrap'))

      form = page.find("form.button_to[action=\"/works/#{druid_fixture}\"]")
      expect(form['data-turbo-frame']).to eq('_top')
      expect(form['data-turbo-confirm']).to eq('Are you sure you want to delete this draft? It cannot be undone.')
      expect(form).to have_field('_method', with: 'delete', type: :hidden)
      expect(form).to have_button('Discard draft', type: 'submit', class: %w[btn btn-outline-primary ms-2 text-nowrap])
      expect(form).to have_css('button i.bi-trash')
    end
  end

  context 'when not discardable' do
    let(:discardable) { false }

    it 'does not render' do
      render_inline(described_class.new(presenter:))

      expect(page).to have_no_button('Discard draft')
    end
  end
end
