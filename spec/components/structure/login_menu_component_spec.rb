# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Structure::LoginMenuComponent, type: :component do
  let(:groups) { [] }

  before do
    allow(vc_test_controller).to receive(:current_user).and_return(user)
    allow(Current).to receive(:groups).and_return(groups)
  end

  context 'when logged out' do
    let(:user) { nil }

    it 'renders a login link' do
      with_request_url '/works/new' do
        render_inline(described_class.new)
      end

      expect(page).to have_css('li.nav-item:not(.dropdown) > a.nav-link', text: 'Login')
      expect(page).to have_link('Login', href: '/webauth/login?referrer=http%3A%2F%2Ftest.host%2Fworks%2Fnew')
      expect(page).to have_no_css('.dropdown-menu')
    end
  end

  context 'when logged in' do
    let(:user) { build(:user, name: 'Jane Doe') }

    it 'renders the dropdown menu without the admin dashboard' do
      render_inline(described_class.new)

      expect(page).to have_css('li.nav-item.dropdown > button.nav-link.logout-dropdown.dropdown-toggle' \
                               '[data-bs-toggle="dropdown"][aria-expanded="false"]', text: 'Logged in: Jane Doe')
      expect(page).to have_no_text('(Admin)')
      expect(page).to have_css('ul.dropdown-menu > li > a.dropdown-item', count: 2)
      expect(page).to have_link('Dashboard', href: '/dashboard', class: 'dropdown-item')
      expect(page).to have_link('Logout', href: '/webauth/logout', class: 'dropdown-item')
      expect(page).to have_no_link('Admin dashboard')
    end
  end

  context 'when logged in without a name' do
    let(:user) { build(:user, name: nil) }

    it 'shows the sunetid' do
      render_inline(described_class.new)

      expect(page).to have_button("Logged in: #{user.sunetid}")
    end
  end

  context 'when logged in as an admin' do
    let(:user) { build(:user, name: 'Jane Doe') }
    let(:groups) { ['dlss:hydrus-app-administrators'] }

    it 'renders the dropdown menu with the admin dashboard' do
      render_inline(described_class.new)

      expect(page).to have_button('Logged in: Jane Doe (Admin)')
      expect(page).to have_css('ul.dropdown-menu > li > a.dropdown-item', count: 3)
      expect(page).to have_css('ul.dropdown-menu > li:first-child > a', text: 'Admin dashboard')
      expect(page).to have_link('Admin dashboard', href: '/admin/dashboard', class: 'dropdown-item')
    end
  end
end
