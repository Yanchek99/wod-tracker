require 'application_system_test_case'

class AdminAssetsTest < ApplicationSystemTestCase
  include Warden::Test::Helpers

  setup do
    users(:mathew).update!(role: :admin)
    login_as users(:mathew), scope: :user
  end

  teardown { Warden.test_reset! }

  test "a list's filters are added by the script that ships with RailsAdmin" do
    visit rails_admin.index_path(model_name: 'workout')
    click_on 'Add filter'
    click_on 'Name', match: :first

    assert_selector '#filters_box input'
  end
end
