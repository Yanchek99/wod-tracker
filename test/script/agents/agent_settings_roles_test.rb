require 'test_helper'
require_relative '../../../script/agents/lib/agent_settings'

class AgentSettingsRolesTest < ActiveSupport::TestCase
  TEMPLATE = { 'permissions' => { 'allow' => ['Bash(git status*)', 'Read', 'Edit', 'Write'],
                                  'deny' => ['Bash(gh pr merge*)', 'Edit(.claude/**)'] } }.freeze
  VALUES = AgentSettings::Values.new(agents_bin: '/repo/script/agents/bin', path: '/repo/script/agents/bin:/usr/bin',
                                     ruby: '/rubies/4.0.9/bin/ruby', slug: 'wod-agents', bot_user_id: '42',
                                     figcraft_dir: '/fc')

  test 'the designer can use figcraft and back up the design file' do
    allow = render(:designer)['permissions']['allow']

    assert_includes allow, 'mcp__figcraft'
    assert_includes allow, 'Bash(cp /fc/wod-tracker-new-look.figcraft /fc/Archive/wod-tracker-before-issue-*)'
    assert_includes allow, 'Bash(cp /fc/exports/* *)'
    assert_includes allow, 'Bash(git push -u origin design/*)'
  end

  test 'the tester can use playwright and the qa server' do
    allow = render(:tester)['permissions']['allow']

    assert_includes allow, 'mcp__playwright'
    assert_includes allow, 'Bash(script/agents/qa_server *)'
    assert_includes allow, 'Bash(cp /tmp/wod-tracker-playwright/* *)'
    assert_includes allow, 'Bash(git push -u origin qa/*)'
  end

  test 'the designer and tester can create the screenshots folder' do
    %i[designer tester].each do |role|
      assert_includes render(role)['permissions']['allow'], 'Bash(mkdir -p screenshots)', role
    end
  end

  test 'the knowledge agent can run pdftotext' do
    assert_includes render(:knowledge)['permissions']['allow'], 'Bash(pdftotext *)'
  end

  test 'only the designer gets figcraft' do
    %i[pm retro worker tester knowledge].each do |role|
      assert_includes render(role)['permissions']['deny'], 'mcp__figcraft', "#{role} should deny figcraft"
    end
    assert_not_includes render(:designer)['permissions']['deny'], 'mcp__figcraft'
  end

  test 'only the tester gets playwright' do
    %i[pm retro worker designer knowledge].each do |role|
      assert_includes render(role)['permissions']['deny'], 'mcp__playwright', "#{role} should deny playwright"
    end
    assert_not_includes render(:tester)['permissions']['deny'], 'mcp__playwright'
  end

  test 'the new roles cannot run claude' do
    %i[designer tester knowledge].each do |role|
      permissions = render(role)['permissions']

      assert_includes permissions['deny'], 'Bash(claude *)'
      assert_not(permissions['allow'].any? { |rule| rule.start_with?('Bash(claude') })
    end
  end

  private

  def render(role)
    AgentSettings.render(template: TEMPLATE, role: role, values: VALUES)
  end
end
