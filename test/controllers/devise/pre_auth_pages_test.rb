require 'test_helper'

module Devise
  class PreAuthPagesTest < ActionDispatch::IntegrationTest
    test 'pre-auth layout shows the brand and follows the device light or dark setting' do
      get new_user_session_url

      assert_select '.auth-brand .auth-logo', 'W'
      assert_select '.auth-brand .auth-app-name', 'WOD Tracker'
      assert_select '.auth-brand .auth-tagline', 'Log it. Track it. Beat it.'
      assert_select 'meta[name="theme-color"][media="(prefers-color-scheme: light)"][content="#F4F6F5"]'
      assert_select 'meta[name="theme-color"][media="(prefers-color-scheme: dark)"][content="#0B0F0D"]'
      assert_select '[data-controller~="auth-backdrop"]', count: 0
    end

    test 'sign up page lists every field full width in the design order' do
      get new_user_registration_url

      assert_response :success
      assert_select 'h1.auth-title', 'Create your account'
      labels = css_select('.auth-card .auth-field label.auth-field-label').map { |label| label.text.strip }
      assert_equal ['Email', 'Password', 'Confirm password', 'First name', 'Last name', 'Weight', 'Sex'], labels
      assert_select '.auth-card .row', count: 0
      assert_select '[data-controller="password-toggle"]', count: 2
      assert_select '.auth-field-note', text: '6 characters minimum'
      assert_select '.auth-field input#user_weight[type=number] ~ .auth-field-unit', 'lb'
      assert_select 'select#user_sex.auth-field-input option[value=""]', 'Select'
      assert_select 'input[type=submit].auth-button--primary[value="Create account"]'
      assert_select '.auth-links', text: /Already have an account\?\s*Log in/
    end

    test 'sign up errors are shown against each field in the design wording' do
      post user_registration_url, params: { user: { email: 'sam@example.com', password: 'abc', password_confirmation: 'xyz' } }

      assert_response :unprocessable_entity
      assert_select '.error_notification', count: 0
      assert_select '.auth-field--error select#user_sex'
      assert_select '.auth-field--error:has(#user_sex) .auth-field-note', "Can't be blank"
      assert_select '.auth-field--error:has(#user_password) .auth-field-note', 'Too short (6 characters minimum)'
      assert_select '.auth-field--error:has(#user_password_confirmation) .auth-field-note', "Doesn't match"
      assert_select 'input#user_password_confirmation[aria-describedby="user_password_confirmation_note"]'
      assert_select 'input#user_email[value="sam@example.com"]'
      assert_select '.auth-field--error:has(#user_email)', count: 0
    end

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

    test 'an unknown email on forgot password is a field error' do
      post user_password_url, params: { user: { email: 'nobody@example.com' } }

      assert_response :unprocessable_entity
      assert_select '.auth-field--error .auth-field-note', 'Email not found'
      assert_select 'input#user_email[value="nobody@example.com"]'
    end

    test 'requesting a reset link returns to log in with a notice' do
      post user_password_url, params: { user: { email: users(:mathew).email } }
      follow_redirect!

      assert_select '.auth-card .auth-alert--notice[role=alert]', /reset your password in a few minutes/
    end

    test 'reset password page has toggles on both password fields' do
      get edit_user_password_url(reset_password_token: 'token')

      assert_response :success
      assert_select 'h1.auth-title', 'Choose a new password'
      assert_select '[data-controller="password-toggle"]', count: 2
      assert_select '.auth-field-note', '6 characters minimum'
      assert_select 'input[type=submit].auth-button--primary[value="Update password"]'
    end

    test 'a bad reset link shows an alert and offers a new link' do
      put user_password_url, params: { user: { reset_password_token: 'bad', password: 'secret123', password_confirmation: 'secret123' } }

      assert_response :unprocessable_entity
      assert_select '.auth-card .auth-alert--error', 'This reset link has expired or was already used. Request a new one.'
      assert_select '.auth-links a[href=?]', new_user_password_path, 'Send a new reset link'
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
