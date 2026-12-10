require 'test_helper'

class ExerciseRelativeLoadTest < ActiveSupport::TestCase
  def relative_deadlift(percent, basis)
    workouts(:segmented).segments.build(position: 9)
                        .exercises.build(movement: movements(:deadlift), position: 1, reps: 1,
                                         load_percent: percent, load_percent_of: basis)
  end

  def log_deadlift(user, reps:, load:)
    log = user.logs.create!(workout: workouts(:fran), score_type: :time)
    log.movement_logs.create!(movement: movements(:deadlift), reps:, load:)
  end

  test 'relative load resolves from body weight rounded to 5 lb' do
    assert_equal 295, relative_deadlift(150, :body_weight).relative_load_for(users(:mathew))
    assert_equal 145, relative_deadlift(75, :body_weight).relative_load_for(users(:mathew))
  end

  test "relative load resolves from the user's logged 1RM" do
    log_deadlift(users(:mathew), reps: 1, load: 300)
    log_deadlift(users(:mathew), reps: 3, load: 320)

    assert_equal 240, relative_deadlift(80, :one_rep_max).relative_load_for(users(:mathew))
  end

  test 'relative load without a 1RM resolves to nil' do
    assert_nil relative_deadlift(80, :one_rep_max).relative_load_for(users(:mathew))
  end

  test 'relative load requires both columns' do
    exercise = relative_deadlift(150, nil)

    assert_not exercise.valid?
    assert_includes exercise.errors[:load_percent_of], "can't be blank"
  end

  test 'relative load rejects a non-positive percent' do
    exercise = relative_deadlift(0, :body_weight)

    assert_not exercise.valid?
    assert_includes exercise.errors[:load_percent], 'must be greater than 0'
  end

  test 'relative load cannot be combined with a fixed load' do
    exercise = relative_deadlift(150, :body_weight)
    exercise.load = 225

    assert_not exercise.valid?
    assert_includes exercise.errors[:load_percent], 'cannot be set with a fixed load'
  end

  test 'relative load is load-bearing' do
    exercise = relative_deadlift(150, :body_weight)

    assert_predicate exercise, :relative_load?
    assert_predicate exercise, :load_bearing?
  end
end
