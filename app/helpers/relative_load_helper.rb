module RelativeLoadHelper
  QUARTER_FRACTIONS = { 0 => '', 25 => '¼', 50 => '½', 75 => '¾' }.freeze

  # A load prescribed relative to the athlete: `1½× BW` for quarter multiples of body weight, else
  # `60% BW`; `80% 1RM` for a percent of their 1-rep max.
  def relative_load_msg(exercise)
    return unless exercise.respond_to?(:relative_load?) && exercise.relative_load?

    percent = exercise.load_percent
    return "#{percent}% 1RM" if exercise.load_percent_of_one_rep_max?

    whole, remainder = percent.divmod(100)
    fraction = QUARTER_FRACTIONS[remainder]
    return "#{percent}% BW" unless fraction

    "#{whole if whole.positive?}#{fraction}× BW"
  end
end
