require 'test_helper'
require_relative '../../../script/agents/lib/design_approval'

class DesignApprovalTest < ActiveSupport::TestCase
  MARKER = '<!-- agent-design-post -->'.freeze

  test 'approved by Matt after the latest design post' do
    assert DesignApproval.approved?(comments: [design_post('2026-12-01T10:00:00Z'), comment('Yanchek99', 'approved', '2026-12-01T11:00:00Z')])
  end

  test 'ignores approved from the bot' do
    assert_not DesignApproval.approved?(comments: [design_post('2026-12-01T10:00:00Z'), comment('wod-agents[bot]', 'approved', '2026-12-01T11:00:00Z')])
  end

  test 'ignores approved from another user' do
    assert_not DesignApproval.approved?(comments: [design_post('2026-12-01T10:00:00Z'), comment('someone', 'approved', '2026-12-01T11:00:00Z')])
  end

  test 'an approval before a newer design post is stale' do
    comments = [design_post('2026-12-01T10:00:00Z'), comment('Yanchek99', 'approved', '2026-12-01T11:00:00Z'),
                design_post('2026-12-01T12:00:00Z')]

    assert_not DesignApproval.approved?(comments: comments)
  end

  test 'approved must be the first word' do
    post = design_post('2026-12-01T10:00:00Z')

    assert_not DesignApproval.approved?(comments: [post, comment('Yanchek99', 'not approved yet', '2026-12-01T11:00:00Z')])
    assert DesignApproval.approved?(comments: [post, comment('Yanchek99', 'Approved, ship it', '2026-12-01T11:00:00Z')])
  end

  test 'no design post means not approved' do
    assert_not DesignApproval.approved?(comments: [comment('Yanchek99', 'approved', '2026-12-01T11:00:00Z')])
  end

  private

  def design_post(at)
    comment('wod-agents[bot]', "#{MARKER}\nUpdated the log form design.", at)
  end

  def comment(login, body, at)
    { 'author' => { 'login' => login }, 'body' => body, 'createdAt' => at }
  end
end
