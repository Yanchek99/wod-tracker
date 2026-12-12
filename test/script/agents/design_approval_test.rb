require 'test_helper'
require_relative '../../../script/agents/lib/design_approval'

class DesignApprovalTest < ActiveSupport::TestCase
  MARKER = '<!-- agent-design-post -->'.freeze
  APP = 'app/wod-agents'.freeze

  test 'approved by Matt after the latest design post' do
    assert approved?([design_post('2026-12-01T10:00:00Z'), comment('Yanchek99', 'approved', '2026-12-01T11:00:00Z')])
  end

  test 'ignores approved from the bot' do
    assert_not approved?([design_post('2026-12-01T10:00:00Z'), comment(APP, 'approved', '2026-12-01T11:00:00Z')])
  end

  test 'ignores approved from another user' do
    assert_not approved?([design_post('2026-12-01T10:00:00Z'), comment('someone', 'approved', '2026-12-01T11:00:00Z')])
  end

  test 'an approval before a newer design post is stale' do
    comments = [design_post('2026-12-01T10:00:00Z'), comment('Yanchek99', 'approved', '2026-12-01T11:00:00Z'),
                design_post('2026-12-01T12:00:00Z')]

    assert_not approved?(comments)
  end

  test 'approved must be the first word' do
    post = design_post('2026-12-01T10:00:00Z')

    assert_not approved?([post, comment('Yanchek99', 'not approved yet', '2026-12-01T11:00:00Z')])
    assert approved?([post, comment('Yanchek99', 'Approved, ship it', '2026-12-01T11:00:00Z')])
  end

  test 'no design post means not approved' do
    assert_not approved?([comment('Yanchek99', 'approved', '2026-12-01T11:00:00Z')])
  end

  test 'a design post from anyone but the app is ignored' do
    fake = comment('someone', "#{MARKER}\nMy own design.", '2026-12-01T12:00:00Z')

    assert approved?([design_post('2026-12-01T10:00:00Z'), comment('Yanchek99', 'approved', '2026-12-01T11:00:00Z'), fake])
    assert_not approved?([fake, comment('Yanchek99', 'approved', '2026-12-01T13:00:00Z')])
  end

  test 'status is none without a design post' do
    assert_equal :none, status([comment('Yanchek99', 'approved', '2026-12-01T11:00:00Z')])
  end

  test 'status is waiting until Matt comments after the post' do
    assert_equal :waiting, status([design_post('2026-12-01T10:00:00Z')])
  end

  test 'status is feedback when Matt comments without approving' do
    assert_equal :feedback, status([design_post('2026-12-01T10:00:00Z'), comment('Yanchek99', 'Make the button bigger', '2026-12-01T11:00:00Z')])
  end

  test 'approval then feedback is feedback' do
    comments = [design_post('2026-12-01T10:00:00Z'), comment('Yanchek99', 'approved', '2026-12-01T11:00:00Z'),
                comment('Yanchek99', 'Actually, use the secondary color', '2026-12-01T12:00:00Z')]

    assert_equal :feedback, status(comments)
    assert_not approved?(comments)
  end

  test 'feedback then approval is approved' do
    comments = [design_post('2026-12-01T10:00:00Z'), comment('Yanchek99', 'Make it bigger', '2026-12-01T11:00:00Z'),
                comment('Yanchek99', 'approved', '2026-12-01T12:00:00Z')]

    assert_equal :approved, status(comments)
  end

  test 'other users comments never count as feedback' do
    assert_equal :waiting, status([design_post('2026-12-01T10:00:00Z'), comment('someone', 'Looks wrong', '2026-12-01T11:00:00Z')])
  end

  private

  def status(comments)
    DesignApproval.status(comments: comments, designer_login: APP)
  end

  def approved?(comments)
    DesignApproval.approved?(comments: comments, designer_login: APP)
  end

  def design_post(at)
    comment(APP, "#{MARKER}\nUpdated the log form design.", at)
  end

  def comment(login, body, at)
    { 'author' => { 'login' => login }, 'body' => body, 'createdAt' => at }
  end
end
