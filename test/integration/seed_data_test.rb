require 'test_helper'

class SeedDataTest < ActiveSupport::TestCase
  WORKOUT_SEED_FILES = %w[benchmark_workouts hero_workouts open_workouts cf_workouts].freeze
  MOVEMENT_SEED_BLOCK = /^\w+ = Movement\.find_or_initialize_by\(name: '[^']+'\)\.tap do \|movement\|\n.*?^end$/m
  # The chains #1983 asks the seeds to cover, hardest first.
  SUBSTITUTION_CHAINS = [
    ['Butterfly Pull-up', 'Pull-up', 'Jumping Pull-up', 'Ring Row'],
    ['Chest-to-bar Pull-up', 'Pull-up', 'Jumping Pull-up', 'Ring Row'],
    ['Pull-up', 'Banded Pull-up', 'Ring Row'],
    ['Muscle-up', 'Chest-to-bar Pull-up'],
    ['Muscle-up', 'Dip'],
    ['Bar Muscle-up', 'Chest-to-bar Pull-up'],
    ['Bar Muscle-up', 'Dip'],
    ['Ring Muscle-up', 'Chest-to-bar Pull-up'],
    ['Ring Muscle-up', 'Ring Dip'],
    ['Handstand Push-up', 'Pike Push-up', 'Push-up'],
    ['Toes to Bar', 'Knees-to-elbows', 'Hanging Knee Raise', 'Sit-up'],
    ['Double-under', 'Single-under'],
    ['Single-leg Squat (Pistol)', 'Box Pistol', 'Air Squat'],
    ['Rope Climb', 'Pull-to-stand', 'Ring Row']
  ].freeze

  test 'every seeded substitution names seeded movements and owns its pair once' do
    pairs = seed_source('movement_substitutions').scan(/\['([^']+)', '([^']+)', :(\w+)\]/)

    assert_not_empty pairs
    assert_empty pairs.flat_map { |movement, substitute, _| [movement, substitute] } - seeded_movement_names
    assert_empty pairs.map { |_, _, direction| direction } - MovementSubstitution::DIRECTIONS.keys.map(&:to_s)
    assert_empty(pairs.select { |movement, substitute, _| movement == substitute })

    unordered = pairs.map { |movement, substitute, _| [movement, substitute].sort }

    assert_equal unordered.uniq.size, unordered.size, 'a movement pair appears more than once'
  end

  test 'seeded substitutions are valid, idempotent and rank the pull-up chain' do
    load_seeded_movements
    MovementSubstitution.delete_all
    load_seed_file('movement_substitutions')
    seeded_count = MovementSubstitution.count
    load_seed_file('movement_substitutions')

    assert_equal seeded_count, MovementSubstitution.count
    invalid = MovementSubstitution.includes(:movement, :substitute_movement).reject(&:valid?).map do |row|
      "#{row.movement.name} -> #{row.substitute_movement.name}: #{row.errors.full_messages.to_sentence}"
    end

    assert_empty invalid

    pull_up_options = Movement.find_by!(name: 'Pull-up').easier_options.map(&:name)

    assert_operator pull_up_options.index('Jumping Pull-up'), :<, pull_up_options.index('Ring Row')
    assert_includes Movement.find_by!(name: 'Toes to Bar').easier_options.map(&:name), 'Knees-to-elbows'
  end

  test 'every step of each seeded substitution chain has an easier option' do
    load_seeded_movements
    MovementSubstitution.delete_all
    load_seed_file('movement_substitutions')

    missing = SUBSTITUTION_CHAINS.flat_map { |chain| chain.each_cons(2).to_a }.uniq.reject do |movement, easier|
      Movement.find_by!(name: movement).easier_options.map(&:name).include?(easier)
    end

    assert_empty(missing.map { |movement, easier| "#{movement} -> #{easier}" })
  end

  test 'every workout stimulus entry names a seeded workout with an ordered range' do
    entries = seed_source('workout_stimulus').scan(/^  '((?:[^'\\]|\\.)+)' => \{\s*range: \[(\w+), (\w+)\]/)

    assert_not_empty entries
    assert_empty entries.map { |name, _, _| name.delete('\\') } - seeded_workout_names

    entries.each do |name, low, high|
      next if low == 'nil' || high == 'nil'

      assert_operator Integer(high), :>=, Integer(low), "#{name} range is reversed"
    end
  end

  test 'every workout stimulus exercise is keyed by a seeded movement' do
    movements = seed_source('workout_stimulus').scan(/^      '((?:[^'\\]|\\.)+)' => [{\[]/).flatten

    assert_not_empty movements
    assert_empty movements.map { |name| name.delete('\\') }.uniq - seeded_movement_names
  end

  private

  def seed_source(name)
    Rails.root.join('db/seeds', "#{name}.rb").read
  end

  # Runs only the movement definitions from db/seeds.rb, which are self-contained,
  # so the substitution seed can be loaded without the workout seeds.
  def load_seeded_movements
    source = Rails.root.join('db/seeds.rb').read
    blocks = source.to_enum(:scan, MOVEMENT_SEED_BLOCK).map { Regexp.last_match }

    assert_equal seeded_movement_names.size, blocks.size, 'a movement seed is not in the standard block form'
    blocks.each do |block|
      line = source[0, block.begin(0)].count("\n") + 1
      eval(block[0], binding, 'db/seeds.rb', line) # rubocop:disable Security/Eval
    end
  end

  def load_seed_file(name)
    path = Rails.root.join('db/seeds', "#{name}.rb")
    eval(path.read, binding, path.to_s, 1) # rubocop:disable Security/Eval
  end

  def seeded_movement_names
    Rails.root.join('db/seeds.rb').read.scan(/Movement\.find_or_(?:create|initialize)_by\(name: '([^']+)'\)/).flatten
  end

  def seeded_workout_names
    WORKOUT_SEED_FILES.flat_map do |file|
      seed_source(file).scan(/Workout\.find_or_create_by\(name: (?:'([^']+)'|"([^"]+)")\)/).flatten.compact
    end
  end
end
