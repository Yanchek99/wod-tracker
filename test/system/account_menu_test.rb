require 'application_system_test_case'

class AccountMenuTest < ApplicationSystemTestCase
  include Warden::Test::Helpers

  setup do
    login_as users(:mathew), scope: :user
    visit workouts_url
  end

  teardown { Warden.test_reset! }

  test 'opens on click and closes on a second click or an outside click' do
    2.times { menu_button.click }

    assert_menu_closed

    menu_button.click

    assert_menu_open
    find('h1', text: 'Workouts').click

    assert_menu_closed
  end

  test 'closes on Escape and gives focus back to its button' do
    menu_button.click
    send_keys :down

    assert_equal 'Edit Profile', focused_text
    send_keys :down

    assert_equal 'Logout', focused_text
    send_keys :escape

    assert_menu_closed
    assert_match(/Mathew Fraser/, focused_text)
  end

  # Safari doesn't focus a button that is clicked, and the menu's keys only work with focus inside it.
  test 'focuses its button when a click does not' do
    execute_script('arguments[0].click()', menu_button)

    assert_match(/Mathew Fraser/, focused_text)
    send_keys :escape

    assert_menu_closed
  end

  test 'arrow down on the button opens the menu, and tabbing out closes it' do
    menu_button.send_keys :down

    assert_menu_open
    assert_equal 'Edit Profile', focused_text
    send_keys %i[shift tab], %i[shift tab]

    assert_menu_closed
  end

  test 'left open, it is closed when the page is restored from the Turbo cache' do
    click_on 'Programs', match: :first

    assert_current_path programs_path
    menu_button.click
    click_on 'Workouts', match: :first

    assert_current_path workouts_path
    go_back

    assert_current_path programs_path
    assert_menu_closed
  end

  private

  def menu_button
    find('.app-user-button')
  end

  def assert_menu_open
    assert_link 'Logout'
    assert_selector '.app-user-button[aria-expanded="true"]'
  end

  def assert_menu_closed
    assert_no_link 'Logout'
    assert_selector '.app-user-button[aria-expanded="false"]'
  end

  def focused_text
    evaluate_script('document.activeElement.innerText').strip
  end

  def send_keys(*keys)
    page.driver.browser.action.tap { |action| keys.each { |key| press(action, Array(key)) } }.perform
  end

  def press(action, keys)
    keys[0..-2].each { |key| action.key_down(key) }
    action.send_keys(keys.last)
    keys[0..-2].each { |key| action.key_up(key) }
  end
end
