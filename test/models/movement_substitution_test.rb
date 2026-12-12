require 'test_helper'

class MovementSubstitutionTest < ActiveSupport::TestCase
  test 'stores directed substitutions' do
    substitution = movement_substitutions(:backsqt_frontsqt)

    assert substitution.direction_easier?
    assert_equal movements(:front_squat), substitution.movement
    assert_equal movements(:back_squat), substitution.substitute_movement
  end

  test 'requires substitute to be different from movement' do
    substitution = MovementSubstitution.new(
      movement: movements(:pullup),
      substitute_movement: movements(:pullup),
      direction: :easier
    )

    assert_not substitution.valid?
    assert_includes substitution.errors[:substitute_movement], 'must be different from movement'
  end

  test 'allows only one direction per ordered movement pair' do
    substitution = MovementSubstitution.new(
      movement: movements(:front_squat),
      substitute_movement: movements(:back_squat),
      direction: :harder
    )

    assert_not substitution.valid?
    assert_includes substitution.errors[:substitute_movement_id], 'has already been taken'
  end

  test 'rejects inverse movement pairs with the same direction' do
    substitution = MovementSubstitution.new(
      movement: movements(:back_squat),
      substitute_movement: movements(:front_squat),
      direction: :easier
    )

    assert_not substitution.valid?
    assert_includes substitution.errors[:substitute_movement], 'already has an inverse substitution'
  end

  test 'rejects inverse movement pairs with complementary directions' do
    substitution = MovementSubstitution.new(
      movement: movements(:back_squat),
      substitute_movement: movements(:front_squat),
      direction: :harder
    )

    assert_not substitution.valid?
    assert_includes substitution.errors[:substitute_movement], 'already has an inverse substitution'
  end

  test 'database rejects inverse movement pairs' do
    timestamp = MovementSubstitution.connection.quote(Time.current)

    assert_raises ActiveRecord::RecordNotUnique do
      MovementSubstitution.connection.execute(<<~SQL.squish)
        INSERT INTO movement_substitutions
          (movement_id, substitute_movement_id, direction, created_at, updated_at)
        VALUES
          (#{movements(:back_squat).id}, #{movements(:front_squat).id},
           #{MovementSubstitution.directions.fetch(:harder)}, #{timestamp}, #{timestamp})
      SQL
    end
  end

  test 'rejects inverse lateral movement pairs as redundant' do
    substitution = MovementSubstitution.new(
      movement: movements(:row),
      substitute_movement: movements(:run),
      direction: :lateral
    )

    assert_not substitution.valid?
    assert_includes substitution.errors[:substitute_movement], 'already has an inverse substitution'
  end

  test 'easier options follow direct easier rows and inverse harder rows' do
    pull_up = movement('Kipping Pull-up', :intermediate, :vertical_pull)
    jumping = movement('Jumping Pull-up', :basic, :vertical_pull)
    ring_row = movement('Ring Row', :basic, :horizontal_pull)
    substitute(pull_up, jumping, :easier)
    substitute(pull_up, movement('Strict Pull-up', :advanced, :vertical_pull), :harder)
    substitute(pull_up, movement('Banded Pull-up', :basic, :vertical_pull), :lateral)
    substitute(ring_row, pull_up, :harder)

    assert_equal [jumping, ring_row], pull_up.easier_options
  end

  test 'easier options rank same plane before same push/pull before other functions' do
    muscle_up = movement('Muscle-up', :advanced, :vertical_pull)
    push_up = movement('Push-up', :basic, :horizontal_push)
    ring_row = movement('Ring Row', :basic, :horizontal_pull)
    chest_to_bar = movement('Chest-to-bar Pull-up', :intermediate, :vertical_pull)
    [push_up, ring_row, chest_to_bar].each { |option| substitute(muscle_up, option, :easier) }

    assert_equal [chest_to_bar, ring_row, push_up], muscle_up.easier_options
  end

  test 'easier options break ties by skill level descending then name' do
    pull_up = movement('Kipping Pull-up', :advanced, :vertical_pull)
    beta = movement('Beta', :basic, :vertical_pull)
    zeta = movement('Zeta', :intermediate, :vertical_pull)
    alpha = movement('Alpha', :basic, :vertical_pull)
    [beta, zeta, alpha].each { |option| substitute(pull_up, option, :easier) }

    assert_equal [zeta, alpha, beta], pull_up.easier_options
  end

  test 'easier options sort movements without primary functions by skill and name' do
    double_under = movement('Double-under', :intermediate)
    single_under = movement('Single-under', :basic)
    jumping_jack = movement('Jumping Jack', :basic)
    [single_under, jumping_jack].each { |option| substitute(double_under, option, :easier) }

    assert_equal [jumping_jack, single_under], double_under.easier_options
  end

  test 'easier options match any shared primary function' do
    thruster = movement('Barbell Thruster', :intermediate, :squat, :vertical_push)
    push_up = movement('Push-up', :intermediate, :horizontal_push)
    push_press = movement('Push Press', :basic, :vertical_push)
    [push_up, push_press].each { |option| substitute(thruster, option, :easier) }

    assert_equal [push_press, push_up], thruster.easier_options
  end

  test 'easier options expose equipment' do
    pull_up = movement('Kipping Pull-up', :intermediate, :vertical_pull)
    ring_row = movement('Ring Row', :basic, :horizontal_pull)
    ring_row.update!(equipment: :rings)
    substitute(pull_up, ring_row, :easier)

    assert_equal ['rings'], pull_up.easier_options.map(&:equipment)
  end

  private

  def movement(name, skill_level, *primary_functions)
    Movement.create!(name: "#{name} (substitution test)", family: :gymnastics, skill_level:,
                     function_roles: { primary: primary_functions })
  end

  def substitute(movement, substitute_movement, direction)
    MovementSubstitution.create!(movement:, substitute_movement:, direction:)
  end
end
