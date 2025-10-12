require_relative "boot"

require "rails/all"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module EmailExtractor
  class Application < Rails::Application
    config.load_defaults 7.2
    config.autoload_lib(ignore: %w[assets tasks])

    # Configura o Active Job para usar Sidekiq
    config.active_job.queue_adapter = :sidekiq
    
    config.autoload_paths += %W(#{config.root}/lib)
  end
end
