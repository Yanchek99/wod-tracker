# What one exercise is trying to demand, as a target the scaling engine can compare to an
# athlete's capability (#1982, cf/docs/decisions.md 2026-12-12). Built only from stimulus the app
# already stores: each value resolves authored, then extracted, then the current prediction
# (IntendedStimulus). Loading is never derived here -- StimulusCalculator is the one place that
# derives it. Reads only; nothing is written.
#
# target_percent_1rm: [low, high] whole percents of 1RM (either end may be nil). An exercise
# prescribed as a percent of 1RM gives that percent; otherwise, for a loaded barbell lift only
# (only a barbell lift has a 1RM), the workout's own pair, taken whole, else an app-heuristic
# table keyed on loading, read from the calculator's band edges.
# target_unbroken_reps: reps in one unbroken set, one entry per round of an interval scheme
# (21-15-9), else one entry, since every round is the same; nil on an ascending ladder.
# confidence: the lowest of the values used (an authored or extracted value, a prescribed
# percent, or a prediction without a confidence of its own, counts as 1.0); nil when none is known.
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
    percent = percent_target(exercise, loading, reference)
    ExerciseDemand.new(
      loading: loading&.value, max_sets: sets&.value,
      target_unbroken_reps: unbroken_reps(exercise, sets&.value),
      target_percent_1rm: percent&.value, confidence: confidence([loading, sets, percent])
    )
  end

  # Most specific first: the exercise's own "@ 75% of 1RM", then the workout's pair, then the
  # table. The workout's pair and the table apply only to a barbell lift that carries a load.
  def percent_target(exercise, loading, reference)
    if exercise.load_percent_of_one_rep_max? && exercise.load_percent
      return IntendedStimulus::StimulusValue.new(value: [exercise.load_percent] * 2, source: nil, confidence: nil)
    end
    return unless loaded_barbell?(exercise, loading, reference)

    workout_percent(exercise.segment.workout) || table_value(exercise, loading, reference)
  end

  def loaded_barbell?(exercise, loading, reference)
    loading&.value != 'unloaded' && reference.profile(exercise.movement)&.basis == 'barbell'
  end

  def table_value(exercise, loading, reference)
    pair = table_percent(exercise, loading, reference)
    IntendedStimulus::StimulusValue.new(value: pair, source: nil, confidence: nil) if pair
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

  # Heavy from the heavy-day working floor (80, the one HeavyDay uses) to 100; moderate from the
  # lift family's light edge to the heavy boundary (85); light below the light edge. Heavy and
  # moderate overlap at 80-85, the L2's own "80-85 percent".
  def table_percent(exercise, stimulus, reference)
    loading = stimulus&.value
    return unless LOADED.include?(loading)

    profile = reference.profile(exercise.movement)
    edge = profile.light_below && percent(profile.light_below)
    { 'heavy' => [reference.constant(:heavy_working_percent_low), 100],
      'moderate' => [edge, percent(reference.constant(:heavy_boundary))],
      'light' => [nil, edge] }.fetch(loading)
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

  # An ascending ladder's reps grow every round until the clock stops, so it has no fixed list.
  def round_reps(exercise)
    return [] if exercise.ladder_participant?

    segment = exercise.segment
    return segment.interval_scheme.split('-').map { |step| step.to_i * (exercise.reps || 1) } if segment.interval?

    [exercise.reps.to_i]
  end

  def confidence(stimuli)
    stimuli.compact.map { |stimulus| stimulus.confidence || CERTAIN }.min
  end
end
