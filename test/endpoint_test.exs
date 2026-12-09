defmodule FerrumWeb.EndpointTest do
  use ExUnit.Case, async: true
  import Phoenix.ConnTest
  @endpoint FerrumWeb.Endpoint

  test "home renders" do
    assert html_response(get(build_conn(), "/"), 200) =~ "FERRUM"
  end

  test "unknown routes return a proper 404" do
    assert html_response(get(build_conn(), "/not-a-route"), 404) =~ "Not Found"
  end

  test "missing static assets return a proper 404" do
    assert html_response(get(build_conn(), "/images/not-an-image.webp"), 404) =~ "Not Found"
  end

  test "favicon is served" do
    assert response(get(build_conn(), "/favicon.svg"), 200) =~ "<svg"
  end

  test "error rendering does not expose exception details" do
    assert FerrumWeb.ErrorHTML.render("500.html", %{reason: "secret"}) == "Internal Server Error"
    assert FerrumWeb.ErrorJSON.render("404.json", %{}) == %{errors: %{detail: "Not Found"}}
  end
  test "storefront pages support direct navigation" do
    for {path, text} <- [{"/shop", "SHOP"}, {"/collections", "COLLECTIONS"}, {"/collections/01", "FOUNDATION"}, {"/products/hoodie", "FORM H"}] do
      assert html_response(get(build_conn(), path), 200) =~ text
    end
  end

  test "journal is removed" do
    assert html_response(get(build_conn(), "/journal"), 404) =~ "Not Found"
  end
end
