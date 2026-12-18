# frozen_string_literal: true

require 'rails_helper'

RSpec.describe SeleniumTeardownResilience do
  describe '.transient_error?' do
    it 'returns true when the message contains a transient snippet' do
      error = Selenium::WebDriver::Error::NoSuchAlertError.new('no such alert (Session info: chrome=131)')

      expect(described_class.transient_error?(error)).to be true
    end

    it 'returns false for other errors' do
      error = Selenium::WebDriver::Error::UnexpectedAlertOpenError.new('unexpected alert open')

      expect(described_class.transient_error?(error)).to be false
    end
  end
end
