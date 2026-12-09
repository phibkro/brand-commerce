defmodule Ferrum.StoreTest do
  use ExUnit.Case, async: true
  alias Ferrum.Store
  test "only live drops permit purchases" do
    for phase <- ~w(teaser preview archive), do: assert(Store.add(%{}, "tee", "M", phase) == {:error, :not_live})
  end
  test "valid variants accumulate and remove correctly" do
    assert {:ok, cart} = Store.add(%{}, "tee", "M", "live")
    assert {:ok, cart} = Store.add(cart, "tee", "M", "live")
    assert Store.total(cart) == 698
    assert Store.count(cart) == 2
    assert Store.remove(Store.remove(cart, "tee", "M"), "tee", "M") == %{}
  end
  test "invalid variants cannot be purchased" do
    assert {:error, :invalid_variant} = Store.add(%{}, "invalid", "M", "live")
    assert {:error, :invalid_variant} = Store.add(%{}, "tee", nil, "live")
  end
  test "quantity bounded" do
    cart = %{{"tee", "M"} => 5}
    assert {:error, :limit} = Store.add(cart, "tee", "M", "live")
  end
  test "email validation" do
    assert Store.valid_email?("a@example.com")
    refute Store.valid_email?("not an email")
  end
end
