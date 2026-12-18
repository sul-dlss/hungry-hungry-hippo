# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Track tooltip clicks' do
  let(:user) { create(:user) }

  before do
    create(:collection, user:, druid: collection_druid_fixture, managers: [user])

    sign_in(user)
  end

  it 'tracks a click on a tooltip with ahoy' do
    visit new_work_path(collection_druid: collection_druid_fixture)

    find('.nav-link', text: 'Title and contact').click
    find('a[aria-label^="More information for Title of deposit"]').click

    expect(page).to have_css('.tooltip', text: 'Serves as the title of the public webpage')
    # ahoy.js posts the event asynchronously.
    page.document.synchronize do
      raise Capybara::ExpectationNotMet unless tooltip_labels.one?
    end
    expect(tooltip_labels.first).to start_with('Title of deposit')
  end

  def tooltip_labels
    Ahoy::Event.where(name: Ahoy::Event::TOOLTIP_CLICKED).map { |event| event.properties['tooltip'] }
  end
end
