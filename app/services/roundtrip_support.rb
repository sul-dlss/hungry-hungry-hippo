# frozen_string_literal: true

require 'hashdiff'

# Support methods for roundtrip validation.
class RoundtripSupport
  def self.normalize_cocina_object(cocina_object:)
    # Remove created_at and updated_at from the original cocina object
    lock = cocina_object&.lock
    norm_cocina_object = Cocina::Models.without_metadata(cocina_object)
    other_attrs = if cocina_object.dro?
                    {
                      structural: normalize_structural_attrs(structural_attrs: cocina_object.structural.to_h,
                                                             version: cocina_object.version),
                      description: normalize_description_attrs(description_attrs: cocina_object.description.to_h),
                      access: normalize_access_attrs(access_attrs: cocina_object.access.to_h)
                    }
                  else
                    {}
                  end
    norm_cocina_object = norm_cocina_object.new(cocinaVersion: Cocina::Models::VERSION, **other_attrs)
    Cocina::Models.with_metadata(norm_cocina_object, lock)
  end

  def self.normalize_structural_attrs(structural_attrs:, version:)
    Array(structural_attrs[:contains]).each do |fileset_attrs|
      fileset_attrs[:version] = version
      Array(fileset_attrs.dig(:structural, :contains)).each do |file_atts|
        file_atts[:version] = version
      end
    end
    structural_attrs
  end
  private_class_method :normalize_structural_attrs

  def self.normalize_access_attrs(access_attrs:)
    # Only the release date matters: older release dates are midnight UTC, rather than midnight Pacific.
    release_date = access_attrs.dig(:embargo, :releaseDate)
    access_attrs[:embargo][:releaseDate] = release_date.to_date.to_datetime if release_date
    access_attrs
  end
  private_class_method :normalize_access_attrs

  def self.normalize_description_attrs(description_attrs:)
    # Form and event ordering doesn't matter and may be re-ordered by Argo description updates
    # or by the order in which H3 maps them. This provides deterministic ordering.
    description_attrs[:form] = deterministic_sort(description_attrs[:form])
    description_attrs[:event] = deterministic_sort(description_attrs[:event])
    description_attrs
  end
  private_class_method :normalize_description_attrs

  def self.deterministic_sort(hashes)
    Array(hashes).sort_by do |h|
      h.to_a.sort_by do |k, v|
        [k.to_s, v.to_s]
      end.inspect
    end
  end
  private_class_method :deterministic_sort

  # @param [Cocina::Models::DRO,Cocina::Models::Collection] cocina_object
  # @return [Boolean] true if the provided cocina object is the same as a cocina object retrieved from SDR.
  def self.changed?(cocina_object:, original_cocina_object: nil)
    original_cocina_object ||= Sdr::Repository.find(druid: cocina_object.externalIdentifier)
    normalize_cocina_object(cocina_object:) != normalize_cocina_object(cocina_object: original_cocina_object)
  end

  def self.notify_error(original_cocina_object:, roundtripped_cocina_object:) # rubocop:disable Metrics/AbcSize
    original_prettier ||= Cocina::Prettier.new(cocina_object: original_cocina_object)
    roundtripped_prettier ||= Cocina::Prettier.new(cocina_object: roundtripped_cocina_object)
    # use_lcs is false because we have encountered HashDiff never finishing. See https://github.com/liufengyun/hashdiff/issues/49
    hash_diff = Hashdiff.diff(original_prettier.clean, roundtripped_prettier.clean, use_lcs: false)
    Honeybadger.notify('Roundtrip failed',
                       context: {
                         original: original_prettier.json,
                         roundtripped: roundtripped_prettier.json,
                         hash_diff:
                       })
    # Pretty for dev and test makes reading the logs easier.
    if Rails.env.local?
      Rails.logger.info("Roundtrip failed. Pretty original: #{original_prettier.pretty}")
      Rails.logger.info("Pretty roundtripped: #{roundtripped_prettier.pretty}")
    end
    Rails.logger.info("Roundtrip failed. Original: #{original_prettier.json}")
    Rails.logger.info("Roundtripped: #{roundtripped_prettier.json}")
    Rails.logger.info("Hashdiff between original and roundtripped: #{hash_diff}")
  end

  def self.notify_validation_error(error:)
    Rails.logger.error("Roundtripping validation error: #{error.message}")
  end
end
