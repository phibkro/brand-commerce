defmodule Ferrum.Collections do
  @moduledoc "Collection metadata and deterministic campaign phase calculations."
  def all(now) do
    [
      %{id: "02", title: "VECTOR", subtitle: "Movement, refined.", image: "vector-campaign", release: DateTime.add(now, 14 * 86400, :second), phase: "preview", description: "The next iteration: an exploration of direction, movement and form."},
      %{id: "01", title: "FOUNDATION", subtitle: "Strength in form.", image: "foundation-campaign", release: DateTime.add(now, -14 * 86400, :second), phase: "live", description: "A core system of training apparel, designed for general strength."}
    ]
  end
  def find(collections, id), do: Enum.find(collections, &(&1.id == id))
  def update(collections, id, attrs), do: Enum.map(collections, fn c -> if c.id == id, do: Map.merge(c, attrs), else: c end)
  def phase(c, now, automatic) do
    if automatic do
      seconds = DateTime.diff(c.release, now, :second)
      cond do
        seconds > 21 * 86400 -> "teaser"
        seconds > 0 -> "preview"
        seconds > -30 * 86400 -> "live"
        true -> "archive"
      end
    else
      c.phase
    end
  end
  def milestones(c) do
    [{"TEASER", -21}, {"REVEAL", -7}, {"RELEASE", 0}, {"ARCHIVE", 30}]
    |> Enum.map(fn {label, days} -> {label, DateTime.add(c.release, days * 86400, :second)} end)
  end
end
