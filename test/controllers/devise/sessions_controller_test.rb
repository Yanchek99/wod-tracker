require 'test_helper'

module Devise
  class SessionsControllerTest < ActionDispatch::IntegrationTest
    setup do
      @user = users(:mathew)
      @user.update!(password: 'password123', password_confirmation: 'password123')
    end

    test 'signing in lands on the schedule page' do
      post user_session_url, params: { user: { email: @user.email, password: 'password123' } }

      assert_redirected_to root_url
      follow_redirect!
      assert_response :success
      assert_instance_of SchedulesController, @controller
    end

    test 'signing in returns to the stored location when one exists' do
      get new_workout_url
      assert_redirected_to new_user_session_url

      post user_session_url, params: { user: { email: @user.email, password: 'password123' } }

      assert_redirected_to new_workout_url
    end

    test 'being sent to log in shows no message' do
      [root_url, new_workout_url].each do |url|
        get url
        assert_redirected_to new_user_session_url
        follow_redirect!

        assert_select 'h1.auth-title', 'Log in'
        assert_select '.auth-toasts:not([hidden])', count: 0
      end
    end

    test 'login page offers log in with a passkey' do
      get new_user_session_url

      assert_response :success
      assert_select '[data-controller="passkey"][data-passkey-options-url-value=?][data-passkey-url-value=?]',
                    options_passkey_session_path, passkey_session_path
      assert_select 'button[data-action="passkey#authenticate"]', text: /Log in with a passkey/
    end

    test 'a passkey failure has a hidden error toast to show itself in' do
      get new_user_session_url

      toast = '.auth-passkey .auth-toasts[hidden][data-passkey-target="error"] .auth-toast[role=alert]'
      assert_select "#{toast} .auth-alert--error span[data-passkey-target=\"errorMessage\"]"
      assert_select '.auth-passkey .auth-alert', count: 1
    end

    test 'login page lets the password be shown or hidden' do
      get new_user_session_url

      assert_select '[data-controller="password-toggle"] input[type=password][autocomplete="current-password"]'
      assert_select 'button[data-action="password-toggle#toggle"][aria-label="Show password"]'
    end

    test 'login page remembers the user without asking and has the other links under the card' do
      get new_user_session_url

      assert_select 'h1.auth-title', 'Log in'
      assert_select '.auth-card input[type=checkbox]', count: 0
      assert_select '.auth-card input[type=hidden][name="user[remember_me]"][value="1"]'
      assert_select 'input[type=submit].auth-button--primary[value="Log in"]'
      assert_select 'button.auth-button--secondary[data-action="passkey#authenticate"]'
      assert_select '.auth-card a[href=?]', new_user_password_path, count: 0
      assert_select '.auth-links a[href=?]', new_user_password_path, 'Forgot password?'
      assert_select '.auth-links a[href=?]', new_user_registration_path, 'Create an account'
    end

    test 'a failed login shows the error toast outside the card and focuses the password' do
      post user_session_url, params: { user: { email: @user.email, password: 'wrong' } }

      assert_response :unprocessable_entity
      assert_select '.auth-toast[role=alert] .auth-alert--error', 'Invalid email or password.'
      assert_select '.auth-card .auth-toasts:not([hidden])', count: 0
      assert_select '.auth-field--error', count: 0
      assert_select 'input#user_email[value=?]', @user.email
      assert_select 'input#user_password[autofocus]'
      assert_select 'input#user_email[autofocus]', count: 0
    end
  end
end
