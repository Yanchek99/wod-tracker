# Converts a prescribed distance between a run and a lateral machine substitute (Row, Ski Erg,
# Bike Erg, Air Bike), so a swap keeps the stimulus instead of the bare number. This is a
# substitution equivalence, not a unit equivalence, and the values come from published scaling
# charts outside the CrossFit L1/L2 guides (see cf/docs/load-and-distance-equivalence.md).
#
# Every pair is stored as Run -> machine; the machine -> Run direction is derived from the same
# tables. Any other pair returns nil.
module MonostructuralConversion
  RUN = 'Run'.freeze
  RUN_BASIS_METERS = 400

  # Machine meters per 400 m run, [female, male].
  METERS_PER_400M_RUN = {
    'Row' => [400, 500],
    'Ski Erg' => [400, 500],
    'Bike Erg' => [800, 1000],
    'Air Bike' => [900, 1250]
  }.freeze

  # Calories per run distance band, [female, male]. Row, Ski Erg and Bike Erg share the erg column.
  CALORIE_BANDS = [
    { run_meters: 200, erg: [12, 15], air_bike: [12, 15] },
    { run_meters: 400, erg: [32, 40], air_bike: [24, 32] },
    { run_meters: 600, erg: [40, 50], air_bike: [36, 45] },
    { run_meters: 800, erg: [60, 75], air_bike: [48, 60] },
    { run_meters: 1200, erg: [80, 100], air_bike: [75, 90] },
    # Suspect: the Air Bike 90/150 breaks the ~80% female/male pattern and looks like a typo in
    # the source. Kept as published until confirmed.
    { run_meters: 1600, erg: [125, 150], air_bike: [90, 150] },
    { run_meters: 5000, erg: [320, 400], air_bike: [240, 300] },
    { run_meters: 10_000, erg: [640, 800], air_bike: [480, 600] }
  ].freeze

  SEX_INDEX = { 'female' => 0, 'male' => 1 }.freeze

  module_function

  # Meters (Integer) for the pair, or nil when the pair, sex or value is unsupported.
  # Run -> machine takes the run's meters: and returns machine meters.
  # Machine -> Run takes machine meters: or calories: and returns run meters.
  def convert(from:, to:, sex:, meters: nil, calories: nil)
    index = SEX_INDEX[sex.to_s]
    return if index.nil?

    if from == RUN && machine?(to)
      (meters * METERS_PER_400M_RUN[to][index] / RUN_BASIS_METERS.to_f).round if meters
    elsif to == RUN && machine?(from)
      machine_to_run(from, meters, calories, index)
    end
  end

  # Machine calories (Integer) for a run distance, from the next band up, or nil when the pair,
  # sex or distance is unsupported.
  def calories(from:, to:, sex:, meters:)
    index = SEX_INDEX[sex.to_s]
    return if index.nil? || meters.nil? || from != RUN || !machine?(to)

    CALORIE_BANDS.find { |band| band[:run_meters] >= meters }&.dig(calorie_column(to), index)
  end

  def machine_to_run(machine, meters, calories, index)
    return (meters * RUN_BASIS_METERS / METERS_PER_400M_RUN[machine][index].to_f).round if meters
    return if calories.nil?

    CALORIE_BANDS.find { |band| band[calorie_column(machine)][index] >= calories }&.fetch(:run_meters)
  end

  def machine?(name)
    METERS_PER_400M_RUN.key?(name)
  end

  def calorie_column(machine)
    machine == 'Air Bike' ? :air_bike : :erg
  end
end
