module StimulusCalculator
  # Programming Basics pt 1: each movement's time, summed for a round, times the rounds, plus
  # transitions. The fast time is that sum; the range runs to slow_factor x the work (the
  # reference table says where that factor comes from) -- prescribed rest is fixed, so it is
  # added at its own length and left out of the round time. An AMRAP's expected rounds are its
  # time cap over the round time.
  # Every movement must have a pace -- a partial sum would understate the time -- and team
  # workouts get no range (their volume is shared).
  module Timing
    module_function

    def call(workout, reference)
      # A team splits the volume; an ascending ladder's reps grow every round.
      return {} if workout.team? || workout.ascending_ladder?

      workout.amrap? ? amrap(workout, reference) : for_time(workout, reference)
    end

    def for_time(workout, reference)
      total = workout.segments.sum { |segment| segment_seconds(segment, reference) || (return {}) }
      return {} unless total.positive?

      slow = reference.constant(:slow_factor)
      work = total - rest_seconds(workout, reference)
      result = range(total, work, slow)
      rounds = rounds_of(workout.governing_segment)
      result.merge!(round_seconds(work / rounds, slow)) if workout.segments.one? && rounds > 1 && work.positive?
      result
    end

    # Fast: the whole workout. Slow: the work at slow pace plus the fixed rest.
    def range(total, work, slow)
      { stimulus_range_low: total.round, stimulus_range_high: (total + (work * (slow - 1))).round }
    end

    # Prescribed rest across the workout's segments and rounds.
    def rest_seconds(workout, reference)
      workout.segments.sum { |segment| segment_rest_seconds(segment, reference) }
    end

    def segment_rest_seconds(segment, reference)
      segment.exercises.select { |exercise| exercise.movement.family_rest? }
             .sum { |exercise| Pace.seconds(exercise, Volume.for(exercise), reference).to_f }
    end

    # A round's prescribed rest stays fixed: only its work slows, and the round time is the work.
    def amrap(workout, reference)
      segment = workout.governing_segment
      round = segment_seconds(segment, reference)
      return {} unless round&.positive? && segment.time_seconds

      slow = reference.constant(:slow_factor)
      work = round - segment_rest_seconds(segment, reference)
      return {} unless work.positive?

      slow_round = round + (work * (slow - 1))
      expected_result(workout, round, slow_round).merge(round_seconds(work, slow))
    end

    # Rounds for a rounds-scored AMRAP; total reps for a rep-scored one (blank without counted
    # reps). Any other score (calories, inches) gets no expected result.
    def expected_result(workout, round, slow_round)
      per_round = score_per_round(workout)
      return {} unless per_round&.positive?

      bounds = expected_rounds(workout.governing_segment.time_seconds, round, slow_round)
      { stimulus_range_low: bounds.first * per_round, stimulus_range_high: bounds.last * per_round }
    end

    # What one round adds to the score: 1 for a rounds score, the round's reps for a reps score;
    # nil for any other score.
    def score_per_round(workout)
      return 1 if workout.score_round?

      reps_per_round(workout.governing_segment) if workout.score_rep?
    end

    # Whole rounds between the slow and the fast pace; at least one.
    def expected_rounds(cap, round, slow_round)
      [[(cap / slow_round).floor, 1].max, (cap / round).ceil]
    end

    # The segment's fast time across its rounds (one round for an AMRAP), with a transition
    # between consecutive movements; nil when any movement has no pace.
    def segment_seconds(segment, reference)
      exercises = segment.exercises.to_a
      return if exercises.empty?

      work = exercises.sum do |exercise|
        Pace.seconds(exercise, Volume.for(exercise), reference) || (return nil)
      end
      work + (transitions(segment, exercises) * reference.constant(:transition_seconds))
    end

    # Between consecutive movements (rest rows don't count); an AMRAP round also turns over.
    def transitions(segment, exercises)
      movements = exercises.count { |exercise| !exercise.movement.family_rest? }
      [(movements * rounds_of(segment)) - (segment.amrap? ? 0 : 1), 0].max
    end

    def rounds_of(segment)
      return 1 unless segment
      return segment.interval_scheme.split('-').size if segment.interval?

      segment.rounds || 1
    end

    # Score reps in one round: reps, and calories (CrossFit counts each calorie as a rep); a
    # reps: 1 placeholder on a calorie line doesn't count (Volume ignores it).
    def reps_per_round(segment)
      segment.exercises.sum do |exercise|
        effort = Volume.per_effort(exercise)
        effort.fetch(:rep, 0) + effort.fetch(:calorie, 0)
      end
    end

    def round_seconds(seconds, slow)
      { stimulus_round_seconds_low: seconds.round, stimulus_round_seconds_high: (seconds * slow).round }
    end
  end
end
