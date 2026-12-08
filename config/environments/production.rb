
require "active_support/core_ext/integer/time"

Rails.application.configure do
  # Settings specified here will take precedence over those in config/application.rb.

  # Code is not reloaded between requests.
  config.enable_reloading = false

  # Eager load code on boot.
  config.eager_load = true

  # Full error reports are disabled and caching is turned on.
  config.consider_all_requests_local = false
  config.action_controller.perform_caching = true

  # Require the Rails master key.
  config.require_master_key = true

  # Static assets.
  config.assets.compile = false

  # Active Storage.
  config.active_storage.service = :local

  # Force HTTPS behind the Render proxy.
  config.force_ssl = true

  # Log to STDOUT.
  config.logger = ActiveSupport::Logger.new(STDOUT)
    .tap { |logger| logger.formatter = ::Logger::Formatter.new }
    .then { |logger| ActiveSupport::TaggedLogging.new(logger) }

  config.log_tags = [:request_id]
  config.log_level = ENV.fetch("RAILS_LOG_LEVEL", "info")

  # Solid Queue.
  config.active_job.queue_adapter = :solid_queue
  config.solid_queue.connects_to = { database: { writing: :queue } }

  # Email configuration.
  config.action_mailer.perform_caching = false
  config.action_mailer.delivery_method = :smtp

  # Skip credential decryption during Docker asset precompilation.
  if ENV["SECRET_KEY_BASE_DUMMY"] == "1"
    gmail_username = ""
    gmail_password = ""
  else
    gmail_username = Rails.application.credentials.dig(:gmail, :username)
    gmail_password = Rails.application.credentials.dig(:gmail, :app_password).to_s.strip
  end

  config.action_mailer.smtp_settings = {
    address: "smtp.gmail.com",
    port: 587,
    domain: "gmail.com",
    user_name: gmail_username,
    password: gmail_password,
    authentication: :plain,
    enable_starttls_auto: true
  }

  config.action_mailer.raise_delivery_errors = true

  config.action_mailer.default_url_options = {
    host: "scribe-pass-5.onrender.com",
    protocol: "https"
  }

  # Locale fallbacks.
  config.i18n.fallbacks = true

  # Deprecations.
  config.active_support.report_deprecations = false

  # Do not dump schema after migrations.
  config.active_record.dump_schema_after_migration = false

  # Host authorization.
  # config.hosts = [
  #   "example.com",
  #   /.*\.example\.com/
  # ]
  # config.host_authorization = {
  #   exclude: ->(request) { request.path == "/up" }
  # }
end
