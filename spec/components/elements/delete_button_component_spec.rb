# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Elements::DeleteButtonComponent, type: :component do
  it 'renders the button label' do
    render_inline(described_class.new)
    expect(page).to have_css('.icon-button.btn.btn-outline-primary.px-0')
    expect(page).to have_css('span.visually-hidden', text: 'Clear')
    expect(page).to have_css('i.bi.bi-trash[aria-hidden="true"]')
  end

  context 'with data' do
    it 'renders the button' do
      render_inline(described_class.new(data: { controller: 'test' }))
      expect(page).to have_css('button[data-controller="test"]')
    end
  end

  context 'with classes' do
    it 'renders the button' do
      render_inline(described_class.new(classes: %w[class1 class2]))
      expect(page).to have_css('.btn.px-0.class1.class2')
    end
  end
end
