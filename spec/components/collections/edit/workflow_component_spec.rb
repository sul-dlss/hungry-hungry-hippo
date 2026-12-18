# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Collections::Edit::WorkflowComponent, type: :component do
  subject(:component) { described_class.new(form:) }

  let(:form) { ActionView::Helpers::FormBuilder.new(nil, collection_form, vc_test_view_context, {}) }
  let(:collection_form) { CollectionForm.new }
  let(:informational_text) do
    'Once a Github repository is set up for automatic depositing, new releases will continue to be deposited ' \
      'unless turned off in the edit form for the individual item even if this workflow is set to "No".'
  end

  it 'displays the informational text about new releases' do
    render_inline(component)
    expect(page).to have_text(informational_text)
  end

  context 'when article and GitHub deposit are enabled' do
    before do
      allow(Settings.article_deposit).to receive(:enabled).and_return(true)
      allow(Settings.github).to receive(:enabled).and_return(true)
    end

    it 'renders each Yes/No radio before its label, with the workflow targets' do
      render_inline(component)

      %w[article github].each do |field|
        expect(page).to have_css(
          "input[type=radio][id=#{field}_deposit_enabled_true][data-workflow-target=#{field}EnabledOption]" \
          "[data-action='change->workflow#toggleWorkflows'] + label[for=#{field}_deposit_enabled_true]", text: 'Yes'
        )
        expect(page).to have_css(
          "input[type=radio][id=#{field}_deposit_enabled_false][data-workflow-target=#{field}DisabledOption] " \
          "+ label[for=#{field}_deposit_enabled_false]", text: 'No'
        )
      end
    end
  end
end
