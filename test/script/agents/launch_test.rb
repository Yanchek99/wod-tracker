require 'test_helper'
require 'open3'
require 'tmpdir'

# The PM starts agents only through script/agents/launch: Claude Code refuses
# commands that expand the pipeline's own variables, and a fixed-argument
# script keeps the PM from launching anything else.
class LaunchTest < ActiveSupport::TestCase
  LAUNCH = Rails.root.join('script/agents/launch').to_s

  setup do
    @dir = Dir.mktmpdir
    File.write(File.join(@dir, 'claude'), "#!/bin/bash\nprintf '%s\\n' \"$@\" > \"#{@dir}/args\"\n")
    File.chmod(0o755, File.join(@dir, 'claude'))
  end

  teardown { FileUtils.rm_rf(@dir) }

  test 'knowledge runs in the issue worktree with its own settings' do
    assert_launched %w[knowledge 12],
                    ['--bg', '--name', 'know-12', '--worktree', 'agent-12', '--agent', 'knowledge',
                     '--setting-sources', 'user,project', '--permission-mode', 'dontAsk',
                     '--settings', '/s/knowledge.json', 'Write domain notes for issue #12']
  end

  test 'the skeptic runs in the issue worktree with worker settings' do
    assert_launched %w[skeptic 12],
                    ['--bg', '--name', 'skep-12', '--worktree', 'agent-12', '--agent', 'skeptic',
                     '--setting-sources', 'user,project', '--permission-mode', 'dontAsk',
                     '--settings', '/s/worker.json', 'Challenge the spec for issue #12']
  end

  test 'designer and developer get their prompts' do
    assert_equal 'Design issue #12', launch('designer', '12').last
    assert_equal 'Build issue #12', launch('developer', '12').last
    assert_includes launch('developer', '12'), '/s/worker.json'
  end

  test 'a developer relaunched for a PR addresses its review' do
    assert_equal 'Address review on PR #34 for issue #12', launch('developer', '12', '34').last
  end

  test 'the tester needs the PR and Playwright' do
    args = launch('tester', '12', '34')

    assert_equal 'Test PR #34 for issue #12', args.last
    assert_includes args, '/s/tester.json'
    assert_equal 3, run_launch(%w[tester 12 34], qa_ready: '0').last.exitstatus
  end

  test 'the reviewer runs without a worktree' do
    args = launch('reviewer', '12', '34')

    assert_equal 'Review PR #34', args.last
    assert_includes args, 'review-12'
    assert_not_includes args, '--worktree'
  end

  test 'a re-review covers only the commits after the last reviewed one' do
    args = launch('reviewer', '12', '34', 'a1b2c3d')

    assert_equal 'Re-review PR #34 after commit a1b2c3d', args.last
    assert_not_includes args, '--worktree'
  end

  test 'anything else is refused' do
    [%w[pm 12], %w[knowledge abc], %w[knowledge 12/../x], %w[knowledge 12 34], %w[skeptic 12 34], %w[tester 12],
     %w[reviewer 12], %w[developer 12 34 56], %w[developer 12 x], %w[reviewer 12 34 a1b2;rm],
     %w[reviewer 12 34 xyz1234], %w[tester 12 34 a1b2c3d], []].each do |args|
      assert_not run_launch(args).last.success?, args.inspect
      assert_not File.exist?(File.join(@dir, 'args')), args.inspect
    end
  end

  private

  def launch(*args)
    _out, err, status = run_launch(args)

    assert status.success?, err
    File.readlines(File.join(@dir, 'args'), chomp: true)
  end

  def assert_launched(args, expected)
    assert_equal expected, launch(*args)
  end

  def run_launch(args, qa_ready: '1')
    env = { 'PATH' => "#{@dir}:/usr/bin:/bin", 'WOD_AGENTS_QA_READY' => qa_ready,
            'WOD_AGENTS_KNOWLEDGE_SETTINGS' => '/s/knowledge.json', 'WOD_AGENTS_DESIGNER_SETTINGS' => '/s/designer.json',
            'WOD_AGENTS_WORKER_SETTINGS' => '/s/worker.json', 'WOD_AGENTS_TESTER_SETTINGS' => '/s/tester.json' }
    Open3.capture3(env, LAUNCH, *args)
  end
end
