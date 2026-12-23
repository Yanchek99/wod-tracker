require 'test_helper'

# RailsAdmin's stylesheet is SCSS from its gem, so the app compiles it with Dart Sass.
class AdminStylesheetTest < ActiveSupport::TestCase
  test 'compiles without the unmaintained sassc library' do
    css = Rails.application.assets['rails_admin/application.css'].source

    assert_includes css, '.navbar'
    assert_not Gem.loaded_specs.key?('sassc'), 'sassc is still in the bundle'
  end

  # RailsAdmin's own `top` for the avatar never applied under sassc, which left its variable
  # unresolved. Dart Sass resolves it, so the app resets it to keep the avatar where it was.
  test 'keeps the navbar avatar where it was' do
    css = Rails.application.assets['rails_admin/application.css'].source
    tops = css.scan(/\.edit_user_root_link img\s*\{[^}]*?\btop:\s*([^;}]+)/).flatten

    assert_equal 'auto', tops.last&.strip
  end
end
