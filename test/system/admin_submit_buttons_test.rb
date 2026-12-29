require 'application_system_test_case'

# A second click on these buttons would queue the same job twice.
class AdminSubmitButtonsTest < ApplicationSystemTestCase
  include Warden::Test::Helpers

  setup do
    users(:mathew).update!(role: :admin)
    login_as users(:mathew), scope: :user
  end

  teardown { Warden.test_reset! }

  test 'the rerun import button is disabled while it submits' do
    import = WorkoutImport.create!(workout_date: Date.new(2026, 6, 20), status: :failed, error_message: 'boom')
    visit rails_admin.rerun_heuristic_path(model_name: 'workout_import', id: import.id)
    record_submit_button

    click_on 'Re-run'

    assert_text 'with the heuristic parser.'
    assert_equal [true, 'Re-run'], recorded_submit_button
  end

  test 'the stimulus tools button is disabled while it submits, and the result renders in place' do
    visit rails_admin.stimulus_tools_path(model_name: 'workout')
    record_submit_button

    check 'Dry run (show what would happen, change nothing)'
    click_on 'Run'

    assert_text 'Dry run:'
    assert_equal [true, 'Working…'], recorded_submit_button
  end

  private

  # The window outlives Turbo's page changes, so what it records survives the response.
  def record_submit_button
    execute_script <<~JS
      document.addEventListener('turbo:submit-start', ({ detail: { formSubmission: { submitter } } }) => {
        window.submitButton = [submitter.disabled, submitter.textContent.trim()]
      })
    JS
  end

  def recorded_submit_button = evaluate_script('window.submitButton')
end
