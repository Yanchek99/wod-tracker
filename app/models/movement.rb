class Movement < ApplicationRecord
  # Single vs. double loading only applies to handheld implements. Keep the
  # name fallback until seeded taxonomy is complete for all movement records.
  IMPLEMENT_COUNT_NAME_PATTERN = /dumbbell|kettlebell/i

  FAMILIES = {
    monostructural: 0,
    gymnastics: 1,
    weightlifting: 2,
    rest: 3
  }.freeze

  FUNCTIONS = {
    squat: 0,
    hinge: 1,
    vertical_push: 2,
    vertical_pull: 3,
    horizontal_push: 4,
    horizontal_pull: 5,
    trunk_flexion: 6,
    trunk_extension: 7
  }.freeze

  EQUIPMENT = {
    barbell: 0,
    dumbbell: 1,
    kettlebell: 2,
    medicine_ball: 3,
    box: 4,
    pull_up_bar: 5,
    rings: 6,
    rope: 7,
    machine: 8,
    jump_rope: 9,
    sled: 10,
    mixed: 11,
    sandbag: 12,
    vest: 13,
    plate: 14
  }.freeze

  # Body region and push/pull per function, for ranking substitutes (L1 p. 79).
  # Vertical and horizontal variants share a group, so a ring row stays a close
  # pull-up substitute: it keeps the upper-body pull and changes only the plane.
  FUNCTION_GROUPS = {
    squat: :lower_body,
    hinge: :lower_body,
    vertical_push: :upper_push,
    horizontal_push: :upper_push,
    vertical_pull: :upper_pull,
    horizontal_pull: :upper_pull,
    trunk_flexion: :trunk,
    trunk_extension: :trunk
  }.freeze

  SKILL_LEVELS = {
    basic: 0,
    intermediate: 1,
    advanced: 2
  }.freeze

  FUNCTION_ROLES = {
    primary: 0,
    secondary: 1,
    tertiary: 2
  }.freeze

  include MovementFunctionRoles

  has_many :exercises, dependent: :destroy
  has_many :movement_logs, dependent: :destroy
  has_many :athlete_capabilities, dependent: :destroy
  has_many :movement_substitutions, dependent: :destroy
  has_many :substitutes, through: :movement_substitutions, source: :substitute_movement
  has_many :inverse_movement_substitutions,
           class_name: 'MovementSubstitution',
           foreign_key: :substitute_movement_id,
           dependent: :destroy,
           inverse_of: :substitute_movement
  has_many :substituted_for_movements, through: :inverse_movement_substitutions, source: :movement

  enum :family, FAMILIES, prefix: true
  enum :equipment, EQUIPMENT, prefix: true
  enum :skill_level, SKILL_LEVELS, prefix: true

  validates :name, presence: true, uniqueness: { case_sensitive: false }

  scope :supporting_implement_count, lambda {
    equipment_dumbbell.or(equipment_kettlebell).or(where('name ~* ?', IMPLEMENT_COUNT_NAME_PATTERN.source))
  }

  def supports_implement_count?
    equipment_dumbbell? || equipment_kettlebell? || name.to_s.match?(IMPLEMENT_COUNT_NAME_PATTERN)
  end

  # Easier substitutes, closest first: the same primary function (same plane),
  # then the same body region and push/pull, then the rest. Ties go to the
  # higher skill level, then name. See cf/docs/decisions.md (2026-12-12).
  def easier_options
    substitute_ids = movement_substitutions.direction_easier.select(:substitute_movement_id)
    substituted_for_ids = inverse_movement_substitutions.direction_harder.select(:movement_id)
    options = Movement.where(id: substitute_ids).or(Movement.where(id: substituted_for_ids))
                      .includes(:movement_function_roles)
    options.sort_by do |option|
      [substitution_closeness(option), -SKILL_LEVELS.fetch(option.skill_level&.to_sym, -1), option.name]
    end
  end

  def self.search_by_name(name)
    return all unless name

    query = name.split.reduce(nil) do |q, word|
      q.nil? ? arel_table[:name].matches("%#{word}%") : q.and(arel_table[:name].matches("%#{word}%"))
    end
    where(query)
  end

  private

  def substitution_closeness(option)
    functions = primary_functions
    option_functions = option.primary_functions
    return 0 if functions.intersect?(option_functions)
    return 1 if FUNCTION_GROUPS.values_at(*functions).intersect?(FUNCTION_GROUPS.values_at(*option_functions))

    2
  end

  protected

  def primary_functions
    movement_function_roles.select(&:role_primary?).map { |role| role.movement_function.to_sym }
  end
end
