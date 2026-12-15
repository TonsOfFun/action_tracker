# config/initializers/telemetry.rb in a Rails app without an existing SDK.
require "ruby_llm"
require "opentelemetry/sdk"
require "opentelemetry/exporter/otlp"

OpenTelemetry::SDK.configure { |c| c.service_name = "tracker" }
RubyLLM::OpenTelemetry.enable
