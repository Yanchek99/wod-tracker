# frozen_string_literal: true

# The markup and classes of every form field. The form-* and input-group classes are defined in
# app/assets/stylesheets/forms.css.
SimpleForm.setup do |config|
  config.button_class = 'btn'
  config.boolean_label_class = 'form-check-label'
  config.label_text = ->(label, required, _explicit_label) { "#{label} #{required}" }
  config.boolean_style = :inline
  config.item_wrapper_tag = :div
  config.include_default_input_wrapper_class = false
  config.error_notification_class = 'alert alert-danger'
  config.error_method = :to_sentence

  config.wrappers :vertical_form, class: 'mb-4' do |b|
    b.use :html5
    b.use :placeholder
    b.optional :maxlength
    b.optional :minlength
    b.optional :pattern
    b.optional :min_max
    b.optional :readonly
    b.use :label, class: 'form-label'
    b.use :input, class: 'form-control', error_class: 'is-invalid', valid_class: 'is-valid'
    b.use :full_error, wrap_with: { class: 'invalid-feedback' }
    b.use :hint, wrap_with: { class: 'form-text' }
  end

  config.wrappers :vertical_boolean, tag: 'fieldset', class: 'mb-4' do |b|
    b.use :html5
    b.optional :readonly
    b.wrapper :form_check_wrapper, class: 'form-check' do |bb|
      bb.use :input, class: 'form-check-input', error_class: 'is-invalid', valid_class: 'is-valid'
      bb.use :label, class: 'form-check-label'
      bb.use :full_error, wrap_with: { class: 'invalid-feedback' }
      bb.use :hint, wrap_with: { class: 'form-text' }
    end
  end

  config.wrappers :vertical_select, class: 'mb-4' do |b|
    b.use :html5
    b.optional :readonly
    b.use :label, class: 'form-label'
    b.use :input, class: 'form-select', error_class: 'is-invalid'
    b.use :full_error, wrap_with: { class: 'invalid-feedback' }
    b.use :hint, wrap_with: { class: 'form-text' }
  end

  # Dates and times: one select per part, side by side.
  config.wrappers :vertical_multi_select, class: 'mb-4' do |b|
    b.use :html5
    b.optional :readonly
    b.use :label, class: 'form-label'
    b.wrapper class: 'flex justify-between items-center' do |ba|
      ba.use :input, class: 'form-select mx-1', error_class: 'is-invalid', valid_class: 'is-valid'
    end
    b.use :full_error, wrap_with: { class: 'invalid-feedback block' }
    b.use :hint, wrap_with: { class: 'form-text' }
  end

  # A field with a unit joined to it; see app/inputs/group_input.rb.
  config.wrappers :input_group, class: 'mb-4' do |b|
    b.use :html5
    b.use :placeholder
    b.optional :maxlength
    b.optional :minlength
    b.optional :pattern
    b.optional :min_max
    b.optional :readonly
    b.use :label, class: 'form-label'
    b.wrapper :input_group_tag, class: 'input-group' do |ba|
      ba.optional :prepend
      ba.use :input, class: 'form-control'
      ba.optional :append
      ba.use :full_error
    end
    b.use :hint, wrap_with: { class: 'form-text' }
  end

  config.default_wrapper = :vertical_form
  config.wrapper_mappings = {
    boolean: :vertical_boolean,
    date: :vertical_multi_select,
    datetime: :vertical_multi_select,
    time: :vertical_multi_select,
    select: :vertical_select
  }
end
