require 'application_system_test_case'

# Collapsible fields, flash messages and tooltips.
class OverlaysTest < ApplicationSystemTestCase
  include Warden::Test::Helpers

  setup { login_as users(:mathew), scope: :user }

  teardown do
    page.driver.browser.manage.window.resize_to(1400, 1400)
    Warden.test_reset!
  end

  test 'optional fields of an added exercise open and close' do
    visit new_workout_url
    click_on 'Add Exercise', match: :first
    click_on 'Load'

    assert_selector 'button[aria-expanded="true"]', text: 'Load'
    assert_field 'Female load (lb)'
    click_on 'Load'

    assert_selector 'button[aria-expanded="false"]', text: 'Load'
    assert_no_field 'Female load (lb)'
  end

  test 'a flash message can be dismissed' do
    visit new_workout_log_url(workouts(:fran))
    fill_in 'log_score_value', with: '5:30'
    click_on 'Save'

    assert_selector '.alert', text: 'Log was successfully created.'
    find('.alert button[aria-label=Close]').click

    assert_no_text 'Log was successfully created.'
  end

  test 'tooltips show on hover and on focus' do
    visit new_workout_url
    help = find('button[aria-label="blank = individual"]')
    help.hover

    assert_selector '[role=tooltip]', text: 'blank = individual'
    find('h1').hover

    assert_no_selector '[role=tooltip]'
    execute_script('arguments[0].focus()', help)

    assert_selector "[role=tooltip]##{help['aria-describedby']}", text: 'blank = individual'
    execute_script('arguments[0].blur()', help)

    assert_no_selector '[role=tooltip]'
  end

  test 'tooltips near the edges of a phone stay on screen' do
    page.driver.browser.manage.window.resize_to(390, 900)
    visit new_workout_url
    click_on 'Add Exercise', match: :first
    click_on 'Stimulus'

    all('.workout-form__help').each do |help|
      execute_script('arguments[0].scrollIntoView({ behavior: "instant", block: "start" }); arguments[0].focus()', help)

      assert_operator tooltip_overflow, :<=, 0, "Tooltip #{help['aria-label']} runs off the screen"
    end
  end

  test 'a tooltip takes the first side it fits on: above, right, below, then left' do
    visit new_workout_url

    assert_equal 'above', tooltip_side('blank = individual', top: 300)
    assert_equal 'right', tooltip_side('blank = individual', top: 10)
    page.driver.browser.manage.window.resize_to(390, 900)

    assert_equal 'below', tooltip_side('blank = individual', top: 0)
    assert_equal 'left', tooltip_side('high end of the range, or a lone ceiling on its own', top: 300)
  end

  private

  # The side the tooltip shows on when its button is `top` pixels from the top of the window.
  def tooltip_side(text, top:)
    help = find("button[aria-label='#{text}']", visible: :all)
    execute_script(<<~JS, help, top)
      arguments[0].blur()
      document.body.style.margin = '400px 0 2000px' // room to scroll the button to where the test needs it
      window.scrollTo({ top: scrollY + arguments[0].getBoundingClientRect().top - arguments[1], behavior: 'instant' })
      arguments[0].focus({ preventScroll: true })
    JS
    find('[role=tooltip]', text: text)['data-side']
  end

  # How many pixels of the tooltip are outside the viewport.
  def tooltip_overflow
    evaluate_script(<<~JS)
      (() => {
        const { left, right, top, bottom } = document.querySelector('[role=tooltip]').getBoundingClientRect()
        const { clientWidth, clientHeight } = document.documentElement

        return Math.round(Math.max(-left, right - clientWidth, -top, bottom - clientHeight))
      })()
    JS
  end
end
