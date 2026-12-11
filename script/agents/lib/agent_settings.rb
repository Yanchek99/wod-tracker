require 'json'

# Renders the runtime settings file for an unattended agent run from the
# committed allowlist (script/agents/settings.json). Two roles:
#   pm     - may launch and list background claude sessions
#   worker - developer and reviewer sessions, which may not run claude at all
# Built in Ruby rather than sed so paths and slugs are never re-parsed.
module AgentSettings
  ROLES = %i[pm worker].freeze
  PM_ONLY_ALLOW = ['Bash(claude --bg *)', 'Bash(claude agents --json*)', 'Bash(claude logs *)'].freeze
  PM_DENY = ['Bash(claude *bypassPermissions*)', 'Bash(claude *dangerously*)', 'Bash(claude *--permission-mode acceptEdits*)',
             'Bash(claude *--permission-mode auto*)', 'Bash(claude *--allowedTools*)', 'Bash(claude *--allowed-tools*)'].freeze
  WORKER_DENY = ['Bash(claude *)'].freeze
  CREDENTIAL_KEY = 'credential.https://github.com.helper'.freeze
  Values = Data.define(:agents_bin, :path, :ruby, :slug, :bot_user_id)

  def self.render(template:, role:, values:)
    raise ArgumentError, "unknown role #{role}" unless ROLES.include?(role)

    settings = JSON.parse(template.to_json)
    permissions = settings['permissions']
    permissions['disableBypassPermissionsMode'] = 'disable'
    if role == :pm
      permissions['allow'] += PM_ONLY_ALLOW
      permissions['deny'] += PM_DENY
    else
      permissions['deny'] += WORKER_DENY
    end
    permissions['deny'] += protected_paths(File.expand_path('../../..', values.agents_bin))
    settings['env'] = env(values)
    settings
  end

  # Workers run in worktrees under the main checkout, so relative denies in
  # settings.json don't cover the main checkout's own pipeline files.
  def self.protected_paths(repo)
    # Edit rules cover every file-writing tool; Write(path) rules are never matched.
    %w[script/agents .claude/agents].map { |dir| "Edit(/#{repo}/#{dir}/**)" }
  end
  private_class_method :protected_paths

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
end
