defmodule DgsWeb.PageController do
  use DgsWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
