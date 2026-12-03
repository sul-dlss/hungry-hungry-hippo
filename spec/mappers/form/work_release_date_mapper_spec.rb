# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Form::WorkReleaseDateMapper do
  subject(:work_form) { WorkForm.new(**described_class.call(cocina_object:)) }

  let(:cocina_object) do
    build(:dro).then do |object|
      object.new(access: { view: 'citation-only', download: 'none',
                           embargo: { view: 'world', download: 'world', releaseDate: release_date } })
    end
  end

  context 'when the release date is midnight Pacific' do
    let(:release_date) { '2027-01-01T00:00:00-08:00' }

    it 'maps to the date' do
      expect(work_form.release_option).to eq('delay')
      expect(work_form.release_date).to eq(Date.new(2027, 1, 1))
    end
  end

  context 'when the release date is midnight Pacific in UTC' do
    let(:release_date) { '2027-01-01T08:00:00Z' }

    it 'maps to the date' do
      expect(work_form.release_date).to eq(Date.new(2027, 1, 1))
    end
  end

  context 'when the release date is midnight UTC' do
    let(:release_date) { '2027-01-01T00:00:00Z' }

    it 'maps to the date' do
      expect(work_form.release_date).to eq(Date.new(2027, 1, 1))
    end
  end

  context 'without an embargo' do
    let(:cocina_object) { build(:dro) }

    it 'maps to immediate release' do
      expect(work_form.release_option).to eq('immediate')
    end
  end
end
