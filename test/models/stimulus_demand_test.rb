require 'test_helper'
require_relative '../support/stimulus_test_reference'

module StimulusDemandTestHelpers
  include StimulusTestReference

  private

  def demand_for(exercise)
    StimulusDemand.for(exercise, test_reference)
  end

  def squat_exercise
    build_workout('Squat Demand', movements: [{ movement: movements(:back_squat), reps: 15 }]).exercises.first
  end

  def predict(exercise, confidence: nil, **values)
    exercise.stimulus_predictions.create!(source: :derived, model_version: 'calc-v1', current: true, confidence:, **values)
  end
end

# Resolution, confidence and the %1RM target.
class StimulusDemandTest < ActiveSupport::TestCase
  include StimulusDemandTestHelpers

  test 'authored loading beats the current prediction' do
    exercise = squat_exercise
    predict(exercise, stimulus_loading: :light)
    exercise.update!(stimulus_loading: :heavy, stimulus_source: :authored)

    demand = demand_for(exercise)

    assert_equal 'heavy', demand.loading
    assert_in_delta 1.0, demand.confidence
  end

  test 'the current prediction is used when nothing is authored' do
    exercise = squat_exercise
    predict(exercise, stimulus_loading: :light, stimulus_sets_max: 2, confidence: 0.6)

    demand = demand_for(exercise)

    assert_equal 'light', demand.loading
    assert_equal 2, demand.max_sets
    assert_in_delta 0.6, demand.confidence
  end

  test 'a calculator prediction without a confidence counts as certain' do
    exercise = squat_exercise
    predict(exercise, stimulus_loading: :light)

    assert_in_delta 1.0, demand_for(exercise).confidence
  end

  test 'confidence is the lowest of the values used' do
    exercise = squat_exercise
    predict(exercise, stimulus_sets_max: 2, confidence: 0.4)
    exercise.update!(stimulus_loading: :heavy, stimulus_source: :authored)

    demand = demand_for(exercise)

    assert_equal 2, demand.max_sets
    assert_in_delta 0.4, demand.confidence
  end

  test 'each loading band maps to its percent pair' do
    { heavy: [80, 100], moderate: [50, 85], light: [nil, 50] }.each do |loading, pair|
      assert_equal pair, percent_for_loading(loading), loading.to_s
    end
  end

  test 'an unloaded movement has no percent target' do
    assert_nil percent_for_loading(:unloaded)
  end

  test 'the clean family uses its own light edge' do
    exercise = build_workout('Clean Demand', movements: [{ movement: movements(:clean_and_jerk), reps: 5 }])
               .exercises.first
    exercise.update!(stimulus_loading: :moderate, stimulus_source: :authored)

    assert_equal [45, 85], demand_for(exercise).target_percent_1rm
  end

  test 'an implement has no percent target' do
    kettlebell = Movement.create!(name: 'Demand Kettlebell Swing', family: :weightlifting, equipment: :kettlebell)
    exercise = build_workout('Kettlebell Demand', movements: [{ movement: kettlebell, reps: 21 }]).exercises.first
    exercise.update!(stimulus_loading: :heavy, stimulus_source: :authored)

    demand = demand_for(exercise)

    assert_equal 'heavy', demand.loading
    assert_nil demand.target_percent_1rm
  end

  test "the workout's authored percent pair overrides the table" do
    exercise = squat_exercise
    exercise.update!(stimulus_loading: :heavy, stimulus_source: :authored)
    workout = exercise.segment.workout
    workout.stimulus_predictions.create!(source: :derived, model_version: 'calc-v1', current: true,
                                         stimulus_percent_1rm_low: 70, stimulus_percent_1rm_high: 75)
    workout.update!(stimulus_percent_1rm_low: 80, stimulus_percent_1rm_high: 90, stimulus_source: :authored)

    assert_equal [80, 90], demand_for(exercise.reload).target_percent_1rm
  end

  test "the workout's predicted percent pair is taken whole" do
    exercise = squat_exercise
    exercise.update!(stimulus_loading: :heavy, stimulus_source: :authored)
    exercise.segment.workout.stimulus_predictions.create!(source: :derived, model_version: 'calc-v1', current: true,
                                                          stimulus_percent_1rm_low: 80)

    assert_equal [80, nil], demand_for(exercise.reload).target_percent_1rm
  end

  private

  def percent_for_loading(loading)
    exercise = squat_exercise
    exercise.update!(stimulus_loading: loading, stimulus_source: :authored)
    demand_for(exercise).target_percent_1rm
  end
end

