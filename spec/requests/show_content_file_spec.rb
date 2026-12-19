# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Show content file' do
  context 'when the user is not authorized' do
    let(:content_file) { create(:content_file) }

    before do
      sign_in(create(:user))
    end

    it 'redirects to root' do
      get "/content_files/#{content_file.id}"

      expect(response).to redirect_to(root_path)
    end
  end

  context 'when the user is authorized' do
    let(:user) { create(:user) }
    let(:content_file) { create(:content_file, content: create(:content, user:)) }

    before do
      sign_in(user)
    end

    it 'renders the content file row' do
      get "/content_files/#{content_file.id}"

      expect(response).to have_http_status(:ok)
      row = Capybara.string(response.body).find('tr[style="vertical-align: middle;"]')
      expect(row).to have_css('td', count: 4)
      expect(row).to have_css('td:first-child', exact_text: content_file.filename)
      expect(row).to have_css("td:nth-child(2) turbo-frame#description_content_file_#{content_file.id}")
    end
  end
end
