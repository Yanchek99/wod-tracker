require 'json'
require 'shellwords'

# Renders the runtime settings file for an unattended agent run from the
# committed allowlist (script/agents/settings.json). Three roles:
#   pm     - the PM tick: launches and lists background sessions, edits no files
#   retro  - the PM's weekly retrospective: metrics and AGENTS.md edits, no session launches. Claude Code
#            lets only a person approve writes to .claude/agents, so agent changes are proposed in issues.
#   worker - reviewer sessions, which may not run claude at all
#   developer, designer, tester, knowledge - worker plus each agent's own tools: only the
#            developer gets git rm and gh pr edit, only the designer gets FigCraft and only
#            the tester gets Playwright
# Built in Ruby rather than sed so paths and slugs are never re-parsed.
module AgentSettings
  ROLES = %i[pm retro worker developer designer tester knowledge].freeze
  WORKER_ROLES = %i[worker developer designer tester knowledge].freeze
  LAUNCH_ALLOW = ['Bash(script/agents/launch *)', 'Bash(claude agents --json*)', 'Bash(claude logs *)'].freeze
  METRICS_ALLOW = ['Bash(script/agents/run_metrics *)', 'Bash(script/agents/tick_totals *)'].freeze
  FILE_EDIT_ALLOW = %w[Edit Write].freeze
  RETRO_ALLOW = ['Edit(AGENTS.md)'].freeze
  PM_DENY = ['Bash(claude *bypassPermissions*)', 'Bash(claude *dangerously*)', 'Bash(claude *--permission-mode acceptEdits*)',
             'Bash(claude *--permission-mode auto*)', 'Bash(claude *--allowedTools*)', 'Bash(claude *--allowed-tools*)'].freeze
  WORKER_DENY = ['Bash(claude *)', 'Bash(script/agents/launch *)'].freeze
  # The developer deletes files its change makes obsolete, one path at a time, and keeps its
  # PR description current. git rm skips the Edit denies, so it gets the protected paths itself.
  DEVELOPER_ALLOW = ['Bash(git rm *)', 'Bash(gh pr edit *)'].freeze
  DEVELOPER_DENY = ['Bash(git rm -r*)', 'Bash(git rm * -r*)', 'Bash(git rm .)', 'Bash(git rm * .)', 'Bash(git rm *..*)',
                    'Bash(git rm *script/agents*)', 'Bash(git rm *.claude*)', 'Bash(git rm *.github*)',
                    'Bash(git rm *db/schema.rb*)', 'Bash(gh pr edit *--base*)', 'Bash(gh pr edit *-B *)'].freeze
  CREDENTIAL_KEY = 'credential.https://github.com.helper'.freeze
  GEMSET = 'wod-tracker'.freeze
  MCP_SERVERS = { designer: 'mcp__figcraft', tester: 'mcp__playwright' }.freeze
  Values = Data.define(:agents_bin, :path, :ruby, :slug, :bot_user_id)

  def self.render(template:, role:, values:)
    raise ArgumentError, "unknown role #{role}" unless ROLES.include?(role)

    settings = JSON.parse(template.to_json)
    apply_role(settings['permissions'], role, values)
    settings['env'] = env(values)
    settings['hooks'] = hooks(values)
    settings
  end

  def self.apply_role(permissions, role, values)
    permissions['disableBypassPermissionsMode'] = 'disable'
    WORKER_ROLES.include?(role) ? apply_worker(permissions, role) : apply_pm(permissions, retro: role == :retro)
    permissions['deny'] += MCP_SERVERS.reject { |owner, _| owner == role }.values
    permissions['deny'] += protected_paths(File.expand_path('../../..', values.agents_bin))
  end

  # Workers run in worktrees under the main checkout, so relative denies in
  # settings.json don't cover the main checkout's own pipeline files.
  # Edit rules cover every file-writing tool; Write(path) rules are never matched.
  def self.protected_paths(repo)
    %w[script/agents .claude/agents].map { |dir| "Edit(/#{repo}/#{dir}/**)" }
  end

  def self.apply_worker(permissions, role)
    permissions['deny'] += WORKER_DENY
    permissions['deny'] += DEVELOPER_DENY if role == :developer
    permissions['allow'] += role_allow(role)
  end

  # Copies and PDF extraction go through fixed-argument scripts: a `cp *` or
  # `pdftotext *` prefix rule would also allow extra paths and `..`.
  def self.role_allow(role)
    case role
    when :developer then DEVELOPER_ALLOW
    when :designer
      ['mcp__figcraft', 'Bash(script/agents/backup_design *)', 'Bash(script/agents/copy_screenshots design *)',
       'Bash(git switch -c design/*)', 'Bash(git push -u origin design/*)']
    when :tester
      ['mcp__playwright', 'Bash(script/agents/qa_server *)', 'Bash(script/agents/copy_screenshots qa)',
       'Bash(script/agents/clear_qa_output)']
    when :knowledge then ['Bash(script/agents/extract_guide *)']
    else []
    end
  end

  # The PM edits no files; its weekly retro may edit AGENTS.md only.
  # The retro launches no sessions: a worker session would escape its AGENTS.md-only limit.
  def self.apply_pm(permissions, retro:)
    permissions['allow'] -= FILE_EDIT_ALLOW
    if retro
      permissions['allow'] += METRICS_ALLOW + RETRO_ALLOW
      permissions['deny'] += WORKER_DENY
    else
      permissions['allow'] += LAUNCH_ALLOW + METRICS_ALLOW
      permissions['deny'] += PM_DENY
    end
  end
  private_class_method :apply_role, :protected_paths, :apply_worker, :role_allow, :apply_pm

  # The empty first helper clears every inherited helper (Matt's own `gh`
  # login in ~/.gitconfig), so git can only authenticate as the App.
  def self.env(values)
    bot = "#{values.slug}[bot]"
    email = "#{values.bot_user_id}+#{bot}@users.noreply.github.com"
    {
      'PATH' => values.path, 'AGENT_RUBY' => values.ruby, 'LANG' => 'en_US.UTF-8', 'GITHUB_APP_SLUG' => values.slug,
      'GIT_CONFIG_COUNT' => '2',
      'GIT_CONFIG_KEY_0' => CREDENTIAL_KEY, 'GIT_CONFIG_VALUE_0' => '',
      'GIT_CONFIG_KEY_1' => CREDENTIAL_KEY, 'GIT_CONFIG_VALUE_1' => "!#{values.agents_bin}/gh auth git-credential",
      'GIT_AUTHOR_NAME' => bot, 'GIT_COMMITTER_NAME' => bot, 'GIT_AUTHOR_EMAIL' => email, 'GIT_COMMITTER_EMAIL' => email
    }
  end
  private_class_method :env

  # Agent shells load Matt's login profile, where rvm puts its default Ruby first.
  # Claude Code sources CLAUDE_ENV_FILE before every Bash command, after the profile,
  # so this puts the agent Ruby and the app's gemset back in front.
  def self.hooks(values)
    ruby_dir = File.dirname(values.ruby)
    gems = File.join(File.dirname(ruby_dir, 3), 'gems', File.basename(File.dirname(ruby_dir)))
    gemset = "#{gems}@#{GEMSET}"
    global = "#{gems}@global"
    line = "export PATH=#{Shellwords.escape("#{gemset}/bin:#{global}/bin:#{ruby_dir}")}:\"$PATH\" " \
           "GEM_HOME=#{Shellwords.escape(gemset)} GEM_PATH=#{Shellwords.escape("#{gemset}:#{global}")}"
    command = "printf '%s\\n' #{Shellwords.escape(line)} >> \"$CLAUDE_ENV_FILE\""
    { 'SessionStart' => [{ 'hooks' => [{ 'type' => 'command', 'command' => command }] }] }
  end
  private_class_method :hooks
end
