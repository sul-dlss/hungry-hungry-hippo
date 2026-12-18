# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Show home' do
  include ActionView::Helpers::SanitizeHelper

  before do
    sign_in(create(:user))
  end

  it 'shows the home page' do
    visit root_path

    expect(page).to have_text('Create or manage your deposits')
    expect(page).to have_link('Enter here', href: dashboard_path)
    # the gsub is a hack to allow matching, since strip_tags converts single-quote to its
    # escape sequence, which will prevent the have_text matcher from working
    expect(page).to have_text(strip_tags(I18n.t('banner.home_html')).gsub('&#39;', "'"))
    expect(page).to have_text('Sign up for our newsletter')
    expect(page).to have_button('Subscribe', type: 'submit', name: 'subscribe', id: 'mc-embedded-subscribe')
    expect(page).to have_css('.quote-card', text: 'I am definitely hearing more')
    expect(page).to have_css('.quote-card', count: 7)
    credit = page.find('.hero .position-absolute.bottom-0.start-0').text
    expect(HeroImagePresenter::IMAGES.map(&:last)).to include(credit)

    # SearchWorks search submit; a name attribute would add a param to the SearchWorks query
    expect(page).to have_css('.search-bar button[type="submit"].btn-primary:not([name])', text: 'Search')

    # Dropdown menu
    expect(page).to have_link('Dashboard', href: dashboard_path, visible: :hidden)
    expect(page).to have_link('Logout', href: logout_path, visible: :hidden)

    # Click link to test ahoy events
    click_link_or_button 'Help'
    expect(Ahoy::Event.where_event('$click', href: 'https://sdr.library.stanford.edu/documentation').count).to eq(1)
  end
end
