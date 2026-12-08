# frozen_string_literal: true

require 'csv'

# Temporary remediation for https://github.com/sul-dlss/hungry-hungry-hippo/issues/2456:
# removes FAST links from subjects whose value doesn't match the linked FAST term.
# Assumes every object is a self-deposit (Hydrus, H2 or H3), so every FAST subject came from a
# depositor's autocomplete pick. Objects not in this app's database are still fixed in SDR.
#
# Reads the "Mismatches" sheet of FAST_subject_mismatches.xlsx exported as CSV.
class FastKeywordRemediation # rubocop:disable Metrics/ClassLength
  VERSION_DESCRIPTION = 'Removed incorrect FAST subject links'
  ACTIONS = %w[strip relabel skip].freeze
  DEFAULT_ACTIONS = { 'No match' => 'strip', 'Partial match' => 'strip', 'Close match' => 'strip' }.freeze
  # Self-deposit sets type only from the FAST term picked, so it's as wrong as the link.
  STRIP_KEYS = %i[uri source type].freeze
  REPORT_HEADERS = %w[druid value uri match action h3_work status new_value message].freeze

  class VersionLeftOpenError < StandardError; end

  Row = Struct.new(:druid, :value, :uri, :label, :match, :action, :h3_work, :status, :new_value, :message)

  def self.call(...)
    new(...).call
  end

  # @param csv_path [String] Mismatches sheet exported as CSV
  # @param report_path [String] where to write the per-row report CSV
  # @param write [Boolean] false for a dry run that changes nothing
  # @param user_name [String] sunetid recorded on the SDR version and events
  # @param lane_id [String] accessioning lane
  # @param druids [Array<String>] limit to these druids (empty for all)
  # @param limit [Integer, nil] maximum number of druids to process
  # @param offset [Integer] number of druids (in CSV order) to pass over before processing
  # @param output [IO] where progress is printed
  def initialize(csv_path:, report_path:, write: false, user_name: nil, # rubocop:disable Metrics/ParameterLists
                 lane_id: 'low', druids: [], limit: nil, offset: 0, output: $stdout)
    raise ArgumentError, 'user_name is required when writing' if write && user_name.blank?

    @csv_path = csv_path
    @report_path = report_path
    @write = write
    @user_name = user_name
    @lane_id = lane_id
    @druids = druids
    @limit = limit
    @offset = offset
    @output = output
  end

  # @return [Array<Row>] every input row with its outcome
  def call
    output.puts(write ? 'WRITE MODE: changes will be saved and accessioned' : 'DRY RUN: nothing will be changed')
    rows_by_druid.each { |druid, druid_rows| remediate(druid:, rows: druid_rows) }
    write_report
    print_summary
    rows
  end

  private

  attr_reader :csv_path, :report_path, :write, :user_name, :lane_id, :druids, :limit, :offset, :output

  def rows
    @rows ||= CSV.read(csv_path, headers: true, encoding: 'bom|utf-8').map do |csv_row|
      Row.new(druid: csv_row.fetch('Druid').to_s.strip.delete_prefix('druid:'),
              value: csv_row.fetch('Subject term in value field'),
              uri: csv_row.fetch('FAST URI'),
              label: csv_row.fetch('Term at FAST link (preferred label)'),
              match: csv_row.fetch('Match?'),
              action: action_for(csv_row))
    end
  end

  def action_for(csv_row)
    action = csv_row['Action'].to_s.strip.downcase.presence
    action ||= DEFAULT_ACTIONS[csv_row.fetch('Match?')]
    return action if ACTIONS.include?(action)

    raise ArgumentError, "Unknown action #{action.inspect} for #{csv_row.fetch('Druid')}"
  end

  def rows_by_druid
    grouped = select_druids(rows.group_by(&:druid))
    mark(rows - grouped.values.flatten, 'not_selected')
    grouped
  end

  def select_druids(grouped)
    grouped = grouped.slice(*druids) if druids.present?
    selected = grouped.drop(offset)
    (limit ? selected.first(limit) : selected).to_h
  end

  def remediate(druid:, rows:)
    work = find_work(druid:, rows:)
    skipped, actionable = rows.partition { |row| row.action == 'skip' }
    mark(skipped, 'skipped_by_action')
    return if actionable.empty?

    skip_reason = skip_reason_for(druid:, work:)
    return mark(actionable, skip_reason) if skip_reason

    fix(druid:, rows: actionable)
  rescue VersionLeftOpenError => e
    mark(attempted(actionable), 'error_version_left_open', e.message)
  rescue StandardError => e
    mark(attempted(actionable), 'error', e.message)
  end

  # Notes on each row whether the object is in this app's database, which the report shows.
  def find_work(druid:, rows:)
    Work.find_by(druid: "druid:#{druid}").tap do |work|
      rows.each { |row| row.h3_work = work ? 'yes' : 'no' }
    end
  end

  def fix(druid:, rows:)
    cocina_object = Sdr::Repository.find(druid: "druid:#{druid}")
    updated_cocina_object = apply(cocina_object:, rows:)
    return if rows.none? { |row| row.status == 'fixed' }

    print_diff(druid:, before: cocina_object, after: updated_cocina_object)
    save(cocina_object: updated_cocina_object) if write
  end

  def attempted(rows)
    rows.reject { |row| row.status == 'not_found_in_cocina' }
  end

  def skip_reason_for(druid:, work:)
    return 'skipped_deposit_in_progress' if work && !work.deposit_not_in_progress?

    status = Sdr::Repository.status(druid: "druid:#{druid}")
    return 'skipped_open_version' if status.open?

    'skipped_not_openable' unless status.openable?
  end

  # Matches subjects on exact value and FAST URI (ignoring a trailing slash) so a subject
  # the depositor has changed since the report was made is left alone.
  def apply(cocina_object:, rows:)
    params = Cocina::Models.without_metadata(cocina_object).to_h
    subjects = params.dig(:description, :subject) || []
    # Match against the subjects as they were, so an earlier row's edit can't hide a later row's match.
    originals = subjects.map(&:dup)

    rows.each { |row| apply_row(subjects:, originals:, row:) }
    Cocina::Models.with_metadata(Cocina::Models.build(params), cocina_object.lock)
  end

  def apply_row(subjects:, originals:, row:)
    matches = subjects.select.with_index { |_subject, index| matches?(subject: originals[index], row:) }
    return mark([row], 'not_found_in_cocina') if matches.empty?

    matches.each { |subject| edit(subject:, row:) }
    row.status = 'fixed'
    row.new_value = matches.first[:value]
  end

  def matches?(subject:, row:)
    subject[:value] == row.value && normalize_uri(subject[:uri]) == normalize_uri(row.uri)
  end

  def normalize_uri(uri)
    uri.to_s.strip.delete_suffix('/')
  end

  def edit(subject:, row:)
    case row.action
    when 'strip'
      subject.except!(*STRIP_KEYS)
    when 'relabel'
      subject[:value] = row.label
    end
  end

  def save(cocina_object:)
    open_cocina_object = Sdr::Repository.open_if_needed(cocina_object:, user_name:,
                                                        version_description: VERSION_DESCRIPTION)
    begin
      Sdr::Repository.update(cocina_object: open_cocina_object, user_name:, description: VERSION_DESCRIPTION)
      Dor::Services::Client.object(cocina_object.externalIdentifier)
                           .version.close(user_versions: 'update_if_existing', user_name:,
                                          description: VERSION_DESCRIPTION, lane_id:)
    rescue StandardError => e
      raise VersionLeftOpenError, "#{e.message} (a version was opened; close or discard it in Argo)"
    end
  end

  def mark(rows, status, message = nil)
    rows.each do |row|
      row.status = status
      row.message = message
    end
  end

  def print_diff(druid:, before:, after:)
    before_subjects = subject_hashes(before)
    after_subjects = subject_hashes(after)
    output.puts("== #{druid}")
    (before_subjects - after_subjects).each { |subject| output.puts("  - #{subject.to_json}") }
    (after_subjects - before_subjects).each { |subject| output.puts("  + #{subject.to_json}") }
  end

  def subject_hashes(cocina_object)
    Array(cocina_object.description.subject).map(&:to_h)
  end

  def write_report
    CSV.open(report_path, 'w') do |csv|
      csv << REPORT_HEADERS
      rows.each { |row| csv << REPORT_HEADERS.map { |header| row[header] } }
    end
    output.puts("Report written to #{report_path}")
  end

  def print_summary
    rows.map(&:status).tally.sort.each { |status, count| output.puts("  #{status}: #{count}") }
  end
end
