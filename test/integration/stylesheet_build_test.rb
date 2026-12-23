require 'test_helper'

class StylesheetBuildTest < ActiveSupport::TestCase
  setup { @css = Rails.root.join('app/assets/builds/application.css').read }

  test 'tailwind theme supplies the design tokens' do
    assert @css.match?(/--color-brand:\s*#15803d/), 'Expected the built stylesheet to define --color-brand'
  end

  test 'nothing from bootstrap is left in the app styles' do
    assert_not @css.include?('--bs-'), 'Expected no Bootstrap variables in the built stylesheet'
  end
end
