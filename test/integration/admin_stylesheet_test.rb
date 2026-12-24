require 'test_helper'

# RailsAdmin ships its stylesheet and script prebuilt, and Propshaft serves them as they are.
class AdminStylesheetTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test 'admin pages load the assets that ship with RailsAdmin, through Propshaft' do
    users(:brooke).update!(role: :admin)
    sign_in users(:brooke)

    get rails_admin.dashboard_path

    assert_response :success
    stylesheet = css_select('link[rel=stylesheet][href*="rails_admin"]').first['href']
    script = css_select('script[src*="rails_admin"]').first['src']

    get stylesheet
    assert_response :success
    assert_includes response.body, '.navbar'

    get script
    assert_response :success
  end

  test 'the app has no Sass compiler' do
    assert_empty Gem.loaded_specs.keys.grep(/sass|sprockets/)
  end
end
