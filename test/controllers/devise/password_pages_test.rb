require 'test_helper'

module Devise
  class PasswordPagesTest < ActionDispatch::IntegrationTest
    test 'forgot password page asks for the email with a note' do
      get new_user_password_url

      assert_response :success
      assert_select 'h1.auth-title', 'Reset your password'
      assert_select '.auth-field label[for="user_email"]', 'Email'
      assert_select '.auth-field-note', "We'll send you a reset link"
      assert_select 'input[type=submit].auth-button--primary[value="Send reset link"]'
      assert_select '.auth-links a[href=?]', new_user_session_path, 'Back to log in'
      assert_select '.auth-links a[href=?]', new_user_registration_path, 'Create an account'
    end

    test 'requesting a reset link answers the same whether or not the email has an account' do
      [users(:mathew).email, 'nobody@example.com'].each do |email|
        post user_password_url, params: { user: { email: email } }

        assert_redirected_to new_user_session_url
        follow_redirect!
        assert_select '.auth-toast[role=alert] .auth-alert--notice svg'
        assert_select '.auth-toast', "If an account uses that email, you'll get a reset link in a few minutes."
        assert_select '.auth-card .auth-toasts:not([hidden]), .auth-card > .auth-alert', count: 0
      end
    end

    test 'a blank or malformed email on forgot password is a field error and sends nothing' do
      { '' => "Can't be blank", 'sam' => 'Enter a valid email address',
        'sam@example' => 'Enter a valid email address' }.each do |email, message|
        assert_no_emails { post user_password_url, params: { user: { email: email } } }

        assert_response :unprocessable_entity
        assert_select '.auth-field--error .auth-field-note', message
        assert_select 'input#user_email[value=?]', email
      end
    end

    test 'forgot password shows its own field error instead of the browser one' do
      get new_user_password_url

      assert_select 'form#new_user[novalidate]'
    end

    test 'reset password page has toggles on both password fields and no links out' do
      get edit_user_password_url(reset_password_token: 'token')

      assert_response :success
      assert_select 'h1.auth-title', 'Choose a new password'
      assert_select '[data-controller="password-toggle"]', count: 2
      assert_select '.auth-field-note', '6 characters minimum'
      assert_select 'input[type=submit].auth-button--primary[value="Update password"]'
      assert_select '.auth-links a', count: 0
    end

    test 'a bad reset link shows an alert in the card and offers only a new link' do
      put user_password_url, params: { user: { reset_password_token: 'bad', password: 'secret123', password_confirmation: 'secret123' } }

      assert_response :unprocessable_entity
      assert_select '.auth-card .auth-alert--error[role=alert] svg'
      assert_select '.auth-card .auth-alert--error', 'This reset link has expired or was already used. Request a new one.'
      assert_select '.auth-toast', count: 0
      assert_select '.auth-links a', count: 1
      assert_select '.auth-links a[href=?]', new_user_password_path, 'Send a new reset link'
    end

    test 'new passwords that differ are a field error on the confirmation' do
      token = users(:mathew).send_reset_password_instructions
      put user_password_url, params: { user: { reset_password_token: token, password: 'secret123', password_confirmation: 'secret124' } }

      assert_response :unprocessable_entity
      assert_select '.auth-field--error:has(#user_password_confirmation) .auth-field-note', "Doesn't match"
    end

    test 'a short new password is a field error' do
      token = users(:mathew).send_reset_password_instructions
      put user_password_url, params: { user: { reset_password_token: token, password: 'abc', password_confirmation: 'abc' } }

      assert_response :unprocessable_entity
      assert_select '.auth-field--error:has(#user_password) .auth-field-note', 'Too short (6 characters minimum)'
      assert_select '.auth-alert--error', count: 0
      assert_select '.auth-links a[href=?]', new_user_password_path, count: 0
    end

    test 'a new password that cannot be saved says why when the problem has no field on the page' do
      user = users(:mathew)
      token = user.send_reset_password_instructions
      user.weight = nil
      user.save(validate: false) # an account saved before weight was required
      put user_password_url, params: { user: { reset_password_token: token, password: 'secret123', password_confirmation: 'secret123' } }

      assert_response :unprocessable_entity
      assert_select '.auth-card .auth-alert--error', "Weight can't be blank"
    end
  end
end
