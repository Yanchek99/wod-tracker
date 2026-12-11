require 'test_helper'
require_relative '../../../script/agents/lib/agent_settings'

class AgentSettingsTest < ActiveSupport::TestCase
  TEMPLATE = { 'permissions' => { 'allow' => ['Bash(git status*)'], 'deny' => ['Bash(gh pr merge*)'] } }.freeze
  VALUES = AgentSettings::Values.new(agents_bin: '/repo/script/agents/bin', path: '/repo/script/agents/bin:/usr/bin',
                                     ruby: '/rubies/4.0.9/bin/ruby', slug: 'wod-agents', bot_user_id: '42')

  test 'git uses only the shim for github credentials, clearing inherited helpers' do
    env = render(:worker)['env']

    assert_equal '2', env['GIT_CONFIG_COUNT']
    assert_equal ['credential.https://github.com.helper'] * 2, [env['GIT_CONFIG_KEY_0'], env['GIT_CONFIG_KEY_1']]
    assert_equal '', env['GIT_CONFIG_VALUE_0']
    assert_equal '!/repo/script/agents/bin/gh auth git-credential', env['GIT_CONFIG_VALUE_1']
  end

  test 'commits are authored by the app bot' do
    env = render(:worker)['env']

    assert_equal 'wod-agents[bot]', env['GIT_AUTHOR_NAME']
    assert_equal '42+wod-agents[bot]@users.noreply.github.com', env['GIT_COMMITTER_EMAIL']
  end

  test 'only the pm may launch or list claude sessions' do
    pm = render(:pm)['permissions']
    worker = render(:worker)['permissions']

    assert_includes pm['allow'], 'Bash(claude --bg *)'
    assert_not(worker['allow'].any? { |rule| rule.start_with?('Bash(claude') })
    assert_includes worker['deny'], 'Bash(claude *)'
  end

  test 'bypass permissions mode is disabled for every role' do
    assert_equal 'disable', render(:pm)['permissions']['disableBypassPermissionsMode']
    assert_equal 'disable', render(:worker)['permissions']['disableBypassPermissionsMode']
  end

  test 'values with shell or sed metacharacters are kept literally' do
    env = AgentSettings.render(template: TEMPLATE, role: :worker, values: VALUES.with(agents_bin: '/a&b#c/bin'))['env']

    assert_equal '!/a&b#c/bin/gh auth git-credential', env['GIT_CONFIG_VALUE_1']
  end

  test 'the main checkout pipeline files are protected by absolute path' do
    deny = render(:worker)['permissions']['deny']

    assert_includes deny, 'Edit(//repo/script/agents/**)'
    assert_includes deny, 'Edit(//repo/.claude/agents/**)'
  end

  test 'the template is not mutated' do
    render(:pm)

    assert_equal ['Bash(git status*)'], TEMPLATE['permissions']['allow']
  end

  private

  def render(role)
    AgentSettings.render(template: TEMPLATE, role: role, values: VALUES)
  end
end
