require 'time'

# Decides where Matt stands on an issue's current design, from the issue's
# comments as `gh issue view N --json comments` returns them. Deterministic on
# purpose: the PM must never judge approval itself (spec #2065).
module DesignApproval
  APPROVED = /\A\s*approved\b/i
  MARKER = '<!-- agent-design-post -->'.freeze

  # :none     - no design post by the App yet
  # :waiting  - Matt hasn't commented since the latest design post
  # :approved - Matt's latest comment since the post starts with "approved"
  # :feedback - Matt's latest comment since the post asks for something else
  # designer_login is the App as gh reports it (`app/<slug>`): a design post by anyone
  # else is ignored, so a third party can't post a design for Matt to approve.
  def self.status(comments:, designer_login:, approver: 'Yanchek99', designer_marker: MARKER)
    sorted = comments.sort_by { |c| Time.iso8601(c['createdAt']) }
    latest_post = sorted.rindex { |c| c.dig('author', 'login') == designer_login && c['body'].to_s.include?(designer_marker) }
    return :none unless latest_post

    latest_reply = sorted.drop(latest_post + 1).reverse.find { |c| c.dig('author', 'login') == approver }
    return :waiting unless latest_reply

    latest_reply['body'].to_s.match?(APPROVED) ? :approved : :feedback
  end

  def self.approved?(**)
    status(**) == :approved
  end
end
