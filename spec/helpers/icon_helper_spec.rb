# frozen_string_literal: true

require 'rails_helper'

RSpec.describe IconHelper do
  describe '#orcid_icon' do
    it 'renders the classes as a class attribute' do
      icon = Capybara.string(helper.orcid_icon(classes: 'me-2'))
      expect(icon).to have_css('img.me-2[alt="ORCiD icon"]')
      expect(icon).to have_no_css('img[classes]')
    end
  end
end
