require 'test_helper'
require 'open3'
require 'tmpdir'

# Runs the real script against a stub gh that returns the issue's comments as
# the REST API does, where the App's comments are by `<slug>[bot]`.
class DesignApprovedTest < ActiveSupport::TestCase
  SCRIPT = File.expand_path('../../../script/agents/design_approved', __dir__)
  POST = { 'user' => { 'login' => 'wod-agents[bot]' }, 'created_at' => '2026-12-01T10:00:00Z',
           'body' => "<!-- agent-design-post -->\n## Design" }.freeze

  setup { @dir = Dir.mktmpdir }
  teardown { FileUtils.remove_entry(@dir) }

  test 'exits 0 when Matt approved the App design post' do
    assert_equal 0, run_with([POST, comment('Yanchek99', 'approved', '2026-12-01T11:00:00Z')])
  end

  test 'exits 2 on feedback' do
    assert_equal 2, run_with([POST, comment('Yanchek99', 'Make the button bigger', '2026-12-01T11:00:00Z')])
  end

  test 'ignores a design post by a user named like the App' do
    fake = POST.merge('user' => { 'login' => 'wod-agents' })
    assert_equal 1, run_with([fake, comment('Yanchek99', 'approved', '2026-12-01T11:00:00Z')])
  end

  test 'reads comments from every page' do
    assert_equal 0, run_with([POST], [comment('Yanchek99', 'approved', '2026-12-01T11:00:00Z')])
  end

  # Agent shells start with the user's default Ruby, which may be older than the app's.
  test 'design_approval parses on the system Ruby' do
    skip 'no /usr/bin/ruby' unless File.executable?('/usr/bin/ruby')
    out, status = Open3.capture2e('/usr/bin/ruby', '-c', File.expand_path('../../../script/agents/lib/design_approval.rb', __dir__))
    assert status.success?, out
  end

  private

  def comment(login, body, at)
    { 'user' => { 'login' => login }, 'created_at' => at, 'body' => body }
  end

  def run_with(*pages)
    File.write(File.join(@dir, 'pages.json'), JSON.generate(pages))
    File.write(File.join(@dir, 'gh'), %(#!/bin/bash\n[[ "$*" == *"--slurp"* ]] && cat "#{@dir}/pages.json"\n))
    File.chmod(0o755, File.join(@dir, 'gh'))
    env = { 'PATH' => "#{@dir}:#{RbConfig::CONFIG['bindir']}:/usr/bin:/bin", 'GITHUB_APP_SLUG' => 'wod-agents' }
    _out, status = Open3.capture2e(env, SCRIPT, '2070')
    status.exitstatus
  end
end
