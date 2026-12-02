import Config

config :dgs, Oban, testing: :manual
config :dgs, token_signing_secret: "f7DsYZiSfHv2FFevgvETJK/f4FdV8Ryw"
config :bcrypt_elixir, log_rounds: 1

config :ash,
  policies: [show_policy_breakdowns?: true],
  keyset_signing_secret: "b+8Vf1oCTOBNfoF0pNFnQCx82SLSO5eJtFMpbqGGcJA",
  disable_async?: true

# Configure your database
#
# The MIX_TEST_PARTITION environment variable can be used
# to provide built-in test partitioning in CI environment.
# Run `mix help test` for more information.
config :dgs, Dgs.Repo,
  username: "postgres",
  password: "postgres",
  hostname: "localhost",
  database: "dgs_test#{System.get_env("MIX_TEST_PARTITION")}",
  pool: Ecto.Adapters.SQL.Sandbox,
  pool_size: System.schedulers_online() * 2

# We don't run a server during test. If one is required,
# you can enable the server option below.
config :dgs, DgsWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: 4002],
  secret_key_base: "xRow2JljYxsv15bu7+9xrHWwKSNjSobqCPpItNcwWv2v4KvMwijM8IGPmcPMaFxr",
  server: false

# In test we don't send emails
config :dgs, Dgs.Mailer, adapter: Swoosh.Adapters.Test

# Disable swoosh api client as it is only required for production adapters
config :swoosh, :api_client, false

# Print only warnings and errors during test
config :logger, level: :warning

# Initialize plugs at runtime for faster test compilation
config :phoenix, :plug_init_mode, :runtime

# Enable helpful, but potentially expensive runtime checks
config :phoenix_live_view,
  enable_expensive_runtime_checks: true

# Sort query params output of verified routes for robust url comparisons
config :phoenix,
  sort_verified_routes_query_params: true
