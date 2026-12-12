require 'test_helper'
require_relative '../../config/worktree_database'

class WorktreeDatabaseTest < ActiveSupport::TestCase
  test 'the main checkout keeps the base name' do
    assert_equal 'wodtracker_test', WorktreeDatabase.name('wodtracker_test', '/x/wod-tracker')
  end

  test 'a non-agent worktree keeps the base name' do
    assert_equal 'wodtracker_test', WorktreeDatabase.name('wodtracker_test', '/x/.claude/worktrees/time-kind-type-durations-114a70')
  end

  test 'an agent worktree gets its own name' do
    assert_equal 'wodtracker_test_agent_dev_12_log_form',
                 WorktreeDatabase.name('wodtracker_test', '/x/.claude/worktrees/agent-dev-12-log-form')
  end

  test 'long names are truncated to 63 characters and stay unique' do
    root = '/x/.claude/worktrees/agent-dev-12-a-very-long-slug-describing-the-change-in-detail'
    first = WorktreeDatabase.name('wodtracker_development', "#{root}-one")
    second = WorktreeDatabase.name('wodtracker_development', "#{root}-two")

    assert_operator first.length, :<=, 63
    assert_operator second.length, :<=, 63
    assert_not_equal first, second
    assert_match(/\A[a-z0-9_]+\z/, first)
  end
end
