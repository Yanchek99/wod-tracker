require 'test_helper'
require_relative '../../support/stimulus_test_reference'

module StimulusCalculator
  class VolumeTest < ActiveSupport::TestCase
    include StimulusTestReference

    setup { @rest = Movement.create!(name: 'Rest', family: :rest) }

    test 'rest ending each round is not taken after the last round' do
      workout = build_workout('End Rest', rounds: 2, movements: [run_lap, { movement: @rest, duration_seconds: 60 }])

      assert_equal({ second: 60 }, Volume.for(workout.exercises.second))
    end

    test 'rest in the middle of a round is taken every round' do
      workout = build_workout('Mid Rest', rounds: 2, movements: [{ movement: @rest, duration_seconds: 60 }, run_lap])

      assert_equal({ second: 120 }, Volume.for(workout.exercises.first))
    end

    test 'rest ending an earlier segment is the rest before the next segment' do
      workout = build_workout('Two Parts', rounds: 2, movements: [run_lap, { movement: @rest, duration_seconds: 60 }])
      workout.segments.create!(position: 2).exercises.create!(position: 1, **run_lap)

      assert_equal({ second: 120 }, Volume.for(workout.reload.segments.first.exercises.last))
    end

    private

    def run_lap
      { movement: movements(:run), distance: 400, distance_unit: :meter }
    end
  end
end
