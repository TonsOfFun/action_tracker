# Run the same local exercise after a minimal Rails boot.
require "rails"
require "active_record/railtie"
require "tmpdir"

Dir.mktmpdir("tracker") do |root|
  ENV["DATABASE_URL"] = "sqlite3::memory:"
  ENV["RAILS_ENV"] = "test"
  class TrackerDemo < Rails::Application
    config.load_defaults 8.1
    config.eager_load = false
    config.secret_key_base = "fixture-only-" * 8
    config.logger = Logger.new(File::NULL)
  end
  TrackerDemo.config.root = root
  TrackerDemo.initialize!
  require_relative "smoke"
end
