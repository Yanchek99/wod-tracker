require 'test_helper'

class EasierMovementOptionsTest < ActiveSupport::TestCase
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

  test 'easier options rank a shared secondary function after same push/pull and before unrelated' do
    muscle_up = movement('Muscle-up', :advanced, :vertical_pull)
    muscle_up.update!(function_roles: { primary: [:vertical_pull], secondary: [:vertical_push] })
    dip = movement('Dip', :basic, :vertical_push)
    ring_row = movement('Ring Row', :basic, :horizontal_pull)
    squat = movement('Air Squat', :intermediate, :squat)
    [squat, dip, ring_row].each { |option| substitute(muscle_up, option, :easier) }

    assert_equal [ring_row, dip, squat], muscle_up.reload.easier_options
  end

  test 'easier options keep opposite trunk functions apart' do
    hollow_rock = movement('Hollow Rock', :intermediate, :trunk_flexion)
    back_extension = movement('Back Extension', :intermediate, :trunk_extension)
    kettlebell_swing = movement('Kettlebell Swing', :basic, :hinge)
    kettlebell_swing.update!(function_roles: { primary: [:hinge], secondary: [:trunk_flexion] })
    [back_extension, kettlebell_swing].each { |option| substitute(hollow_rock, option, :easier) }

    assert_equal [kettlebell_swing, back_extension], hollow_rock.easier_options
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

  test 'every movement function has a ranking group' do
    assert_equal Movement::FUNCTIONS.keys.sort, EasierMovementOptions::FUNCTION_GROUPS.keys.sort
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
