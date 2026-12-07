# frozen_string_literal: true

# Temporary: see FastKeywordRemediation. Dry run unless WRITE=true.
#
#   bin/rake "remediate:fast_keywords[tmp/Mismatches.csv]"
#   WRITE=true SUNETID=jdoe LIMIT=50 OFFSET=0 bin/rake "remediate:fast_keywords[tmp/Mismatches.csv]"
#   WRITE=true SUNETID=jdoe LIMIT=50 OFFSET=50 bin/rake "remediate:fast_keywords[tmp/Mismatches.csv]"
#
# Options (environment variables):
#   WRITE=true          save and accession (default: dry run)
#   SUNETID=jdoe        recorded on the SDR version and events; required with WRITE=true
#   CLOSE_MATCH=skip    action for "Close match" rows: skip (default), strip or relabel
#   DRUIDS=ab123cd4567,ef890gh1234  only these druids
#   LIMIT=50            at most this many druids
#   OFFSET=50           pass over this many druids first (CSV order), for the next batch
#   LANE=low            accessioning lane (default: low)
#   REPORT=path.csv     per-row report (default: tmp/fast_keyword_remediation_<timestamp>.csv)
namespace :remediate do
  desc 'Remove FAST links wrongly kept on free-text keywords (issue #2456)'
  task :fast_keywords, [:csv_path] => :environment do |_t, args|
    raise 'Usage: bin/rake "remediate:fast_keywords[path/to/Mismatches.csv]"' if args[:csv_path].blank?

    default_report = Rails.root.join("tmp/fast_keyword_remediation_#{Time.zone.now.strftime('%Y%m%d%H%M%S')}.csv")

    FastKeywordRemediation.call(
      csv_path: args[:csv_path],
      report_path: ENV.fetch('REPORT', default_report.to_s),
      write: ENV['WRITE'] == 'true',
      user_name: ENV.fetch('SUNETID', nil),
      close_match: ENV.fetch('CLOSE_MATCH', 'skip'),
      lane_id: ENV.fetch('LANE', 'low'),
      druids: ENV.fetch('DRUIDS', '').split(',').map { |druid| druid.strip.delete_prefix('druid:') }.compact_blank,
      limit: ENV['LIMIT'].presence&.to_i,
      offset: ENV.fetch('OFFSET', '0').to_i
    )
  end
end
