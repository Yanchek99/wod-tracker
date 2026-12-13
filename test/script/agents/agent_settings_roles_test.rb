require 'test_helper'
require_relative '../../../script/agents/lib/agent_settings'

class AgentSettingsRolesTest < ActiveSupport::TestCase
  TEMPLATE = { 'permissions' => { 'allow' => ['Bash(git status*)', 'Read', 'Edit', 'Write'],
                                  'deny' => ['Bash(gh pr merge*)', 'Edit(.claude/**)'] } }.freeze
  VALUES = AgentSettings::Values.new(agents_bin: '/repo/script/agents/bin', path: '/repo/script/agents/bin:/usr/bin',
                                     ruby: '/rubies/4.0.9/bin/ruby', slug: 'wod-agents', bot_user_id: '42')

  test 'the designer can use figcraft and back up the design file' do
    allow = render(:designer)['permissions']['allow']

    assert_includes allow, 'mcp__figcraft'
    assert_includes allow, 'Bash(script/agents/backup_design *)'
    assert_includes allow, 'Bash(script/agents/copy_screenshots design *)'
    assert_includes allow, 'Bash(git push -u origin design/*)'
  end

  test 'the tester can use playwright and the qa server' do
    allow = render(:tester)['permissions']['allow']

    assert_includes allow, 'mcp__playwright'
    assert_includes allow, 'Bash(script/agents/qa_server *)'
    assert_includes allow, 'Bash(script/agents/copy_screenshots qa)'
    assert_includes allow, 'Bash(script/agents/clear_qa_output)'
  end

  test 'the knowledge agent can extract the guides' do
    assert_includes render(:knowledge)['permissions']['allow'], 'Bash(script/agents/extract_guide *)'
  end

  test 'no role can copy, make folders or run pdftotext directly' do
    AgentSettings::ROLES.each do |role|
      loose = render(role)['permissions']['allow'].grep(/\ABash\((cp|mkdir|pdftotext) /)

      assert_empty loose, role
    end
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
