# frozen_string_literal: true

require 'rails_helper'

RSpec.describe RoundtripSupport do
  include WorkMappingFixtures
  include CollectionMappingFixtures

  describe '#changed?' do
    let(:cocina_object) { dro_with_metadata_fixture }

    before do
      allow(Sdr::Repository).to receive(:find).with(druid: cocina_object.externalIdentifier).and_return(cocina_object)
    end

    context 'when the cocina object has changed' do
      let(:original_cocina_object) { cocina_object.new(version: 3) }

      it 'returns true' do
        expect(described_class.changed?(cocina_object: original_cocina_object)).to be true
      end
    end

    context 'when the cocina object has not changed' do
      it 'returns false' do
        expect(described_class.changed?(cocina_object:)).to be false
      end
    end

    context 'when the release date is the same date at a different time' do
      let(:original_cocina_object) { with_release_date(cocina_object, DateTime.parse('2027-06-10T00:00:00Z')) }

      it 'returns false' do
        expect(described_class.changed?(cocina_object:, original_cocina_object:)).to be false
      end
    end

    context 'when only the order of events is different' do
      let(:original_cocina_object) do
        cocina_object.new(description: cocina_object.description.new(event: cocina_object.description.event.reverse))
      end

      it 'returns false' do
        expect(original_cocina_object.description.event).not_to eq(cocina_object.description.event)
        expect(described_class.changed?(cocina_object:, original_cocina_object:)).to be false
      end
    end

    context 'when an event is different' do
      let(:original_cocina_object) do
        events = cocina_object.description.event.dup
        events[0] = events[0].new(type: 'copyright')
        cocina_object.new(description: cocina_object.description.new(event: events))
      end

      it 'returns true' do
        expect(described_class.changed?(cocina_object:, original_cocina_object:)).to be true
      end
    end

    context 'when the release date is a different date' do
      let(:original_cocina_object) { with_release_date(cocina_object, DateTime.parse('2027-06-11T00:00:00-07:00')) }

      it 'returns true' do
        expect(described_class.changed?(cocina_object:, original_cocina_object:)).to be true
      end
    end
  end

  describe '#normalize_cocina_object' do
    context 'when the cocina object is a DRO' do
      let(:cocina_object) { dro_with_structural_and_metadata_fixture(version: 1).new(cocinaVersion: '0.0.0') }
      let(:expected_cocina_object) do
        dro_with_structural_and_metadata_fixture.new(
          # This is the deterministic form and event ordering (deposit, publication, creation).
          description: dro_fixture.description.new(form: expected_form,
                                                   event: dro_fixture.description.event.values_at(0, 2, 1)),
          access: dro_fixture.access.new(
            embargo: dro_fixture.access.embargo.new(releaseDate: DateTime.new(2027, 6, 10))
          )
        )
      end
      let(:expected_form) do
        [{ value: 'Photographs',
           type: 'genre',
           uri: 'http://id.loc.gov/authorities/genreForms/gf2017027249',
           source: { code: 'lcgft' } },
         { value: 'Data sets',
           type: 'genre',
           uri: 'http://id.loc.gov/authorities/genreForms/gf2018026119',
           source: { code: 'lcgft' } },
         { value: 'dataset',
           type: 'genre',
           source: { code: 'local' } },
         { value: 'Dataset',
           type: 'resource type',
           uri: 'http://id.loc.gov/vocabulary/resourceTypes/dat',
           source: { uri: 'http://id.loc.gov/vocabulary/resourceTypes/' } },
         { value: 'Image',
           type: 'resource type',
           source: { value: 'DataCite resource types' } },
         { value: 'still image',
           type: 'resource type',
           source: { value: 'MODS resource types' } },
         { structuredValue:
           [{ value: 'Image',
              type: 'type' },
            { value: 'Data',
              type: 'subtype' },
            { value: 'Photograph',
              type: 'subtype' }],
           type: 'resource type',
           source: { value: 'Stanford self-deposit resource types' } }]
      end

      it 'returns a normalized cocina object' do
        expect(described_class.normalize_cocina_object(cocina_object:))
          .to equal_cocina expected_cocina_object
      end
    end

    context 'when the cocina object is a Collection' do
      let(:cocina_object) { collection_with_metadata_fixture.new(cocinaVersion: '0.0.0') }

      it 'returns a normalized cocina object' do
        expect(described_class.normalize_cocina_object(cocina_object:)).to equal_cocina collection_with_metadata_fixture
      end
    end
  end

  def with_release_date(cocina_object, release_date)
    embargo = cocina_object.access.embargo.new(releaseDate: release_date)
    cocina_object.new(access: cocina_object.access.new(embargo:))
  end
end
