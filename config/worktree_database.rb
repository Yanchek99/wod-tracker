require 'digest'

# Agent worktrees (.claude/worktrees/agent-*) each get their own development and
# test databases, so agents running at once never share data. The main checkout
# and Matt's own worktrees keep the base names.
module WorktreeDatabase
  AGENT_WORKTREE = %r{/\.claude/worktrees/(agent-[^/]+)}
  MAX_LENGTH = 63 # PostgreSQL's identifier limit

  def self.name(base, root)
    worktree = root.to_s[AGENT_WORKTREE, 1]
    return base unless worktree

    full = "#{base}_#{worktree.downcase.gsub(/[^a-z0-9_]/, '_')}"
    return full if full.length <= MAX_LENGTH

    "#{full[0, MAX_LENGTH - 7]}_#{Digest::SHA256.hexdigest(worktree)[0, 6]}"
  end
end
