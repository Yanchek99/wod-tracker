require_relative 'boot'

require 'rails/all'

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module WodTracker
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 8.1

    # CSS is compiled ahead of time into app/assets/builds, so Sprockets should
    # serve it directly instead of reparsing it through Sass.
    config.assets.css_compressor = nil

    # Sass only compiles RailsAdmin's stylesheet. Its deprecation warnings are about
    # the gem's own SCSS, which the app can't change.
    config.sass.quiet_deps = true
    config.sass.silence_deprecations = ['import']

    config.active_storage.variant_processor = :disabled

    # Primary strategy for ScrapeCfWodJob to extract a Workout from a fetched CF WOD page.
    # The other strategy (:heuristic <-> :llm) is used as an automatic fallback if this one fails
    # to extract a workout -- see ScrapeCfWodJob::FALLBACKS.
    config.workout_parser = :llm

    # Please, add to the `ignore` list any other `lib` subdirectories that do
    # not contain `.rb` files, or that should not be reloaded or eager loaded.
    # Common ones are `templates`, `generators`, or `middleware`, for example.
    config.autoload_lib(ignore: %w[assets tasks])

    # Configuration for the application, engines, and railties goes here.
    #
    # These settings can be overridden in specific environments using the files
    # in config/environments, which are processed later.
    #
    # config.time_zone = "Central Time (US & Canada)"
    # config.eager_load_paths << Rails.root.join("extras")
  end
end
