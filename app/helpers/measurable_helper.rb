module MeasurableHelper
  include RelativeLoadHelper

  def measurable_message(measurable)
    [measurable_movement_msg(measurable), measurable_additional_metrics(measurable), measurable_set_breakdown(measurable),
     measurable_notes(measurable)].compact.join(' ')
  end

  def measurable_movement_msg(measurable)
    rep_metric = measurable.prescription_metrics.find(&:rep?)
    duration_metric = duration_metric(measurable)
    return max_load_test_msg(measurable, rep_metric, duration_metric) if measurable.respond_to?(:max_load_test?) && measurable.max_load_test?
    return duration_movement_msg(measurable, rep_metric, duration_metric) if duration_metric

    leading_movement_msg(measurable, rep_metric) || rep_movement_msg(measurable, rep_metric)
  end

  def rep_movement_msg(measurable, rep_metric)
    return measurable.movement.name unless rep_metric

    movement_name = measurable.movement.name
    return "max reps #{movement_name}" if max_rep_metric?(rep_metric)

    [rep_movement_count_msg(measurable, rep_metric), movement_name_for_rep_metric(movement_name, rep_metric)]
      .compact_blank.join(' ')
  end

  # A bare movement line with no interval-defined rep scheme (e.g. a chipper's standalone "Rope
  # Climb") means the athlete truly does one rep -- show it, unlike a Fran-style ladder movement
  # where reps: 1 is a structural placeholder (see Exercise#reps_defined_by_interval?).
  def rep_movement_count_msg(measurable, rep_metric)
    return rep_metric.value.to_s if literal_single_rep?(measurable, rep_metric)

    metric_unit_msg(rep_metric)
  end

  def literal_single_rep?(measurable, rep_metric)
    rep_metric.value == 1 &&
      measurable.respond_to?(:reps_defined_by_interval?) &&
      !measurable.reps_defined_by_interval?
  end

  def measurable_reps_msg(measurable)
    rep_metric = measurable.prescription_metrics.find(&:rep?)
    return unless rep_metric

    metric_unit_msg(rep_metric)
  end

  def measurable_additional_metrics(measurable)
    parts = [additional_metrics_msg(additional_metrics(measurable)), relative_load_msg(measurable)].compact
    "(#{parts.join(' / ')})" if parts.any?
  end

  def additional_metrics_msg(metrics)
    return if metrics.empty?
    return sex_specific_metrics_msg(metrics) if grouped_sex_specific_metrics?(metrics)

    metrics.map { |metric| metric_unit_msg(metric) }.join(' / ')
  end

  # A single set (one round, one entry, e.g. one line of a "5x5 Back Squat") isn't a "breakdown"
  # at all -- it's just restating the reps count, so showing "[5]" would be noise rather than
  # information. Only render once there's more than one recorded set to actually reveal.
  def measurable_set_breakdown(measurable)
    return unless measurable.respond_to?(:set_breakdown_rounds)

    rounds = measurable.set_breakdown_rounds
    return if rounds.blank? || rounds.sum(&:size) <= 1

    "[#{rounds.map { |round| round.join('-') }.join(', ')}]"
  end

  def measurable_notes(measurable)
    return unless measurable.respond_to?(:notes) && measurable.notes.present?

    "** #{measurable.notes}"
  end

  def additional_metrics(measurable)
    metrics = leading_prescription(measurable)&.additional_metrics ||
              measurable.prescription_metrics.reject(&:rep?)
                        .reject { |metric| duration_metric?(metric) }
                        .select { |metric| visible_metric?(metric) }

    metrics.sort_by { |metric| additional_metric_display_order(metric) }
  end

  def leading_prescription(measurable)
    return unless measurable.is_a?(Exercise)

    Measurable::LeadingPrescription.new(measurable.prescription_metrics)
  end

  def grouped_sex_specific_metrics?(metrics)
    metrics.length > 1 && metrics.all?(&:sex_specific?)
  end

  def visible_metric?(metric) = metric.value.present? || metric.sex_specific?

  def max_load_test_msg(measurable, rep_metric, duration_metric)
    "#{duration_metric_msg(duration_metric)} to find a #{rep_metric.value}-rep max #{measurable.movement.name}"
  end

  def duration_metric(measurable) = measurable.prescription_metrics.find { |metric| duration_metric?(metric) && metric.value.present? }

  def duration_metric?(metric) = metric.seconds? || metric.time?

  def movement_name_for_rep_metric(movement_name, metric)
    pluralize_movement?(metric) ? movement_name.pluralize : movement_name
  end

  def leading_movement_msg(measurable, rep_metric)
    leading = leading_prescription(measurable)
    return unless leading&.metric
    return rep_movement_msg(measurable, rep_metric) if leading.metric.rep?

    [leading.text, measurable.movement.name].compact_blank.join(' ')
  end

  def pluralize_movement?(metric)
    return metric.value > 1 if metric.value.present?
    return [metric.female_value, metric.male_value].compact.max > 1 if metric.sex_specific?

    false
  end

  def max_rep_metric?(metric) = metric.rep? && metric.value.blank? && !metric.sex_specific?

  def duration_movement_msg(measurable, rep_metric, duration_metric)
    movement_name = duration_pluralize_movement?(rep_metric) ? measurable.movement.name.pluralize : measurable.movement.name

    [duration_metric_msg(duration_metric), movement_name].join(' ')
  end

  def duration_pluralize_movement?(rep_metric) = rep_metric.present? && rep_metric.value.blank?

  def duration_metric_msg(metric)
    total_seconds = metric.value.to_i
    hours, remainder = total_seconds.divmod(3600)
    minutes, seconds = remainder.divmod(60)

    return format('%<hours>d:%<minutes>02d:%<seconds>02d', hours: hours, minutes: minutes, seconds: seconds) if hours.positive?

    format('%<minutes>d:%<seconds>02d', minutes: minutes, seconds: seconds)
  end
end
