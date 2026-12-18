# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Elements::MoveDownButtonComponent, type: :component do
  it 'renders the button' do
    render_inline(described_class.new(classes: %w[class1], data: { action: 'test' }))

    expect(page).to have_css('button.icon-button.btn.btn-outline-primary.move-down.class1[data-action="test"]')
    expect(page).to have_css('span.visually-hidden', text: 'Move down')
    expect(page).to have_css('button i[aria-hidden="true"]')
  end
end
