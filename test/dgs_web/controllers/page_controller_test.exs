defmodule DgsWeb.PageControllerTest do
  use DgsWeb.ConnCase

  test "GET / sends visitors to the admin area", %{conn: conn} do
    conn = get(conn, ~p"/")

    assert redirected_to(conn) == ~p"/admin"
  end
end
