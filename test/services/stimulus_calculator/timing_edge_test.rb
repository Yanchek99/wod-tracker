require 'test_helper'
require_relative '../../support/stimulus_test_reference'

module StimulusCalculator
  # Timing cases at the edges: prescribed rest in an AMRAP, scores that aren't rounds or reps, and
  # a segment with no work.
  class TimingEdgeTest < ActiveSupport::TestCase
    include StimulusTestReference

    setup { @rest = Movement.create!(name: 'Rest', family: :rest) }

    # One round: 10 light thrusters x 2.0 s + 1 transition = 30 s of work, then 60 s rest = 90 s.
    # Slow, only the work doubles: 30 + 60 + 30 = 120 s. 600 / 120 = 5 rounds; 600 / 90 -> 7.
    test 'an AMRAP keeps its prescribed rest fixed' do
      workout = build_workout('Rest AMRAP', score_type: :round, time_seconds: 600,
                                            movements: [{ movement: movements(:thruster), reps: 10, load: 95 },
                                                        { movement: @rest, duration_seconds: 60 }])

      result = StimulusCalculator.workout(workout, test_reference)

      assert_equal [5, 7], result.values_at(:stimulus_range_low, :stimulus_range_high)
      assert_equal [30, 60], result.values_at(:stimulus_round_seconds_low, :stimulus_round_seconds_high)
    end

    test 'a calorie-scored AMRAP gets no expected result' do
      workout = build_workout('Cal AMRAP', score_type: :calorie, time_seconds: 600,
                                           movements: [{ movement: movements(:thruster), reps: 10, load: 95 }])

      result = StimulusCalculator.workout(workout, test_reference)

      assert_nil result[:stimulus_range_low]
      assert_nil result[:stimulus_range_high]
    end

    test 'a segment of only rest gets no round time' do
      workout = build_workout('Only Rest', rounds: 2, movements: [{ movement: @rest, duration_seconds: 60 }])

      assert_nil StimulusCalculator.workout(workout, test_reference)[:stimulus_round_seconds_low]
    end
  end
end
