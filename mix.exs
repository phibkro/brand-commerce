defmodule Ferrum.MixProject do
  use Mix.Project
  def project do
    [app: :ferrum, version: "0.1.0", elixir: "~> 1.15", start_permanent: Mix.env() == :prod, deps: deps()]
  end
  def application, do: [mod: {Ferrum.Application, []}, extra_applications: [:logger, :runtime_tools]]
  defp deps do
    [{:phoenix, "~> 1.7.21"}, {:phoenix_live_view, "~> 1.0"}, {:phoenix_html, "~> 4.1"}, {:bandit, "~> 1.5"}, {:jason, "~> 1.4"}]
  end
end
