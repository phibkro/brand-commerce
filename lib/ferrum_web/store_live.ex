defmodule FerrumWeb.StoreLive do
  use Phoenix.LiveView, layout: false
  alias Ferrum.{Store, Collections}
  @demo_enabled Application.compile_env(:ferrum, :demo_controls, false)

  def mount(_params, _session, socket) do
    if connected?(socket), do: :timer.send_interval(1000, :tick)
    now = DateTime.utc_now()
    {:ok, assign(socket, page: "home", collections: Collections.all(now), collection_id: "02", products: Store.products(), selected: nil, size: nil, color: "Black", image_index: 0, image_focus: false, tab: "Overview", category: "All", cart: %{}, cart_open: false, waitlist: MapSet.new(), interest: MapSet.new(), message: nil, now: now, offset: 0, automatic: true, demo_enabled: @demo_enabled, demo_open: false, control_id: "02")}
  end

  def handle_info(:tick, socket), do: {:noreply, assign(socket, :now, DateTime.utc_now())}
  def handle_params(params, _uri, socket) do
    socket = assign(socket, :image_focus, false)
    action = socket.assigns.live_action
    case action do
      :collection_detail ->
        case Collections.find(socket.assigns.collections, params["id"]) do
          nil -> {:noreply, redirect(socket, to: "/collections")}
          c -> {:noreply, assign(socket, page: "collection_detail", collection_id: c.id, tab: "Overview", selected: nil, message: nil)}
        end
      :product ->
        case Store.product(params["id"]) do
          nil -> {:noreply, redirect(socket, to: "/shop")}
          p -> {:noreply, assign(socket, page: "product", selected: p, size: nil, color: "Black", image_index: 0, message: nil)}
        end
      _ -> {:noreply, assign(socket, page: Atom.to_string(action), selected: nil, message: nil)}
    end
  end

  defp page_key(a) do
    case a.page do
      "product" -> "product-" <> a.selected.id
      "collection_detail" -> "collection-" <> a.collection_id
      page -> page
    end
  end

  def handle_event("tab", %{"tab" => tab}, socket) when tab in ["Overview", "Products", "Lookbook", "Materials"], do: {:noreply, assign(socket, :tab, tab)}
  def handle_event("category", %{"category" => category}, socket) when category in ~w(All Tops Bottoms Outerwear), do: {:noreply, assign(socket, :category, category)}
  def handle_event("product", %{"id" => id}, socket) do
    case Store.product(id) do
      nil -> {:noreply, socket}
      p -> {:noreply, assign(socket, page: "product", selected: p, size: nil, color: "Black", image_index: 0, message: nil)}
    end
  end
  def handle_event("size", %{"size" => size}, socket) when size in ~w(S M L XL XXL), do: {:noreply, assign(socket, :size, size)}
  def handle_event("color", %{"color" => color}, socket) when color in ["Black", "Graphite"], do: {:noreply, assign(socket, color: color, image_index: 0, message: nil)}
  def handle_event("image", %{"index" => index}, %{assigns: %{selected: %{id: id}, color: color}} = socket) do
    case Integer.parse(index) do
      {n, ""} when n >= 0 -> {:noreply, assign(socket, :image_index, min(n, length(Store.gallery(id, color)) - 1))}
      _ -> {:noreply, socket}
    end
  end
  def handle_event("image_step", %{"direction" => direction}, %{assigns: %{selected: %{id: id}, color: color, image_index: index}} = socket) when direction in ["next", "prev"] do
    delta = if direction == "next", do: 1, else: -1
    {:noreply, assign(socket, :image_index, Integer.mod(index + delta, length(Store.gallery(id, color))))}
  end
  def handle_event("open_image_focus", _, %{assigns: %{page: "product", selected: %{id: _}}} = socket), do: {:noreply, assign(socket, :image_focus, true)}
  def handle_event("close_image_focus", _, socket), do: {:noreply, assign(socket, :image_focus, false)}
  def handle_event("close_cart", _, %{assigns: %{image_focus: true}} = socket), do: {:noreply, socket}
  def handle_event("close_cart", _, socket), do: {:noreply, assign(socket, :cart_open, false)}
  def handle_event("cart", _, socket), do: {:noreply, assign(socket, :cart_open, !socket.assigns.cart_open)}
  def handle_event("add", _, %{assigns: %{selected: %{id: id}, size: size, color: color, cart: cart}} = socket) do
    case Store.add(cart, id, size, color, product_phase(socket.assigns)) do
      {:ok, cart} -> {:noreply, assign(socket, cart: cart, cart_open: true, message: nil)}
      {:error, :not_live} -> {:noreply, assign(socket, :message, "This collection is not currently available.")}
      {:error, _} -> {:noreply, assign(socket, :message, "Select a size, or check your quantity.")}
    end
  end
  def handle_event("remove", %{"id" => id, "size" => size, "color" => color}, socket), do: {:noreply, assign(socket, :cart, Store.remove(socket.assigns.cart, id, size, color))}
  def handle_event("join", %{"email" => email, "collection_id" => collection_id}, socket) do
    email = email |> String.trim() |> String.downcase()
    if Store.valid_email?(email) and Collections.find(socket.assigns.collections, collection_id) do
      a = socket.assigns
      interest = case {a.selected, a.size} do
        {%{id: id}, size} when not is_nil(size) -> MapSet.put(a.interest, {email, id, size, a.color})
        _ -> a.interest
      end
      {:noreply, assign(socket, waitlist: MapSet.put(a.waitlist, {email, collection_id}), interest: interest, message: "Registered for collection #{collection_id}. Demo only — no email sent.")}
    else
      {:noreply, assign(socket, :message, "Enter a valid email address.")}
    end
  end
  def handle_event("checkout", _, socket), do: {:noreply, assign(socket, :message, "Demo only — no order or payment was created.")}

  # The compile-time flag also gates server events; hiding the panel is not the only protection.
  def handle_event("demo_toggle", _, socket) when @demo_enabled, do: {:noreply, assign(socket, :demo_open, !socket.assigns.demo_open)}
  def handle_event("demo_collection", %{"id" => id}, socket) when @demo_enabled do
    if Collections.find(socket.assigns.collections, id), do: {:noreply, assign(socket, :control_id, id)}, else: {:noreply, socket}
  end
  def handle_event("demo_phase", %{"phase" => phase}, socket) when @demo_enabled and phase in ~w(teaser preview live archive) do
    a = socket.assigns
    {:noreply, assign(socket, collections: Collections.update(a.collections, a.control_id, %{phase: phase}), automatic: false)}
  end
  def handle_event("demo_auto", _, socket) when @demo_enabled, do: {:noreply, assign(socket, :automatic, !socket.assigns.automatic)}
  def handle_event("demo_offset", %{"days" => days}, socket) when @demo_enabled do
    case Integer.parse(days) do
      {n, ""} when n >= -365 and n <= 365 -> {:noreply, assign(socket, offset: n * 86400, automatic: true)}
      _ -> {:noreply, socket}
    end
  end
  def handle_event("demo_release", %{"release" => value}, socket) when @demo_enabled do
    case NaiveDateTime.from_iso8601(value <> if(String.length(value) == 16, do: ":00", else: "")) do
      {:ok, naive} ->
        release = DateTime.from_naive!(naive, "Etc/UTC")
        a = socket.assigns
        {:noreply, assign(socket, :collections, Collections.update(a.collections, a.control_id, %{release: release}))}
      _ -> {:noreply, assign(socket, :message, "Invalid release date.")}
    end
  end
  def handle_event("demo_reset", _, socket) when @demo_enabled, do: {:noreply, assign(socket, collections: Collections.all(socket.assigns.now), offset: 0, automatic: true, control_id: "02")}
  def handle_event("demo_clear", _, socket) when @demo_enabled, do: {:noreply, assign(socket, waitlist: MapSet.new(), interest: MapSet.new(), cart: %{}, message: nil)}
  def handle_event(_, _, socket), do: {:noreply, socket}

  defp drop_label("live"), do: "AVAILABLE"
  defp drop_label("teaser"), do: nil
  defp drop_label("preview"), do: "UPCOMING"
  defp drop_label("archive"), do: "ARCHIVED"

  defp release_context("teaser", _release), do: {"Release", "To be announced"}
  defp release_context("preview", release), do: {"Release", date(release)}
  defp release_context("live", _release), do: {"Status", "Available now"}
  defp release_context("archive", release), do: {"Released", date(release)}

  defp phase_note("teaser"), do: "Early signal — collection details are still being assembled."
  defp phase_note("preview"), do: "Upcoming release with sign-up open for announcements and early attention."
  defp phase_note("live"), do: "Open for purchase while current inventory lasts."
  defp phase_note("archive"), do: "Past collection retained as a reference archive and signal of the brand timeline."

  defp collection_cta("archive"), do: "VIEW ARCHIVE"
  defp collection_cta(_), do: "VIEW COLLECTION"

  defp waitlist_cta("preview"), do: "JOIN THE WAIT"
  defp waitlist_cta("teaser"), do: "GET NOTIFIED"
  defp waitlist_cta("archive"), do: "STAY INFORMED"
  defp waitlist_cta(_), do: "NOTIFY ME"

  defp clock(a), do: DateTime.add(a.now, a.offset, :second)
  defp phase(c, a), do: Collections.phase(c, clock(a), a.automatic)
  defp featured(a), do: Enum.max_by(a.collections, &DateTime.to_unix(&1.release))
  defp hero_image(_c), do: "hero-frontpage"
  defp collection(a), do: Collections.find(a.collections, a.collection_id)
  defp product_phase(a), do: phase(Collections.find(a.collections, "01"), a)
  defp controlled(a), do: Collections.find(a.collections, a.control_id)
  defp date(d), do: Calendar.strftime(d, "%d %b %Y · %H:%M UTC")
  defp countdown(release, now) do
    s = max(0, DateTime.diff(release, now, :second))
    [{div(s, 86400), "DAYS"}, {div(rem(s, 86400), 3600), "HRS"}, {div(rem(s, 3600), 60), "MIN"}, {rem(s, 60), "SEC"}]
  end
  embed_templates "store_live/*"
end
