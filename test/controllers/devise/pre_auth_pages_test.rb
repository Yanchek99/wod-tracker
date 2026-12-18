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
      assert_equal ['Email', 'Password', 'Confirm password', 'First name', 'Last name', 'Weight (lb)', 'Sex'], labels
      assert_select '.auth-card .row', count: 0
      assert_select '[data-controller="password-toggle"]', count: 2
      assert_select '.auth-field-note', text: '6 characters minimum'
      assert_select 'select#user_sex.auth-field-input option[value=""]', 'Select'
      assert_select '.auth-field-box > select#user_sex + svg.auth-field-chevron'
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

    test 'each field has its label above the box, no placeholder, and the note below' do
      get new_user_registration_url

      assert_select '.auth-field > label.auth-field-label + .auth-field-box input#user_password'
      assert_select '.auth-field-box + .auth-field-note', '6 characters minimum'
      assert_select '.auth-field input[placeholder]', count: 0
    end

    test 'a blank sign up says so on every required field' do
      post user_registration_url, params: { user: { email: '', password: '', password_confirmation: '', sex: '' } }

      assert_response :unprocessable_entity
      %w[email password first_name last_name weight sex].each do |attribute|
        assert_select ".auth-field--error:has(#user_#{attribute}) .auth-field-note", "Can't be blank"
      end
      assert_select '.auth-field--error:has(#user_password_confirmation)', count: 0
    end
  end
end
