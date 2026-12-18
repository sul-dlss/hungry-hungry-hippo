# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Collections::Edit::ParticipantNotificationsComponent, type: :component do
  subject(:component) { described_class.new(form:) }

  let(:form) { ActionView::Helpers::FormBuilder.new(nil, collection_form, vc_test_view_context, {}) }
  let(:collection_form) { CollectionForm.new }

  it 'groups the checkboxes in a fieldset with a legend' do
    render_inline(component)

    fieldset = page.find('fieldset.form-fieldset.mb-5')
    expect(fieldset).to have_css('legend label.form-label.fw-bold',
                                 text: 'Communication preferences for Managers and Depositors')
    expect(fieldset).to have_field('email_when_participants_changed', type: 'checkbox')
    expect(fieldset).to have_field('email_depositors_status_changed', type: 'checkbox')
  end
end