# Which movements a percent applies to, and the exercise's own prescribed percent.
class StimulusDemandPercentSourceTest < ActiveSupport::TestCase
  include StimulusDemandTestHelpers

  test "the workout's percent pair skips a movement with no 1RM" do
    workout = build_workout('Heavy Day Demand', movements: [{ movement: movements(:back_squat), reps: 3 },
                                                            { movement: movements(:pull_up), reps: 10 }])
    workout.update!(stimulus_percent_1rm_low: 80, stimulus_percent_1rm_high: 80, stimulus_source: :authored)
    squat, pull_up = workout.exercises

    assert_equal [80, 80], demand_for(squat).target_percent_1rm
    assert_nil demand_for(pull_up).target_percent_1rm
  end

  test "the workout's percent pair skips an unloaded barbell movement" do
    exercise = squat_exercise
    exercise.update!(stimulus_loading: :unloaded, stimulus_source: :authored)
    exercise.segment.workout.update!(stimulus_percent_1rm_low: 80, stimulus_source: :authored)

    assert_nil demand_for(exercise.reload).target_percent_1rm
  end

  test "the exercise's own percent of 1RM wins over the workout and the table" do
    exercise = squat_exercise
    exercise.update!(load_percent: 75, load_percent_of: :one_rep_max, stimulus_loading: :moderate,
                     stimulus_source: :authored)
    exercise.segment.workout.update!(stimulus_percent_1rm_low: 80, stimulus_source: :authored)

    assert_equal [75, 75], demand_for(exercise.reload).target_percent_1rm
  end

  test 'a percent of body weight is not a percent of 1RM' do
    exercise = squat_exercise
    exercise.update!(load_percent: 50, load_percent_of: :body_weight, stimulus_loading: :moderate,
                     stimulus_source: :authored)

    assert_equal [50, 85], demand_for(exercise).target_percent_1rm
  end
end

# Unbroken reps, partitioned segments, missing stimulus, and read-only behavior.
class StimulusDemandRepsTest < ActiveSupport::TestCase
  include StimulusDemandTestHelpers

  test 'an interval scheme gives unbroken reps per round' do
    exercise = fran.exercises.first
    predict(exercise, stimulus_loading: :light, stimulus_sets_max: 3)

    assert_equal [7, 5, 3], demand_for(exercise).target_unbroken_reps
  end

  test 'a rounds segment gives one unbroken target' do
    exercise = build_workout('Rounds Demand', rounds: 5, movements: [{ movement: movements(:pull_up), reps: 20 }])
               .exercises.first
    predict(exercise, stimulus_sets_max: 2)

    assert_equal [10], demand_for(exercise).target_unbroken_reps
  end

  test 'an ascending ladder has no fixed unbroken reps, but an exempt movement does' do
    workout = build_workout('Ladder Demand', score_type: :rep,
                                             movements: [{ movement: movements(:pull_up), reps: 3 },
                                                         { movement: movements(:thruster), reps: 20, ladder_exempt: true }])
    workout.update!(ladder_step: 3)
    rider, exempt = workout.exercises
    predict(rider, stimulus_sets_max: 1)
    predict(exempt, stimulus_sets_max: 2)

    assert_nil demand_for(rider).target_unbroken_reps
    assert_equal [10], demand_for(exempt).target_unbroken_reps
  end

  test 'one set means the whole round unbroken' do
    exercise = squat_exercise
    predict(exercise, stimulus_sets_max: 1)

    assert_equal [15], demand_for(exercise).target_unbroken_reps
  end

  test 'a distance line has no unbroken reps target' do
    exercise = build_workout('Run Demand', movements: [{ movement: movements(:run), reps: 1, distance: 400 }])
               .exercises.first
    predict(exercise, stimulus_sets_max: 1)

    assert_nil demand_for(exercise).target_unbroken_reps
  end

  test 'a partitioned segment gets no targets' do
    exercise = build_workout('Murph Demand', partitioned: true, rounds: 20,
                                             movements: [{ movement: movements(:pull_up), reps: 5 }]).exercises.first
    predict(exercise, stimulus_loading: :unloaded, stimulus_sets_max: 1)

    assert_equal StimulusDemand::ExerciseDemand.new(loading: nil, max_sets: nil, target_unbroken_reps: nil,
                                                    target_percent_1rm: nil, confidence: nil),
                 demand_for(exercise)
  end

  test 'no stimulus at all is nil throughout' do
    demand = demand_for(squat_exercise)

    assert_nil demand.loading
    assert_nil demand.max_sets
    assert_nil demand.target_unbroken_reps
    assert_nil demand.target_percent_1rm
    assert_nil demand.confidence
  end

  test 'nothing is written' do
    exercise = squat_exercise
    predict(exercise, stimulus_loading: :heavy, stimulus_sets_max: 8)

    assert_no_difference 'StimulusPrediction.count' do
      demand_for(exercise)
    end
    assert_nil exercise.reload.stimulus_loading
    assert_nil exercise.stimulus_sets_max
  end
end
