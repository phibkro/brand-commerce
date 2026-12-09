defmodule FerrumWeb.Layouts do
  use Phoenix.Component
  def root(assigns) do
    ~H"""
    <!DOCTYPE html>
    <html lang="en">
      <head>
        <meta charset="utf-8"/><meta name="viewport" content="width=device-width, initial-scale=1"/>
        <meta name="csrf-token" content={Plug.CSRFProtection.get_csrf_token()}/>
        <link rel="icon" type="image/svg+xml" href="/favicon.svg"/>
        <title>FERRUM — Strength in form</title>
        <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Orbitron:wght@400;500;600&amp;display=swap"/>
        <link rel="stylesheet" href="/assets/app.css"/>
        <script defer src="/vendor/phoenix/phoenix.js"></script>
        <script defer src="/vendor/live_view/phoenix_live_view.js"></script>
        <script defer src="/assets/app.js"></script>
      </head>
      <body>{@inner_content}</body>
    </html>
    """
  end
end
