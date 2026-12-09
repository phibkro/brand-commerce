import Config

if config_env() == :prod do
  host = System.get_env("PHX_HOST") || System.get_env("RENDER_EXTERNAL_HOSTNAME") || "localhost"
  port = String.to_integer(System.get_env("PORT") || "4000")
  secret = System.fetch_env!("SECRET_KEY_BASE")

  config :ferrum, FerrumWeb.Endpoint,
    server: true,
    url: [host: host, scheme: "https", port: 443],
    http: [ip: {0, 0, 0, 0}, port: port],
    secret_key_base: secret,
    check_origin: ["https://#{host}"]
end
