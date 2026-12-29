require 'application_system_test_case'

class SignUpFormTest < ApplicationSystemTestCase
  test 'a select with an error keeps its text clear of the error icon' do
    visit new_user_registration_url
    # Found through Capybara, which waits for the form; a bare execute_script can run before it's on the page.
    submit = find_button('Create account')
    submit.execute_script('this.form.noValidate = true')
    submit.click

    sex = find_by_id('user_sex', class: 'is-invalid')
    # 4.125rem holds the arrow and the error icon; the auth card's own padding would leave only the arrow's room.
    assert_equal '66px', sex.evaluate_script('getComputedStyle(this).paddingRight')
  end
end
