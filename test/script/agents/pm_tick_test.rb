require 'test_helper'
require 'open3'
require 'tmpdir'

# Runs pm_tick against stub gh, git and claude commands in a throwaway HOME,
# to check when it starts the PM's model call. Runs start from /, as launchd's do.
class PmTickTest < ActiveSupport::TestCase
  PM_TICK = Rails.root.join('script/agents/pm_tick').to_s

  setup do
    @home = Dir.mktmpdir
    @state = File.join(@home, '.cache/wod-tracker-agents')
    @bin = File.join(@home, '.local/bin')
    FileUtils.mkdir_p([@state, @bin, File.join(@home, '.config/wod-tracker-agents')])
    File.write(File.join(@home, '.config/wod-tracker-agents/env'),
               "GITHUB_APP_ID=1\nGITHUB_APP_INSTALLATION_ID=2\nGITHUB_APP_SLUG=bot\nGITHUB_APP_BOT_USER_ID=3\n" \
               "GITHUB_APP_PRIVATE_KEY_PATH=#{@home}/key.pem\n")
    File.write(File.join(@home, 'key.pem'), 'unused: the cached token below is still valid')
    File.write(File.join(@state, 'token.json'), { token: 'stub', expires_at: '2999-01-01T00:00:00Z' }.to_json)
    stub_commands
  end

  teardown { FileUtils.rm_rf(@home) }

  test 'an empty board skips the model call' do
    retro_done
    run_tick(board: 0)

    assert_empty claude_runs
    assert_includes log, 'skip: nothing to do'
  end

  test 'a board with work runs a tick' do
    retro_done
    run_tick(board: 1)

    assert_equal ["Run one tick. The App's slug is bot."], claude_runs
  end

  test 'the weekly retrospective runs even on an empty board, with its values in the prompt' do
    File.write(File.join(@state, 'last-retro'), '2026-01-05T06:00:00Z')
    run_tick(board: 0)

    assert_equal ["Run the weekly retrospective. The App's slug is bot. Count feedback posted since " \
                  "2026-01-05T06:00:00Z. The tick totals are in #{@state}."], claude_runs
  end

  private

  def stub_commands
    stub('gh', <<~SH)
      # Like the real gh: without --repo, it needs to run inside a git checkout.
      [[ -e .git ]] || { echo 'not a git repository' >&2; exit 1; }
      case "$*" in
        *agent:paused*) echo 0 ;;
        *"issue list"*) echo "${STUB_BOARD_COUNT:-0}" ;;
      esac
    SH
    stub('git', 'exit 0')
    stub('claude', <<~SH)
      [[ "$1" == mcp ]] && exit 0
      echo "${@: -1}" >> "#{@home}/claude-runs"
      echo '{}'
    SH
  end

  def stub(name, body)
    path = File.join(@bin, name)
    File.write(path, "#!/bin/bash\n#{body}")
    File.chmod(0o755, path)
  end

  def retro_done
    File.write(File.join(@state, 'last-retro'), Time.now.utc.iso8601)
  end

  def run_tick(board:)
    env = { 'HOME' => @home, 'AGENT_RUBY' => RbConfig.ruby, 'STUB_BOARD_COUNT' => board.to_s }
    _out, err, status = Open3.capture3(env, PM_TICK, chdir: '/')

    assert status.success?, err
  end

  def claude_runs
    path = File.join(@home, 'claude-runs')
    File.exist?(path) ? File.readlines(path, chomp: true) : []
  end

  def log
    File.read(File.join(@home, 'Library/Logs/wod-tracker-agents/pm.log'))
  end
end
