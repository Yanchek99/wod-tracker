require 'test_helper'
require_relative '../../../script/agents/lib/retro_schedule'

class RetroScheduleTest < ActiveSupport::TestCase
  test 'due when never run' do
    assert RetroSchedule.due?(now: local('2026-12-16T10:00'), last_run: nil)
  end

  test 'not due after this weeks run' do
    assert_not RetroSchedule.due?(now: local('2026-12-16T10:00'), last_run: local('2026-12-14T06:30'))
  end

  test 'due on the first tick after monday six' do
    assert RetroSchedule.due?(now: local('2026-12-14T06:05'), last_run: local('2026-12-07T06:10'))
  end

  test 'not due on monday before six' do
    assert_not RetroSchedule.due?(now: local('2026-12-14T05:50'), last_run: local('2026-12-07T06:10'))
  end

  test 'due on tuesday when monday was missed' do
    assert RetroSchedule.due?(now: local('2026-12-15T09:00'), last_run: local('2026-12-07T06:10'))
  end

  test 'not due again within a day of a failed attempt' do
    assert_not RetroSchedule.due?(now: local('2026-12-14T09:00'), last_run: local('2026-12-07T06:10'),
                                  last_attempt: local('2026-12-14T06:05'))
  end

  test 'due again a day after a failed attempt' do
    assert RetroSchedule.due?(now: local('2026-12-15T06:10'), last_run: local('2026-12-07T06:10'),
                              last_attempt: local('2026-12-14T06:05'))
  end

  private

  def local(stamp)
    Time.iso8601("#{stamp}:00-08:00")
  end
end
