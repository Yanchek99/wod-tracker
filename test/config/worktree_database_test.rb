require 'test_helper'
require_relative '../../config/worktree_database'

class WorktreeDatabaseTest < ActiveSupport::TestCase
  test 'the main checkout keeps the base name' do
    assert_equal 'wodtracker_test', WorktreeDatabase.name('wodtracker_test', '/x/wod-tracker')
  end

  test 'a non-agent worktree keeps the base name' do
    assert_equal 'wodtracker_test', WorktreeDatabase.name('wodtracker_test', '/x/.claude/worktrees/time-kind-type-durations-114a70')
  end

  test "an issue's agent worktree gets the issue number" do
    assert_equal 'wodtracker_test_2065', WorktreeDatabase.name('wodtracker_test', '/x/.claude/worktrees/agent-2065')
  end

  test 'a subfolder of an agent worktree gets the same name' do
    assert_equal 'wodtracker_development_12',
                 WorktreeDatabase.name('wodtracker_development', '/x/.claude/worktrees/agent-12/test')
  end

  test 'other agent-prefixed names keep the base name' do
    assert_equal 'wodtracker_test', WorktreeDatabase.name('wodtracker_test', '/x/.claude/worktrees/agent-dev-12-log-form')
    assert_equal 'wodtracker_test', WorktreeDatabase.name('wodtracker_test', '/x/.claude/worktrees/agent-12x')
  end
end
