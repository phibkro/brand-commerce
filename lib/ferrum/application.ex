defmodule Ferrum.Application do
  use Application
  def start(_type, _args) do
    Supervisor.start_link([{Phoenix.PubSub, name: Ferrum.PubSub}, FerrumWeb.Endpoint], strategy: :one_for_one, name: Ferrum.Supervisor)
  end
end
