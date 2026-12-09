defmodule FerrumWeb.Router do
  use Phoenix.Router
  import Phoenix.LiveView.Router
  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {FerrumWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end
  scope "/", FerrumWeb do
    pipe_through :browser
    live "/", StoreLive, :home
    live "/shop", StoreLive, :shop
    live "/collections", StoreLive, :collection
    live "/collections/:id", StoreLive, :collection_detail
    live "/products/:id", StoreLive, :product
    if Application.compile_env(:ferrum, :demo_controls, false) do
      live "/admin", StoreLive, :admin
    end
  end
end
