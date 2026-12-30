require 'test_helper'
require_relative '../../config/worktree_database'

class WorktreeDatabaseTest < ActiveSupport::TestCase
  WORKTREES = '/x/.claude/worktrees'.freeze

  test 'the main checkout keeps the base names' do
    assert_equal 'wodtracker_development', WorktreeDatabase.development('/x/wod-tracker')
    assert_equal 'wodtracker_test', WorktreeDatabase.test('/x/wod-tracker')
  end

  test 'a non-agent worktree gets its own test database and shares development' do
    root = "#{WORKTREES}/time-kind-type-durations-114a70"

    assert_equal 'wodtracker_development', WorktreeDatabase.development(root)
    assert_equal 'wodtracker_test_time_kind_type_durations_114a70', WorktreeDatabase.test(root)
  end

  test "an issue's agent worktree gets the issue number for both" do
    assert_equal 'wodtracker_development_2065', WorktreeDatabase.development("#{WORKTREES}/agent-2065")
    assert_equal 'wodtracker_test_2065', WorktreeDatabase.test("#{WORKTREES}/agent-2065")
  end

  test 'a subfolder of a worktree gets the same names' do
    assert_equal 'wodtracker_development_12', WorktreeDatabase.development("#{WORKTREES}/agent-12/test")
    assert_equal 'wodtracker_test_log_form', WorktreeDatabase.test("#{WORKTREES}/log-form/test")
  end

  test 'other agent-prefixed names are not treated as an issue' do
    assert_equal 'wodtracker_development', WorktreeDatabase.development("#{WORKTREES}/agent-12x")
    assert_equal 'wodtracker_test_agent_12x', WorktreeDatabase.test("#{WORKTREES}/agent-12x")
  end

  test 'long names are cut to what PostgreSQL stores' do
    assert_equal 63, WorktreeDatabase.test("#{WORKTREES}/#{'a' * 80}").length
  end

  test 'orphans are only the databases whose worktree is gone' do
    databases = %w[gather_test_1 postgres wodtracker_development wodtracker_development_12 wodtracker_development_13
                   wodtracker_test wodtracker_test_12 wodtracker_test_13 wodtracker_test_log_form wodtracker_test_old_form]
    roots = ['/x/wod-tracker', "#{WORKTREES}/agent-12", "#{WORKTREES}/log-form"]

    assert_equal %w[wodtracker_development_13 wodtracker_test_13 wodtracker_test_old_form], WorktreeDatabase.orphans(databases, roots)
  end
end
