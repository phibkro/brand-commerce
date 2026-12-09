import Config
config :ferrum, FerrumWeb.Endpoint,
  url: [host: "localhost"],
  adapter: Bandit.PhoenixAdapter,
  http: [ip: {127, 0, 0, 1}, port: 4000],
  secret_key_base: String.duplicate("prototype-only-not-for-production-", 3),
  live_view: [signing_salt: "ferrum-demo"],
  render_errors: [formats: [html: FerrumWeb.ErrorHTML, json: FerrumWeb.ErrorJSON], layout: false],
  pubsub_server: Ferrum.PubSub
config :phoenix, :json_library, Jason

# Demo UI and its server-side event handlers are disabled outside development.
config :ferrum, demo_controls: config_env() == :dev
