# frozen_string_literal: true

require 'rails_helper'

RSpec.describe IconHelper do
  describe '#magic_icon' do
    it 'renders using the icon helper from sdr_view_components' do
      expect(helper.magic_icon(classes: 'me-1')).to eq('<i class="bi bi-stars magic-blue me-1"></i>')
    end
  end

  describe '#github_icon' do
    it 'renders the GitHub icon' do
      expect(helper.github_icon).to eq('<i class="bi bi-github"></i>')
    end
  end

  describe 'shared icons' do
    it 'are provided by sdr_view_components' do
      expect(helper.edit_icon).to eq('<i class="bi bi-pencil"></i>')
      expect(helper.method(:edit_icon).owner).to eq(SdrViewComponents::Helpers::IconHelper)
    end
  end

  describe '#orcid_icon' do
    it 'renders the classes as a class attribute' do
      icon = Capybara.string(helper.orcid_icon(classes: 'me-2'))
      expect(icon).to have_css('img.me-2[alt="ORCiD icon"]')
      expect(icon).to have_no_css('img[classes]')
    end
  end
end
