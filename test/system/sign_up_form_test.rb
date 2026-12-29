require 'application_system_test_case'

class SignUpFormTest < ApplicationSystemTestCase
  test 'a select with an error keeps its text clear of the chevron' do
    visit new_user_registration_url
    # Found through Capybara, which waits for the form; a bare execute_script can run before it's on the page.
    submit = find_button('Create account')
    submit.execute_script('this.form.noValidate = true')
    submit.click

    sex = find('#user_sex[aria-invalid="true"]')
    assert_equal '36px', sex.evaluate_script('getComputedStyle(this).paddingRight')
  end
end
