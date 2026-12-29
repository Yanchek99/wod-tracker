require 'test_helper'

class WorkoutsControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @workout = workouts(:fran)
    sign_in users(:mathew)
  end

  test 'should get index' do
    get workouts_url
    assert_response :success
  end

  test 'index batches logged workout lookup for rendered workouts' do
    30.times { |i| Workout.create!(name: "Filler WOD #{i}", score_type: :time) }

    query_counts = count_matching_queries(logs: /FROM "logs"/) do
      get workouts_url
    end

    assert_response :success
    assert_equal 1, query_counts[:logs]
  end

  test 'index page one renders a lazy frame chaining to the next page' do
    30.times { |i| Workout.create!(name: "Filler WOD #{i}", score_type: :time) }

    get workouts_url

    assert_response :success
    assert_select 'turbo-frame#workouts_page_1'
    assert_select 'turbo-frame#workouts_page_2[loading="lazy"][src=?]', workouts_path(page: 2)
    assert_select 'turbo-frame#workouts_page_2 [role=status]', text: 'Loading…'
  end

  test 'index last page renders no further lazy frame' do
    30.times { |i| Workout.create!(name: "Filler WOD #{i}", score_type: :time) }

    last_page = (Workout.count.to_f / Kaminari.config.default_per_page).ceil
    get workouts_url(page: last_page)

    assert_response :success
    assert_select 'turbo-frame[loading="lazy"]', count: 0
  end

  test 'search carries the query into the next-page lazy frame' do
    30.times { |i| Workout.create!(name: "Cindy Variant #{i}", score_type: :round) }

    get workouts_url(query: 'Cindy')

    assert_response :success
    assert_select 'turbo-frame#workouts_page_2[src=?]', workouts_path(page: 2, query: 'Cindy')
  end

  test 'should get new' do
    get new_workout_url
    assert_response :success
    assert_select 'form.workout-form'
    assert_select 'textarea[name="wod_text"]', count: 0
    assert_select 'a[href=?]', new_unstructured_workouts_path
  end

  test 'should get new unstructured' do
    get new_unstructured_workouts_url
    assert_response :success
    assert_select 'textarea[name="wod_text"]'
    assert_select 'form[action=?][data-turbo="false"]', extract_workouts_path
    assert_select 'a[href=?]', new_workout_path
  end

  test 'renders the textarea when the workout cannot be represented' do
    stub_unrepresentable_workout_response('unsupported workout')

    post extract_workouts_url, params: { wod_text: 'unsupported workout' }

    assert_response :unprocessable_content
    assert_equal "Couldn't understand that workout text (unsupported workout). Try rephrasing, or enter it manually.",
                 flash[:alert]
    assert_select 'textarea[name="wod_text"]', text: 'unsupported workout'
  end

  test 'renders manual form after extracting workout text' do
    stub_extractable_workout_response(name: 'Extracted Workout', movement_name: movements(:pullup).name)

    post extract_workouts_url, params: { wod_text: '10 pull-ups for time' }

    assert_response :success
    assert_select 'form.workout-form'
    assert_select 'input[name="workout[name]"][value="Extracted Workout"]'
  end

  test 'should get edit unstructured' do
    get edit_unstructured_workout_url(@workout)
    assert_response :success
    assert_select 'textarea[name="wod_text"]'
    assert_select 'form[action=?][data-turbo="false"]', re_extract_workout_path(@workout)

    textarea_text = css_select('textarea[name="wod_text"]').first.text
    assert_includes textarea_text, 'Fran'
    assert_includes textarea_text, '21-15-9'
    assert_includes textarea_text, 'Thruster'
  end

  test 'renders the edit textarea when the workout cannot be represented' do
    stub_unrepresentable_workout_response('unsupported workout')

    patch re_extract_workout_url(@workout), params: { wod_text: 'unsupported workout' }

    assert_response :unprocessable_content
    assert_equal "Couldn't understand that workout text (unsupported workout). Try rephrasing, or enter it manually.",
                 flash[:alert]
    assert_select 'textarea[name="wod_text"]', text: 'unsupported workout'
  end

  test 're_extract replaces the workout in memory and renders the edit form unsaved' do
    original_segment_id = @workout.segments.sole.id
    stub_extractable_workout_response(name: 'Extracted Workout', movement_name: movements(:pullup).name)

    patch re_extract_workout_url(@workout), params: { wod_text: '10 pull-ups for time' }

    assert_response :success
    assert_select 'form.workout-form'
    assert_select 'input[name="workout[name]"][value="Extracted Workout"]'
    assert_select '.workout-part[hidden]', 1
    assert Segment.exists?(original_segment_id)
  end

  test 'renders manual form when manual workout submission is invalid' do
    post workouts_url, params: { workout: { name: '', score_type: '' } }

    assert_response :unprocessable_content
    assert_select 'form.workout-form'
  end

  test 'should create workout' do
    assert_difference(['Workout.count', 'ActionText::RichText.count']) do
      post workouts_url, params: { workout: {
        name: @workout.name,
        notes: '<div>Use the prescribed loading.</div>',
        score_type: :round
      } }
    end

    assert_redirected_to workout_url(Workout.last)
    assert_equal 'round', Workout.last.score_type
    assert_equal 'Use the prescribed loading.', Workout.last.notes.to_plain_text.strip
  end

  test 'should create workout with direct exercise prescriptions' do
    assert_difference(['Workout.count', 'Exercise.count'], 1) do
      post workouts_url, params: { workout: {
        name: 'Nested Workout',
        score_type: :time,
        segments_attributes: {
          '0' => { position: 1, exercises_attributes: {
            '0' => { movement_id: movements(:pullup).id, position: 1, reps: 10 }
          } }
        }
      } }
    end

    assert_redirected_to workout_url(Workout.last)
    exercise = Workout.last.exercises.first
    assert_equal movements(:pullup), exercise.movement
    assert_equal 10, exercise.reps
  end

  test 'should create workout with sex-specific exercise prescriptions' do
    assert_difference(['Workout.count', 'Exercise.count'], 1) do
      post workouts_url, params: { workout: {
        name: 'Sex Specific Workout',
        score_type: :time,
        segments_attributes: {
          '0' => { position: 1, exercises_attributes: {
            '0' => { movement_id: movements(:thruster).id, position: 1, reps: 1, female_load: 65, male_load: 95 }
          } }
        }
      } }
    end

    exercise = Workout.last.exercises.first
    assert_nil exercise.load
    assert_equal 65, exercise.female_load
    assert_equal 95, exercise.male_load
    assert_predicate exercise, :load_bearing?
  end

  test 'should create workout with a relative load' do
    post workouts_url, params: { workout: relative_load_workout_params }

    exercise = Workout.last.exercises.first
    assert_nil exercise.load
    assert_equal 150, exercise.load_percent
    assert_predicate exercise, :load_percent_of_body_weight?
  end

  test 'does not convert a relative load percent for a metric user' do
    users(:mathew).update!(unit_system: :metric)
    post workouts_url, params: { workout: relative_load_workout_params }

    assert_equal 150, Workout.last.exercises.first.load_percent
  end

  test 'reopens the Load panel when only the relative load basis is submitted' do
    params = relative_load_workout_params
    params[:segments_attributes]['0'][:exercises_attributes]['0'][:load_percent] = ''
    post workouts_url, params: { workout: params }

    assert_response :unprocessable_content
    assert_select 'button[aria-expanded="true"][aria-controls$="-load"] ~ [id$="-load"]:not([hidden])'
  end

  test 'should show workout' do
    get workout_url(@workout)
    assert_response :success
  end

  test 'does not repeat the governing segment scheme as its own header line' do
    get workout_url(@workout)

    assert_select 'p', text: '21-15-9 for time'
    assert_select 'li', text: '21-15-9 of', count: 0
  end

  test "renders a segment's trailing rest as its own line" do
    workout = Workout.create!(name: 'CF-260825', score_type: :rep)
    segment = workout.segments.create!(name: 'On a 3-minute clock', time_seconds: 180, rest_seconds: 60, position: 1)
    segment.exercises.create!(movement: movements(:run), position: 1, distance: 400, distance_unit: :meter)

    get workout_url(workout)

    assert_select 'li', text: 'Rest 1 minute'
  end

  test 'shows a repeated total-reps group once under a rounds objective' do
    workout = Workout.create!(name: 'CF-260825', score_type: :rep)
    2.times do |round|
      %i[pullup pushup squat].each_with_index do |movement, block|
        segment = workout.segments.create!(name: 'On a 3-minute clock', time_seconds: 180, rest_seconds: 60,
                                           position: (round * 3) + block + 1)
        segment.exercises.create!(movement: movements(:run), position: 1, distance: 400, distance_unit: :meter)
        segment.exercises.create!(movement: movements(movement), position: 2, reps: 0)
      end
    end

    get workout_url(workout)

    assert_select '.workout-objective', text: '2 rounds for total reps of'
    assert_select 'li', text: 'AMRAP in 3:00', count: 3
  end

  test 'collapses a set-based lifting workout into a for-load rep-scheme line' do
    get workout_url(workouts(:back_squat_5x5))

    assert_select 'p', text: 'For load'
    assert_select 'li', text: '5-5-5-5-5 Back Squat'
    assert_select 'li', text: '5 Back Squat', count: 0
  end

  test 'should get edit' do
    get edit_workout_url(@workout)
    assert_response :success
    assert_select 'trix-editor'
    assert_select 'a[href=?]', edit_unstructured_workout_path(@workout)
  end

  test 'does not label collapsed nameless segments as flat sequences' do
    get edit_workout_url(workouts(:murph))

    assert_response :success
    assert_select '.segment-summary__text', text: 'Flat sequence', count: 0
    assert_select '.segment-summary__text', text: '', count: 1
  end

  test 'should update workout' do
    patch workout_url(@workout), params: { workout: {
      name: @workout.name,
      notes: '<div>Break up the pull-ups early.</div>'
    } }

    assert_redirected_to workout_url(@workout)
    assert_equal 'Break up the pull-ups early.', @workout.reload.notes.to_plain_text.strip
  end

  test 'update persists the intended stimulus and stamps its source authored' do
    patch workout_url(@workout), params: { workout: {
      name: @workout.name, score_type: @workout.score_type,
      intended_stimulus_notes: 'Sprint the thrusters; keep the pull-ups in big sets.',
      stimulus_range_low: 180, stimulus_range_high: 300,
      segments_attributes: {
        '0' => { id: @workout.segments.first.id, position: 1, interval_scheme: '21-15-9', exercises_attributes: {
          '0' => { id: exercises(:fran_thruster).id, movement_id: movements(:thruster).id, position: 1,
                   stimulus_loading: 'moderate', stimulus_sets_max: 1, stimulus_duration_max: '' }
        } }
      }
    } }

    assert_redirected_to workout_url(@workout)
    assert_equal [180, 300, 'authored'],
                 @workout.reload.values_at(:stimulus_range_low, :stimulus_range_high, :stimulus_source)
    assert_equal 'Sprint the thrusters; keep the pull-ups in big sets.', @workout.intended_stimulus_notes
    assert_equal %w[moderate authored],
                 exercises(:fran_thruster).reload.values_at(:stimulus_loading, :stimulus_source)
    assert_equal 1, exercises(:fran_thruster).stimulus_sets_max
    assert_nil exercises(:fran_thruster).stimulus_duration_max
  end

  test 'update leaves the stimulus source unset when no stimulus fields are submitted' do
    patch workout_url(@workout), params: { workout: { name: @workout.name, stimulus_range_low: '', stimulus_range_high: '' } }

    assert_redirected_to workout_url(@workout)
    assert_nil @workout.reload.stimulus_source
  end

  test 'submitting a blank interval field keeps a timed-rounds segment timed-rounds' do
    workout = Workout.create!(name: 'Timed Rounds Update Test', score_type: :time)
    segment = workout.segments.create!(rounds: 4, time_seconds: 1500, position: 1)

    # The builder form always submits interval_scheme now (see _segment_fields.html.slim);
    # an unfilled interval field arrives as "" here, the same way a real form submission
    # would, not just via the client-side "Done" button's local JS state.
    patch workout_url(workout), params: { workout: {
      name: workout.name,
      score_type: workout.score_type,
      segments_attributes: {
        '0' => { id: segment.id, position: 1, rounds: 4, time_seconds: 1500, interval_scheme: '' }
      }
    } }

    assert_redirected_to workout_url(workout)
    segment.reload
    assert_predicate segment, :timed_rounds?
    assert_not_predicate segment, :interval?
  end

  test 'should destroy workout' do
    assert_difference('Workout.count', -1) do
      delete workout_url(@workout)
    end

    assert_redirected_to workouts_url
  end

  private

  def stub_extractable_workout_response(name:, movement_name:)
    stub_llm_response(
      extractable: true, gap_reason: nil, name: name, score_type: 'time', rounds: nil, time: nil,
      interval: nil, time_cap: nil, ladder_step: nil, team_size: nil, notes: nil, segments: [],
      exercises: [exercise_payload(movement_name: movement_name, reps: 10)]
    )
  end

  def stub_unrepresentable_workout_response(reason)
    stub_llm_response(unrepresentable_workout_payload(reason))
  end

  def stub_llm_response(payload)
    stub_request(:post, 'https://api.anthropic.com/v1/messages').to_return(
      status: 200,
      headers: { 'Content-Type' => 'application/json' },
      body: {
        id: 'msg_stub_001',
        type: 'message',
        role: 'assistant',
        model: 'claude-haiku-4-5',
        content: [{ type: 'text', text: payload.to_json }],
        stop_reason: 'end_turn',
        usage: { input_tokens: 100, output_tokens: 50 }
      }.to_json
    )
  end

  def unrepresentable_workout_payload(reason)
    {
      extractable: false, gap_reason: reason, name: nil, score_type: nil, rounds: nil, time: nil,
      interval: nil, time_cap: nil, ladder_step: nil, team_size: nil, notes: nil, segments: [], exercises: []
    }
  end

  def exercise_payload(overrides)
    {
      movement_name: nil, reps: nil, duration_seconds: nil, load: nil, female_load: nil, male_load: nil,
      implement_count: nil, distance: nil, female_distance: nil, male_distance: nil, distance_unit: nil,
      distance_units_per_rep: nil, calories: nil, female_calories: nil, male_calories: nil,
      ladder_step_every: nil, ladder_exempt: nil
    }.merge(overrides)
  end

  def count_matching_queries(patterns, &)
    counts = patterns.transform_values { 0 }
    callback = lambda do |_name, _started, _finished, _unique_id, payload|
      next if payload[:cached] || payload[:name] == 'SCHEMA'

      patterns.each { |name, pattern| counts[name] += 1 if payload[:sql].match?(pattern) }
    end

    ActiveSupport::Notifications.subscribed(callback, 'sql.active_record', &)

    counts
  end

  def relative_load_workout_params
    {
      name: 'Relative Load Workout',
      score_type: :time,
      segments_attributes: {
        '0' => { position: 1, exercises_attributes: {
          '0' => { movement_id: movements(:deadlift).id, position: 1, reps: 1,
                   load_percent: 150, load_percent_of: 'body_weight' }
        } }
      }
    }
  end
end
