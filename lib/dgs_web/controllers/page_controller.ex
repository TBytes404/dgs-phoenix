defmodule DgsWeb.PageController do
  use DgsWeb, :controller

  def home(conn, _params) do
    redirect(conn, to: "/admin")
  end
end
