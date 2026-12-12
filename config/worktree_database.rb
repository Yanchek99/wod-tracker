# Each issue's agent worktree (.claude/worktrees/agent-N) gets its own development
# and test databases, so agents working on different issues at once never share
# data. The main checkout and Matt's own worktrees keep the base names.
module WorktreeDatabase
  AGENT_WORKTREE = %r{/\.claude/worktrees/agent-(\d+)(?:/|\z)}

  def self.name(base, root)
    issue = root.to_s[AGENT_WORKTREE, 1]
    issue ? "#{base}_#{issue}" : base
  end
end
