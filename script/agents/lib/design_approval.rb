require 'time'

# Decides whether Matt has approved an issue's current design, from the issue's
# comments as `gh issue view N --json comments` returns them. Deterministic on
# purpose: the PM must never judge approval itself (spec #2065).
module DesignApproval
  APPROVED = /\A\s*approved\b/i

  # designer_login is the App as gh reports it (`app/<slug>`): a design post by anyone
  # else is ignored, so a third party can't post a design for Matt to approve.
  def self.approved?(comments:, designer_login:, approver: 'Yanchek99', designer_marker: '<!-- agent-design-post -->')
    sorted = comments.sort_by { |c| Time.iso8601(c['createdAt']) }
    latest_post = sorted.rindex { |c| c.dig('author', 'login') == designer_login && c['body'].to_s.include?(designer_marker) }
    return false unless latest_post

    sorted.drop(latest_post + 1).any? { |c| c.dig('author', 'login') == approver && c['body'].to_s.match?(APPROVED) }
  end
end
