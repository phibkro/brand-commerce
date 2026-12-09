defmodule FerrumWeb.Endpoint do
  use Phoenix.Endpoint, otp_app: :ferrum
  @session_options [store: :cookie, key: "_ferrum", signing_salt: "demo-session", same_site: "Lax"]
  socket "/live", Phoenix.LiveView.Socket, websocket: [connect_info: [session: @session_options]]
  plug Plug.Logger, log: :debug
  plug Plug.Static, at: "/", from: :ferrum, gzip: false, only: ~w(assets images favicon.svg)
  plug Plug.Static, at: "/vendor/phoenix", from: {:phoenix, "priv/static"}, gzip: false
  plug Plug.Static, at: "/vendor/live_view", from: {:phoenix_live_view, "priv/static"}, gzip: false
  plug Plug.RequestId
  plug Plug.Parsers, parsers: [:urlencoded, :multipart, :json], pass: ["*/*"], json_decoder: Phoenix.json_library()
  plug Plug.Session, @session_options
  plug FerrumWeb.Router
end
