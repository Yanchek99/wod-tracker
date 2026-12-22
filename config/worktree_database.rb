# Every worktree in .claude/worktrees gets its own test database, so test runs in different
# worktrees never overwrite each other. Each issue's agent worktree (agent-N) gets its own
# development database too; Matt's own worktrees share the main checkout's development data.
module WorktreeDatabase
  AGENT_WORKTREE = %r{/\.claude/worktrees/agent-(\d+)(?:/|\z)}
  WORKTREE = %r{/\.claude/worktrees/([^/]+)}
  MAX_LENGTH = 63 # PostgreSQL cuts off longer names

  def self.development(root)
    with_suffix('wodtracker_development', root.to_s[AGENT_WORKTREE, 1])
  end

  def self.test(root)
    with_suffix('wodtracker_test', root.to_s[AGENT_WORKTREE, 1] || root.to_s[WORKTREE, 1])
  end

  # Databases named after a worktree that is not in roots any more.
  def self.orphans(databases, roots)
    databases.grep(/\Awodtracker_(?:development|test)_/) - roots.flat_map { |root| [development(root), test(root)] }
  end

  def self.with_suffix(base, suffix)
    suffix ? "#{base}_#{suffix.downcase.gsub(/[^a-z0-9]+/, '_')}"[0, MAX_LENGTH] : base
  end
  private_class_method :with_suffix
end
