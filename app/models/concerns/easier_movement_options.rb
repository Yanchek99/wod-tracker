module EasierMovementOptions
  extend ActiveSupport::Concern

  # Body region and push/pull per function, for ranking substitutes (L1 p. 79).
  # Vertical and horizontal variants share a group, so a ring row stays a close
  # pull-up substitute: it keeps the upper-body pull and changes only the plane.
  # Trunk flexion and extension are opposite directions, so they don't share one.
  FUNCTION_GROUPS = {
    squat: :lower_body,
    hinge: :lower_body,
    vertical_push: :upper_push,
    horizontal_push: :upper_push,
    vertical_pull: :upper_pull,
    horizontal_pull: :upper_pull,
    trunk_flexion: :trunk_flexion,
    trunk_extension: :trunk_extension
  }.freeze

  # Easier substitutes, closest first: the same primary function (same plane),
  # then the same body region and push/pull, then any shared function in any
  # role (a muscle-up's secondary push for a dip), then the rest. Ties go to
  # the higher skill level, then name. See cf/docs/decisions.md (2026-12-12).
  def easier_options
    substitute_ids = movement_substitutions.direction_easier.select(:substitute_movement_id)
    substituted_for_ids = inverse_movement_substitutions.direction_harder.select(:movement_id)
    options = self.class.where(id: substitute_ids).or(self.class.where(id: substituted_for_ids)).includes(:movement_function_roles)
    options.sort_by { |option| substitution_rank(option) }
  end

  protected

  def primary_functions
    movement_function_roles.select(&:role_primary?).map { |role| role.movement_function.to_sym }
  end

  def all_functions
    movement_function_roles.map { |role| role.movement_function.to_sym }
  end

  private

  def substitution_rank(option)
    [substitution_closeness(option), -self.class::SKILL_LEVELS.fetch(option.skill_level&.to_sym, -1), option.name]
  end

  def substitution_closeness(option)
    functions = primary_functions
    option_functions = option.primary_functions
    return 0 if functions.intersect?(option_functions)
    return 1 if function_groups(functions).intersect?(function_groups(option_functions))
    return 2 if all_functions.intersect?(option.all_functions)

    3
  end

  def function_groups(functions)
    functions.map { |function| FUNCTION_GROUPS.fetch(function) }
  end
end
