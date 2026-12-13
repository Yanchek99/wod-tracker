require 'test_helper'
require_relative '../../../script/agents/lib/agent_settings'

class AgentSettingsTest < ActiveSupport::TestCase
  TEMPLATE = { 'permissions' => { 'allow' => ['Bash(git status*)', 'Read', 'Edit', 'Write'],
                                  'deny' => ['Bash(gh pr merge*)', 'Edit(.claude/**)'] } }.freeze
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

  test "every role's shells use the agent ruby and its gemset, ahead of the login profile's" do
    AgentSettings::ROLES.each do |role|
      hook = render(role).dig('hooks', 'SessionStart', 0, 'hooks', 0)
      env_file = Tempfile.new('claude-env')
      system({ 'CLAUDE_ENV_FILE' => env_file.path }, '/bin/sh', '-c', hook['command'], exception: true)
      shell = %(PATH=/rvm/default/bin; . "#{env_file.path}"; echo "$PATH|$GEM_HOME|$GEM_PATH")

      assert_equal '/gems/4.0.9@wod-tracker/bin:/gems/4.0.9@global/bin:/rubies/4.0.9/bin:/rvm/default/bin|' \
                   '/gems/4.0.9@wod-tracker|/gems/4.0.9@wod-tracker:/gems/4.0.9@global',
                   IO.popen(['/bin/sh', '-c', shell], &:read).chomp, role
    end
  end

  test 'only the pm may launch or list claude sessions' do
    pm = render(:pm)['permissions']
    worker = render(:worker)['permissions']

    assert_includes pm['allow'], 'Bash(script/agents/launch *)'
    assert_not(worker['allow'].any? { |rule| rule.start_with?('Bash(claude', 'Bash(script/agents/launch') })
    assert_includes worker['deny'], 'Bash(claude *)'
    assert_includes worker['deny'], 'Bash(script/agents/launch *)'
  end

  test 'the pm launches agents only through the launch script' do
    assert_not_includes render(:pm)['permissions']['allow'], 'Bash(claude --bg *)'
    assert_includes render(:retro)['permissions']['deny'], 'Bash(script/agents/launch *)'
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

  test 'the pm cannot edit files' do
    allow = render(:pm)['permissions']['allow']

    assert_includes allow, 'Read'
    assert_not(allow.any? { |rule| rule.start_with?('Edit', 'Write') })
  end

  test 'the pm can run the metrics scripts' do
    allow = render(:pm)['permissions']['allow']

    assert_includes allow, 'Bash(script/agents/run_metrics *)'
    assert_includes allow, 'Bash(script/agents/tick_totals *)'
  end

  # Claude Code lets only a person approve writes to .claude/agents, so the
  # unattended retro edits AGENTS.md and proposes agent changes in an issue.
  test 'the retro role can edit AGENTS.md only' do
    permissions = render(:retro)['permissions']

    assert_includes permissions['allow'], 'Edit(AGENTS.md)'
    assert_not(permissions['allow'].any? { |rule| rule.start_with?('Edit(.claude') })
    assert_not_includes permissions['allow'], 'Edit'
    assert_includes permissions['deny'], 'Edit(.claude/**)'
    assert_includes permissions['deny'], 'Edit(//repo/script/agents/**)'
    assert_includes permissions['deny'], 'Edit(//repo/.claude/agents/**)'
    assert_not(permissions['allow'].any? { |rule| rule.start_with?('Bash(claude') })
    assert_includes permissions['deny'], 'Bash(claude *)'
    assert_includes permissions['allow'], 'Bash(script/agents/run_metrics *)'
  end

  test 'the retro role keeps bypass mode disabled' do
    assert_equal 'disable', render(:retro)['permissions']['disableBypassPermissionsMode']
  end

  test 'an unknown role raises' do
    assert_raises(ArgumentError) { render(:admin) }
  end

  test 'the template is not mutated' do
    render(:pm)

    assert_equal ['Bash(git status*)', 'Read', 'Edit', 'Write'], TEMPLATE['permissions']['allow']
  end

  private

  def render(role)
    AgentSettings.render(template: TEMPLATE, role: role, values: VALUES)
  end
end
