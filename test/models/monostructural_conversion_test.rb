require 'test_helper'

class MonostructuralConversionTest < ActiveSupport::TestCase
  def convert(...)
    MonostructuralConversion.convert(...)
  end

  def calories(...)
    MonostructuralConversion.calories(...)
  end

  test 'run meters convert to machine meters for both sexes' do
    { 'Row' => [400, 500], 'Ski Erg' => [400, 500], 'Bike Erg' => [800, 1000], 'Air Bike' => [900, 1250] }
      .each do |machine, (female, male)|
        assert_equal female, convert(from: 'Run', to: machine, meters: 400, sex: :female), machine
        assert_equal male, convert(from: 'Run', to: machine, meters: 400, sex: :male), machine
      end

    assert_equal 2000, convert(from: 'Run', to: 'Bike Erg', meters: 800, sex: :male)
    assert_equal 500, convert(from: 'Run', to: 'Row', meters: 400, sex: 'male')
  end

  test 'run meters convert to calories for both sexes' do
    { 'Row' => [32, 40], 'Ski Erg' => [32, 40], 'Bike Erg' => [32, 40], 'Air Bike' => [24, 32] }
      .each do |machine, (female, male)|
        assert_equal female, calories(from: 'Run', to: machine, meters: 400, sex: :female), machine
        assert_equal male, calories(from: 'Run', to: machine, meters: 400, sex: :male), machine
      end

    assert_equal 90, calories(from: 'Run', to: 'Air Bike', meters: 1600, sex: :female)
    assert_equal 150, calories(from: 'Run', to: 'Air Bike', meters: 1600, sex: :male)
  end

  test 'distance between bands uses the next band up' do
    assert_equal 40, calories(from: 'Run', to: 'Row', meters: 300, sex: :male)
  end

  test 'distance beyond the chart returns nil' do
    assert_nil calories(from: 'Run', to: 'Row', meters: 12_000, sex: :male)
  end

  test 'machine meters convert back to run meters' do
    assert_equal 400, convert(from: 'Bike Erg', to: 'Run', meters: 1000, sex: :male)
    assert_equal 400, convert(from: 'Air Bike', to: 'Run', meters: 900, sex: :female)
  end

  test 'machine calories convert back to run meters' do
    assert_equal 400, convert(from: 'Row', to: 'Run', calories: 40, sex: :male)
    assert_equal 400, convert(from: 'Air Bike', to: 'Run', calories: 30, sex: :male)
  end

  test 'unsupported pairs return nil' do
    assert_nil convert(from: 'Run', to: 'Burpee', meters: 400, sex: :male)
    assert_nil convert(from: 'Row', to: 'Bike Erg', meters: 400, sex: :male)
    assert_nil convert(from: 'Run', to: 'Run', meters: 400, sex: :male)
    assert_nil calories(from: 'Row', to: 'Run', meters: 500, sex: :male)
  end

  test 'nil value returns nil' do
    assert_nil convert(from: 'Run', to: 'Row', meters: nil, sex: :male)
    assert_nil calories(from: 'Run', to: 'Row', meters: nil, sex: :male)
  end
end
