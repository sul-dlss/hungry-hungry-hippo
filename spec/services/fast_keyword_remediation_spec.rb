# frozen_string_literal: true

require 'rails_helper'

RSpec.describe FastKeywordRemediation do
  include WorkMappingFixtures

  subject(:results) do
    described_class.call(csv_path:, report_path:, write:, user_name: 'jdoe', offset:, output:)
  end

  let(:dir) { Dir.mktmpdir }
  let(:csv_path) { File.join(dir, 'mismatches.csv') }
  let(:report_path) { File.join(dir, 'report.csv') }
  let(:output) { StringIO.new }
  let(:write) { false }
  let(:match) { 'No match' }
  let(:value) { 'Biology' }
  let(:extra_headers) { [] }
  let(:extra_values) { [] }
  let(:row_count) { 1 }
  let(:bom) { '' }
  let(:offset) { 0 }

  let(:cocina_object) { dro_with_metadata_fixture }
  let(:version_status) { build(:openable_version_status) }
  let!(:work) { create(:work, druid: druid_fixture) }
  let(:version_client) { instance_double(Dor::Services::Client::ObjectVersion, close: true) }
  let(:object_client) { instance_double(Dor::Services::Client::Object, version: version_client) }

  let(:biology) { ->(cocina) { cocina.description.subject.find { |subject| subject.value.start_with?('Bio') } } }

  before do
    File.write(csv_path, bom)
    CSV.open(csv_path, 'a') do |csv|
      csv << ['Druid', 'Subject term in value field', 'Cocina subject type', 'FAST URI',
              'Term at FAST link (preferred label)', 'FAST facet', 'Match?', 'Cocina JSON', *extra_headers]
      row_count.times do
        csv << [druid_fixture.delete_prefix('druid:'), value, 'topic', 'http://id.worldcat.org/fast/832383/',
                'Biology (Science)', 'Topical', match, 'http://purl.stanford.edu/bc123df4567.json', *extra_values]
      end
    end

    allow(Sdr::Repository).to receive_messages(find: cocina_object, status: version_status)
    allow(Sdr::Repository).to receive(:open_if_needed) { |args| args[:cocina_object] }
    allow(Sdr::Repository).to receive(:update)
    allow(Dor::Services::Client).to receive(:object).and_return(object_client)
  end

  after { FileUtils.remove_entry(dir) }

  context 'when a dry run' do
    it 'reports the fix and shows the diff without saving' do
      expect(results.map(&:status)).to eq(['fixed'])
      expect(output.string).to include('DRY RUN', '"uri":"http://id.worldcat.org/fast/832383/"')
      expect(Sdr::Repository).not_to have_received(:open_if_needed)
      expect(Sdr::Repository).not_to have_received(:update)
      expect(version_client).not_to have_received(:close)
    end

    it 'writes a report' do
      results
      report = CSV.read(report_path, headers: true)
      expect(report.first.to_h).to include('druid' => 'bc123df4567', 'action' => 'strip', 'h3_work' => 'yes',
                                           'status' => 'fixed')
    end
  end

  context 'when writing' do
    let(:write) { true }

    it 'removes the FAST link, saves and accessions in the low lane without a new user version' do
      expect(results.map(&:status)).to eq(['fixed'])

      expect(Sdr::Repository).to have_received(:update) do |args|
        subject = biology.call(args[:cocina_object])
        expect(subject.value).to eq('Biology')
        expect(subject.uri).to be_nil
        expect(subject.source).to be_nil
        expect(subject.type).to be_nil
        expect(args[:cocina_object].description.subject.map(&:value)).to include('MyBespokeKeyword')
      end
      expect(version_client).to have_received(:close)
        .with(user_versions: 'update_if_existing', user_name: 'jdoe',
              description: described_class::VERSION_DESCRIPTION, lane_id: 'low')
    end

    context 'when saving fails after the version was opened' do
      before { allow(Sdr::Repository).to receive(:update).and_raise(Sdr::Repository::Error, 'Updating failed') }

      it 'reports that a version was left open' do
        expect(results.map(&:status)).to eq(['error_version_left_open'])
        expect(results.first.message).to include('Updating failed', 'close or discard it in Argo')
      end
    end
  end

  context 'when the same keyword is listed twice for a work' do
    let(:row_count) { 2 }

    it 'reports both rows as fixed' do
      expect(results.map(&:status)).to eq(%w[fixed fixed])
    end
  end

  context 'when the CSV was exported with a byte order mark' do
    let(:bom) { [0xFEFF].pack('U') }

    it 'reads the headers' do
      expect(results.map(&:status)).to eq(['fixed'])
    end
  end

  context 'when a close match' do
    let(:match) { 'Close match' }

    it 'strips it too' do
      expect(results.map(&:action)).to eq(['strip'])
      expect(results.map(&:status)).to eq(['fixed'])
    end
  end

  context 'when the Action column says relabel' do
    let(:extra_headers) { ['Action'] }
    let(:extra_values) { ['relabel'] }
    let(:write) { true }

    it 'keeps the FAST link and uses the preferred label' do
      expect(results.map(&:new_value)).to eq(['Biology (Science)'])

      expect(Sdr::Repository).to have_received(:update) do |args|
        subject = biology.call(args[:cocina_object])
        expect(subject.value).to eq('Biology (Science)')
        expect(subject.uri).to eq('http://id.worldcat.org/fast/832383/')
      end
    end
  end

  context 'when the Action column overrides the default' do
    let(:extra_headers) { ['Action'] }
    let(:extra_values) { ['skip'] }

    it 'uses it' do
      expect(results.map(&:status)).to eq(['skipped_by_action'])
    end
  end

  context 'when the subject has changed since the report' do
    let(:value) { 'Biology and things' }
    let(:write) { true }

    it 'leaves the work alone' do
      expect(results.map(&:status)).to eq(['not_found_in_cocina'])
      expect(Sdr::Repository).not_to have_received(:update)
    end
  end

  context 'when the work has an open version' do
    let(:version_status) { build(:draft_version_status) }

    it 'skips it' do
      expect(results.map(&:status)).to eq(['skipped_open_version'])
      expect(Sdr::Repository).not_to have_received(:find)
    end
  end

  context 'when the work is being deposited' do
    let!(:work) { create(:work, :registering_or_updating, druid: druid_fixture) }

    it 'skips it' do
      expect(results.map(&:status)).to eq(['skipped_deposit_in_progress'])
    end
  end

  context 'when the druid is not an H3 work' do
    let(:write) { true }

    before { work.destroy! }

    it 'removes the FAST link and type, and reports that it is not an H3 work' do
      expect(results.map(&:status)).to eq(['fixed'])
      expect(results.map(&:h3_work)).to eq(['no'])

      expect(Sdr::Repository).to have_received(:update) do |args|
        subject = biology.call(args[:cocina_object])
        expect(subject.uri).to be_nil
        expect(subject.source).to be_nil
        expect(subject.type).to be_nil
      end
    end
  end

  context 'when the offset is past the druid' do
    let(:offset) { 1 }

    it 'does not process it' do
      expect(results.map(&:status)).to eq(['not_selected'])
      expect(Sdr::Repository).not_to have_received(:find)
    end
  end

  context 'when writing without a sunetid' do
    it 'raises' do
      expect do
        described_class.call(csv_path:, report_path:, write: true, user_name: nil)
      end.to raise_error(ArgumentError, /user_name/)
    end
  end
end
