require 'application_system_test_case'
require_relative '../support/exercise_card_summary_formatting_system_helpers'

class ExerciseCardRelativeLoadTest < ApplicationSystemTestCase
  include ExerciseCardSummaryFormattingSystemHelpers
  include Warden::Test::Helpers

  setup { setup_summary_formatting_test }

  teardown { Warden.test_reset! }

  test 'renders a body-weight relative load after local save' do
    visit new_workout_url
    click_on 'Add Exercise'

    within '.exercise' do
      select_movement 'Deadlift'
      fill_in 'Reps', with: '5'
      open_optional_group 'Load'
      fill_in 'Load %', with: '150'
      select 'Body weight', from: '% of'
      save_exercise_card '5 Deadlifts (1½× BW)'
    end
  end
end
