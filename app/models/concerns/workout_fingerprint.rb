module WorkoutFingerprint
  extend ActiveSupport::Concern

  included do
    before_save :assign_content_key
  end

  # Deterministic identity for the workout's prescribed content: its scoring scheme
  # and ordered parts (top-level exercises and segments, with their prescriptions).
  # Independent of the workout's name, its schedules, and the database ids of its
  # parts, so the same prescription always fingerprints the same regardless of when
  # it is scheduled. Free-text notes are intentionally excluded: they are not a stable
  # prescription field; relative loads (percent of body weight or 1RM) are their own columns (#70).
  def content_fingerprint
    parts = segments.reject(&:marked_for_destruction?)
    return if parts.empty?

    Digest::SHA256.hexdigest(canonical_content(parts).to_json)
  end

  # Recomputes and persists the key without running validations or callbacks. Used by
  # the content-bearing child records (exercises, segments) whose direct changes are
  # not seen by the workout's own before_save. Resets the cached associations first so
  # the fingerprint reflects the current persisted parts even when a loaded child was
  # changed or destroyed.
  def refresh_content_key!
    exercises.reset
    segments.reset
    update_columns(content_key: assignable_content_key) # rubocop:disable Rails/SkipsModelValidations
  end

  # Content identifies a workout, so editing (or creating) one with the same content as
  # an existing workout makes them the same workout. Fold this one's schedules and logs
  # into that canonical workout and delete this one, returning the survivor. Returns
  # self when the content is unique.
  def absorb_duplicate!
    canonical = duplicate_workout
    return self unless canonical

    merge_into!(canonical)
    canonical
  end

  # Structural signature of one segment -- the same content fields the fingerprint
  # is built from -- for detecting a repeated segment group (see WorkoutSegmentGrouping).
  def segment_content_signature(segment)
    canonical_segment(segment)
  end

  private

  # The fingerprint to persist, or nil when another workout already owns this content.
  # Leaving a duplicate's key nil keeps the save from hitting the unique index; the
  # duplicate is resolved by absorb_duplicate! rather than a constraint error.
  def assignable_content_key
    key = content_fingerprint
    return if key.nil?
    return if Workout.where.not(id: id).exists?(content_key: key)

    key
  end

  def duplicate_workout
    key = content_fingerprint
    return if key.nil?

    Workout.where.not(id: id).find_by(content_key: key)
  end

  def merge_into!(canonical)
    transaction do
      schedules.find_each do |schedule|
        if canonical.schedules.exists?(program_id: schedule.program_id, posted_at: schedule.posted_at)
          schedule.destroy!
        else
          schedule.update!(workout: canonical)
        end
      end
      logs.update_all(workout_id: canonical.id) # rubocop:disable Rails/SkipsModelValidations
      reload.destroy!
    end
  end

  def canonical_content(parts)
    {
      score_type:,
      time_cap_seconds:,
      ladder_step:,
      team_size:,
      parts: parts.map { |segment| canonical_segment(segment) }
    }
  end

  def canonical_segment(segment)
    {
      segment: {
        rounds: segment.rounds,
        time_seconds: segment.time_seconds,
        interval_scheme: segment.interval_scheme,
        rest_seconds: segment.rest_seconds,
        exercises: segment.exercises.reject(&:marked_for_destruction?).map { |exercise| canonical_exercise(exercise) }
      }
    }
  end

  # Added only when set, so workouts without a relative load keep their existing content_key.
  def relative_load_identity(exercise)
    return {} unless exercise.relative_load?

    { load_percent: exercise.load_percent, load_percent_of: exercise.load_percent_of }
  end

  def canonical_exercise(exercise)
    {
      movement_id: exercise.movement_id,
      reps: exercise.reps,
      ladder_step_every: exercise.ladder_step_every,
      ladder_exempt: exercise.ladder_exempt,
      duration_seconds: exercise.duration_seconds,
      load: exercise.load,
      female_load: exercise.female_load,
      male_load: exercise.male_load,
      distance: exercise.distance,
      female_distance: exercise.female_distance,
      male_distance: exercise.male_distance,
      distance_unit: exercise.distance_unit,
      distance_units_per_rep: exercise.distance_units_per_rep,
      calories: exercise.calories,
      female_calories: exercise.female_calories,
      male_calories: exercise.male_calories,
      **relative_load_identity(exercise)
    }
  end

  def assign_content_key
    self.content_key = assignable_content_key
  end
end
