defmodule Ferrum.Store do
  @products [
    %{id: "hoodie", name: "FORM H–01", kind: "Foundation hoodie", price: 699, category: "Outerwear", image: "hoodie", description: "A relaxed silhouette for warm-ups and everyday movement."},
    %{id: "tee", name: "FORM T–01", kind: "Training tee", price: 349, category: "Tops", image: "tee", description: "A minimal training essential with a relaxed cut."},
    %{id: "pants", name: "FORM P–01", kind: "Utility pant", price: 549, category: "Bottoms", image: "pants", description: "A clean, functional silhouette for training and recovery."}
  ]
  def products, do: @products
  def product(id), do: Enum.find(@products, &(&1.id == id))
  def colors, do: ~w(Black Graphite)
  def gallery(id, color) do
    suffix = if color == "Graphite", do: "-graphite", else: ""
    case id do
      "hoodie" -> [id <> suffix, "hoodie-back", "hoodie-model"]
      "tee" -> [id <> suffix, "tee-back" <> suffix, "tee-model"]
      "pants" -> [id <> suffix, "pants-model"]
      _ -> [id <> suffix]
    end
  end
  def sizes, do: ~w(S M L XL XXL)
  def phases, do: ~w(teaser preview live archive)
  def add(cart, id, size, phase), do: add_variant(cart, id, size, "Black", phase, {id, size})
  def add(cart, id, size, color, phase), do: add_variant(cart, id, size, color, phase, {id, size, color})
  defp add_variant(cart, id, size, color, phase, key) do
    cond do
      phase != "live" -> {:error, :not_live}
      is_nil(product(id)) or size not in sizes() or color not in colors() -> {:error, :invalid_variant}
      Map.get(cart, key, 0) >= 5 -> {:error, :limit}
      true -> {:ok, Map.update(cart, key, 1, &(&1 + 1))}
    end
  end
  def remove(cart, id, size), do: remove_key(cart, {id, size})
  def remove(cart, id, size, color), do: remove_key(cart, {id, size, color})
  defp remove_key(cart, key) do
    case Map.get(cart, key, 0) do
      n when n > 1 -> Map.put(cart, key, n - 1)
      _ -> Map.delete(cart, key)
    end
  end
  def total(cart), do: Enum.reduce(cart, 0, fn {key, qty}, acc -> acc + product(elem(key, 0)).price * qty end)
  def count(cart), do: Enum.sum(Map.values(cart))
  def valid_email?(email) when is_binary(email), do: byte_size(email) <= 254 and Regex.match?(~r/^[^\s@]+@[^\s@]+\.[^\s@]+$/, email)
  def valid_email?(_), do: false
end
