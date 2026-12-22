require 'test_helper'
require_relative 'support/capybara_chrome_reset_patch'

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  # Set by .devcontainer, where Chrome runs in its own container
  if ENV['CAPYBARA_SERVER_PORT']
    served_by host: 'rails-app', port: ENV['CAPYBARA_SERVER_PORT']

    driven_by :selenium, using: :headless_chrome, screen_size: [1400, 1400], options: {
      browser: :remote,
      url: "http://#{ENV.fetch('SELENIUM_HOST')}:4444"
    }
  else
    driven_by :selenium, using: :headless_chrome, screen_size: [1400, 1400]
  end

  def save_exercise_card(expected_summary)
    done_button = find_button('Done')
    scroll_to done_button, align: :center
    done_button.click

    begin
      assert_selector '.exercise-summary__button[aria-expanded="false"]', text: expected_summary
    rescue Minitest::Assertion
      # Selenium's click on Done occasionally doesn't register even though the button is stable and
      # correctly positioned (reproduced locally by shrinking Capybara's wait time -- the click call
      # itself never raises, but the exercise-card#save Stimulus action never fires). Retrying once
      # is a safe no-op if the first click actually worked, since Done would no longer be present.
      click_on 'Done'
      assert_selector '.exercise-summary__button[aria-expanded="false"]', text: expected_summary
    end

    assert_no_selector '.exercise-editor', visible: :visible
  end
end
