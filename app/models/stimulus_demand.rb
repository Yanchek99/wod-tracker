# What one exercise is trying to demand, as a target the scaling engine can compare to an
# athlete's capability (#1982, cf/docs/decisions.md 2026-12-12). Built only from stimulus the app
# already stores: each value resolves authored, then extracted, then the current prediction
# (IntendedStimulus). Loading is never derived here -- StimulusCalculator is the one place that
# derives it. Reads only; nothing is written.
#
# target_percent_1rm: [low, high] whole percents of 1RM (either end may be nil). The workout's
# own pair wins, taken whole; otherwise an app-heuristic table keyed on loading, read from the
# calculator's band edges so it agrees with the derived loading. Only a barbell lift has a 1RM.
# target_unbroken_reps: reps in one unbroken set, one entry per round of an interval scheme
# (21-15-9), else one entry, since every round is the same.
# confidence: the lowest of the values used (an authored or extracted value, or a prediction
# without a confidence of its own, counts as 1.0); nil when no stimulus is known.
module StimulusDemand
  ExerciseDemand = Data.define(:loading, :max_sets, :target_unbroken_reps, :target_percent_1rm, :confidence)

  EMPTY = ExerciseDemand.new(loading: nil, max_sets: nil, target_unbroken_reps: nil, target_percent_1rm: nil,
                             confidence: nil).freeze
  LOADED = %w[light moderate heavy].freeze
  CERTAIN = 1.0

  module_function

  # A partitioned segment (reps split and ordered however the athlete likes, e.g. Murph) has no
  # fixed effort, so its movements get no targets.
  def for(exercise, reference = StimulusReference.current)
    return EMPTY if exercise.segment.partitioned?

    loading, sets = %i[stimulus_loading stimulus_sets_max].map { |field| known(exercise, field) }
    workout_percent = workout_percent(exercise.segment.workout)
    ExerciseDemand.new(
      loading: loading&.value, max_sets: sets&.value,
      target_unbroken_reps: unbroken_reps(exercise, sets&.value),
      target_percent_1rm: workout_percent&.value || table_percent(exercise, loading, reference),
      confidence: confidence([loading, sets, workout_percent])
    )
  end

  # The resolved stimulus value, or nil when there is none (a prediction row can leave a field blank).
  def known(exercise, field)
    stimulus = exercise.intended_stimulus_for(field)
    stimulus unless stimulus&.value.nil?
  end

  # The workout's authored or extracted pair if either end is set, else the current
  # prediction's pair -- never one end from each.
  def workout_percent(workout)
    fields = IntendedStimulus::PERCENT_FIELDS
    authored = fields.map { |field| workout[field] }
    return IntendedStimulus::StimulusValue.new(value: authored, source: workout.stimulus_source, confidence: nil) if authored.any?

    prediction = workout.stimulus_predictions.current.first
    pair = prediction && fields.map { |field| prediction[field] }
    IntendedStimulus::StimulusValue.new(value: pair, source: prediction.source, confidence: prediction.confidence) if pair&.any?
  end

  # Heavy from the heavy boundary to 100; moderate from the lift family's light edge to the heavy
  # boundary; light below the light edge.
  def table_percent(exercise, stimulus, reference)
    loading = stimulus&.value
    return unless LOADED.include?(loading)

    profile = reference.profile(exercise.movement)
    return unless profile&.basis == 'barbell'

    heavy = percent(reference.constant(:heavy_boundary))
    edge = profile.light_below && percent(profile.light_below)
    { 'heavy' => [heavy, 100], 'moderate' => [edge, heavy], 'light' => [nil, edge] }.fetch(loading)
  end

  def percent(ratio)
    (ratio * 100).round
  end

  # A distance, calorie or duration line has no reps to break up.
  def unbroken_reps(exercise, max_sets)
    return unless max_sets && StimulusCalculator::Volume.measures(exercise).empty?

    rounds = round_reps(exercise)
    rounds.map { |reps| (reps.to_f / max_sets).ceil } if rounds.any? && rounds.all?(&:positive?)
  end

  def round_reps(exercise)
    segment = exercise.segment
    return segment.interval_scheme.split('-').map { |step| step.to_i * (exercise.reps || 1) } if segment.interval?

    [exercise.reps.to_i]
  end

  def confidence(stimuli)
    stimuli.compact.map { |stimulus| stimulus.confidence || CERTAIN }.min
  end
end
