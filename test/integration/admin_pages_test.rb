require 'test_helper'

# Loads each admin model's pages, so a page RailsAdmin can't render shows up here.
class AdminPagesTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  # Already broken with RailsAdmin 3.3.2, and nothing in the app uses rich text.
  KNOWN_BROKEN = %w[/admin/action_text~encrypted_rich_text/new /admin/action_text~rich_text/new].freeze

  setup do
    users(:brooke).update!(role: :admin)
    sign_in users(:brooke)
    create_records_missing_from_fixtures
  end

  test 'every list, show, edit and new page renders' do
    failures = RailsAdmin::Config.visible_models({}).flat_map { |config| broken_pages(config.abstract_model) }

    assert_empty failures
  end

  private

  def create_records_missing_from_fixtures
    users(:brooke).passkeys.create!(external_id: 'abc', public_key: 'key', label: 'Laptop')
    users(:brooke).sugarwod_imports.create!
    WorkoutImport.create!(workout_date: Date.current, status: :failed)
    StimulusPrediction.create!(workout: workouts(:fran), source: :derived, model_version: 'test')
  end

  def broken_pages(model)
    name = model.to_param
    record = model.model.first
    paths = [rails_admin.index_path(name), rails_admin.new_path(name)]
    paths += [rails_admin.show_path(name, record.id), rails_admin.edit_path(name, record.id)] if record

    (paths - KNOWN_BROKEN).filter_map { |path| broken_page(path) }
  end

  # The savepoint keeps one page's failed query from failing every page after it.
  def broken_page(path)
    ApplicationRecord.transaction(requires_new: true) { get path }
    "#{path}: #{response.status}" unless response.successful?
  rescue StandardError => e
    "#{path}: #{e.message.lines.first.strip}"
  end
end
