# This file is responsible for configuring your application
# and its dependencies with the aid of the Config module.
#
# This configuration file is loaded before any dependency and
# is restricted to this project.

# General application configuration
import Config

config :accounting_engine,
  ecto_repos: [AccountingEngine.Repo],
  generators: [timestamp_type: :utc_datetime]

config :ex_cldr,
  default_backend: AccountingEngine.Cldr

config :accounting_engine, Oban,
  repo: AccountingEngine.Repo,
  plugins: [Oban.Plugins.Pruner],
  queues: [default: 10]


# Configure the endpoint
config :accounting_engine, AccountingEngineWeb.Endpoint,
  url: [host: "localhost"],
  adapter: Bandit.PhoenixAdapter,
  render_errors: [
    formats: [json: AccountingEngineWeb.ErrorJSON],
    layout: false
  ],
  pubsub_server: AccountingEngine.PubSub,
  live_view: [signing_salt: "DDJPidxX"]

# Configure the mailer
#
# By default it uses the "Local" adapter which stores the emails
# locally. You can see the emails in your browser, at "/dev/mailbox".
#
# For production it's recommended to configure a different adapter
# at the `config/runtime.exs`.
config :accounting_engine, AccountingEngine.Mailer, adapter: Swoosh.Adapters.Local

# Configure Elixir's Logger
config :logger, :default_formatter,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id]

# Use Jason for JSON parsing in Phoenix
config :phoenix, :json_library, Jason

# Import environment specific config. This must remain at the bottom
# of this file so it overrides the configuration defined above.
import_config "#{config_env()}.exs"
