require_relative "boot"

require "rails"
require "active_model/railtie"
require "active_job/railtie"
require "active_record/railtie"
require "active_storage/engine"
require "action_controller/railtie"
require "action_view/railtie"
require "rails/test_unit/railtie"

Bundler.require(*Rails.groups)

module EbookLibrary
  class Application < Rails::Application
    config.load_defaults 8.0

    # API-only app: no views, no cookies/sessions, no asset pipeline needed
    config.api_only = true

    # Where uploaded ebook files & covers live in dev (see config/storage.yml)
    config.active_storage.variant_processor = :mini_magick

    config.autoload_paths << Rails.root.join("app/serializers")
  end
end
