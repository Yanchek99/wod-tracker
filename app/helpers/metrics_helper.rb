module MetricsHelper
  HEIGHT_MEASUREMENTS = %w[foot inch].freeze
  QUARTER_FRACTIONS = { 0 => '', 25 => '¼', 50 => '½', 75 => '¾' }.freeze

  # A load prescribed relative to the athlete: `1½× BW` for quarter multiples of body weight, else
  # `60% BW`; `80% 1RM` for a percent of their 1-rep max.
  def relative_load_msg(exercise)
    return unless exercise.respond_to?(:relative_load?) && exercise.relative_load?

    percent = exercise.load_percent
    return "#{percent}% 1RM" if exercise.load_percent_of_one_rep_max?

    whole, remainder = percent.divmod(100)
    fraction = QUARTER_FRACTIONS[remainder]
    return "#{percent}% BW" unless fraction

    "#{whole if whole.positive?}#{fraction}× BW"
  end

  # The unit an athlete sees loads in, from their display preference. Loads are stored canonically in
  # pounds; metric athletes see kilograms.
  def load_display_unit
    (Current.user&.load_display_unit || :lb).to_s
  end

  # A canonical pounds load rendered in the viewer's display unit, for pre-filling form inputs.
  def load_input_value(pounds)
    return if pounds.nil?

    Current.user&.unit_system_metric? ? LoadEquivalence.lb_to_kg(pounds) : pounds
  end

  # A log's score for pre-filling the form input. Time scores are stored as seconds but typed as
  # m:ss (see Log#score_value=), so redisplaying after a validation error or on edit must round-trip
  # that format instead of showing e.g. 899 for 14:59.
  def score_input_value(log)
    return log.score_value unless log.score_time? && log.score_value.present?

    minutes, seconds = log.score_value.divmod(60)
    format('%<minutes>d:%<seconds>02d', minutes:, seconds:)
  end

  def metric_unit_msg(metric)
    "#{implement_count_prefix(metric)}#{metric_value_msg(metric)}"
  end

  # `2×` qualifier for load held in multiple implements (e.g. double-dumbbell). Renders before the
  # load so `♀35lb / ♂50lb` dumbbells become `2×♀35lb / ♂50lb`.
  def implement_count_prefix(metric)
    return '' unless metric.respond_to?(:multiple_implements?) && metric.multiple_implements?

    "#{metric.implement_count}×"
  end

  def metric_value_msg(metric)
    return sex_specific_metric_unit_msg(metric) if metric.sex_specific?
    return load_value_msg(metric) if load_metric?(metric)

    unitless_metric_value_msg(metric)
  end

  def unitless_metric_value_msg(metric)
    return "#{metric.value.to_i} ft" if metric.foot? # Rails has no foot -> feet inflection
    return pluralize(1, metric.measurement) if metric.value.nil?
    return rep_count_msg(metric) if metric.rep?
    return seconds_to_duration_string(metric.value) if metric.seconds? || metric.time?

    pluralize(metric.value.to_i, metric.measurement)
  end

  # Loads are stored canonically in pounds; render them in the viewer's display unit (lb or kg).
  def load_metric?(metric) = Metric::LOAD_MEASUREMENTS.include?(metric.measurement)

  def load_value_msg(metric)
    return pluralize(1, load_display_unit) if metric.value.nil?

    pluralize(load_input_value(metric.value).to_i, load_display_unit)
  end

  def rep_count_msg(metric) = metric.value == 1 ? '' : metric.value

  def log_score_msg(log)
    return unless log.score_measurement

    score_metric = Metric.new(measurement: log.score_measurement, value: log.score_value)
    amrap_score_msg(log) || rep_score_msg(score_metric) || metric_unit_msg(score_metric)
  end

  def amrap_score_msg(log)
    parts = log.amrap_score_parts
    return unless parts

    if parts[:reps].zero?
      "#{pluralize(parts[:rounds], 'round')} (#{pluralize(parts[:total], 'rep')})"
    else
      "#{parts[:rounds]} + #{parts[:reps]} (#{pluralize(parts[:total], 'rep')})"
    end
  end

  def rep_score_msg(metric)
    return unless metric.rep? && metric.value.present?

    pluralize(metric.value, 'rep')
  end

  def seconds_to_duration_string(seconds)
    duration = ActiveSupport::Duration.build(seconds).parts
    format '%<hours>02d:%<minutes>02d:%<seconds>02d',
           hours: duration.fetch(:hours, 0),
           minutes: duration.fetch(:minutes, 0),
           seconds: duration.fetch(:seconds, 0)
  end

  def sex_specific_metric_unit_msg(metric)
    if load_metric?(metric)
      return "♀︎#{load_input_value(metric.female_value)}#{load_display_unit} / " \
             "♂︎#{load_input_value(metric.male_value)}#{load_display_unit}"
    end

    unit = metric.measurement.singularize
    separator = Metric::LOAD_MEASUREMENTS.include?(unit) ? '' : '-'

    "♀︎#{metric.female_value}#{separator}#{unit} / ♂︎#{metric.male_value}#{separator}#{unit}"
  end

  def sex_specific_metrics_msg(metrics)
    ordered_metrics = metrics.sort_by { |metric| sex_specific_metric_display_order(metric) }
    female_values = ordered_metrics.map { |metric| sex_specific_metric_value_msg(metric, metric.female_value) }
    male_values = ordered_metrics.map { |metric| sex_specific_metric_value_msg(metric, metric.male_value) }

    "♀︎#{female_values.join(' + ')} / ♂︎#{male_values.join(' + ')}"
  end

  def sex_specific_metric_value_msg(metric, value)
    return "#{load_input_value(value)}#{load_display_unit}" if load_metric?(metric)
    return "#{value}ft" if metric.foot? # Rails has no foot -> feet inflection

    "#{value}-#{metric.measurement.singularize}"
  end

  def additional_metric_display_order(metric)
    return [2, 0] if HEIGHT_MEASUREMENTS.include?(metric.measurement) # target height is a qualifier
    return [0, 1] if metric.calorie? || Metric::DISTANCE_MEASUREMENTS.include?(metric.measurement)
    return [1, 0] if Metric::LOAD_MEASUREMENTS.include?(metric.measurement)

    [1, 1]
  end

  def sex_specific_metric_display_order(metric)
    return [0, 1] if Metric::LOAD_MEASUREMENTS.include?(metric.measurement)
    return [1, 0] if Metric::DISTANCE_MEASUREMENTS.include?(metric.measurement)

    [1, 1]
  end
end
