require 'test_helper'

# The committed allowlist every unattended agent starts from.
class SettingsAllowlistTest < ActiveSupport::TestCase
  ALLOW = JSON.parse(Rails.root.join('script/agents/settings.json').read).dig('permissions', 'allow')

  # The SessionStart hook already gives agent shells Ruby 4.0.9 and its gemset.
  test 'agents run tests, migrations and RuboCop directly' do
    ['Bash(bin/rails test *)', 'Bash(bin/rails db:test:prepare*)', 'Bash(bin/rails db:migrate*)',
     'Bash(bin/rails generate migration *)', 'Bash(bundle exec rubocop *)'].each do |rule|
      assert_includes ALLOW, rule
    end
  end

  # rvm can't find its install folder in an agent shell, so `rvm … do` always fails there.
  test 'no rule needs rvm' do
    assert_empty(ALLOW.grep(/rvm/))
  end

  test 'agents can read CI runs and their failed logs, but not change them' do
    assert_includes ALLOW, 'Bash(gh run view *)'
    assert_includes ALLOW, 'Bash(gh run list*)'
    assert_empty(ALLOW.grep(/gh run (rerun|cancel|delete|watch)|gh run \*/))
  end
end
