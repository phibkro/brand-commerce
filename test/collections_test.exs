defmodule Ferrum.CollectionsTest do
  use ExUnit.Case, async: true
  alias Ferrum.{Collections, Store}
  @now ~U[2026-12-09 12:00:00Z]
  test "initial collection index has an anticipated and a live release" do
    [next, current] = Collections.all(@now)
    assert next.id == "02"
    assert Collections.phase(next, @now, true) == "preview"
    assert Collections.phase(current, @now, true) == "live"
  end
  test "release boundary and archive boundary" do
    [c | _] = Collections.all(@now)
    assert Collections.phase(c, DateTime.add(c.release, -1, :second), true) == "preview"
    assert Collections.phase(c, c.release, true) == "live"
    assert Collections.phase(c, DateTime.add(c.release, 30 * 86400, :second), true) == "archive"
    assert Collections.phase(%{c | phase: "archive"}, @now, false) == "archive"
  end
  test "colour variants are distinct cart entries" do
    assert {:ok, cart} = Store.add(%{}, "tee", "M", "Black", "live")
    assert {:ok, cart} = Store.add(cart, "tee", "M", "Graphite", "live")
    assert map_size(cart) == 2
    assert Store.total(cart) == 698
    assert Store.remove(cart, "tee", "M", "Graphite") == %{{"tee", "M", "Black"} => 1}
    assert {:error, :invalid_variant} = Store.add(cart, "tee", "M", "Red", "live")
  end
end
