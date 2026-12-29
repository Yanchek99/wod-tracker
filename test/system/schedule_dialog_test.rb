require 'application_system_test_case'

class ScheduleDialogTest < ApplicationSystemTestCase
  include Warden::Test::Helpers

  setup do
    login_as users(:mathew), scope: :user
    subscriptions(:one).update!(role: :owner)
    visit workout_url(workouts(:murph))
    schedule_button.click

    assert_selector '#scheduleModal', text: 'Schedule Workout'
  end

  teardown { Warden.test_reset! }

  test 'closes on Escape and gives focus back to the Schedule button' do
    send_keys :escape

    assert_dialog_closed
    assert_equal 'Schedule', evaluate_script('document.activeElement.getAttribute("aria-label")')
  end

  test 'closes on the close button, Cancel and a click outside it' do
    find('#scheduleModal button[aria-label=Close]').click

    assert_dialog_closed

    schedule_button.click
    click_on 'Cancel'

    assert_dialog_closed

    schedule_button.click
    drag from: [20, 500], to: [20, 500]

    assert_dialog_closed
  end

  test 'takes focus itself, so no button is highlighted when it opens' do
    assert_equal 'scheduleModal', evaluate_script('document.activeElement.id')
  end

  test 'stays open when a drag that started in it ends outside' do
    title = find('#scheduleModal h5').native.rect
    drag from: [title.x + 5, title.y + 5], to: [20, 500]

    assert_selector '#scheduleModal'
  end

  test 'keeps the page behind it out of reach' do
    12.times { send_keys :tab }

    assert evaluate_script('document.activeElement === document.body || document.querySelector("#scheduleModal").contains(document.activeElement)')
  end

  test 'does not come back open from the Turbo cache' do
    execute_script('Turbo.visit("/programs")')

    assert_current_path programs_path
    go_back

    assert_current_path workout_path(workouts(:murph))
    assert_dialog_closed
    schedule_button.click

    assert_selector '#scheduleModal'
  end

  private

  def schedule_button
    find('button[aria-label=Schedule]')
  end

  def assert_dialog_closed
    assert_no_selector '#scheduleModal'
  end

  def send_keys(key)
    page.driver.browser.action.send_keys(key).perform
  end

  def drag(from:, to:)
    page.driver.browser.action.move_to_location(*from.map(&:to_i)).pointer_down(:left)
        .move_to_location(*to).pointer_up(:left).perform
  end
end
