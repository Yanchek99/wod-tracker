module ExerciseCardSummaryFormattingSystemHelpers
  def setup_summary_formatting_test
    login_as users(:mathew), scope: :user
    Movement.find_or_create_by!(name: 'Dumbbell Overhead Walking Lunge')
  end

  def open_optional_group(name)
    execute_script("document.querySelectorAll('select.movement').forEach((select) => select.tomselect?.close())")
    toggle = find('button.exercise-editor__optional-toggle', text: name)

    click_optional_group_toggle(toggle) if toggle['aria-expanded'] == 'false'
    assert_selector 'button.exercise-editor__optional-toggle[aria-expanded="true"]', text: name
  end

  def click_optional_group_toggle(toggle)
    toggle.click
  rescue Selenium::WebDriver::Error::ElementClickInterceptedError
    execute_script('arguments[0].click()', toggle)
  end

  def select_movement(name)
    find('.ts-control input').set(name)
    find('.ts-dropdown .option', text: name).click
  end
end
