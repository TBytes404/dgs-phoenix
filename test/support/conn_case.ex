defmodule DgsWeb.ConnCase do
  @moduledoc """
  This module defines the test case to be used by
  tests that require setting up a connection.

  Such tests rely on `Phoenix.ConnTest` and also
  import other functionality to make it easier
  to build common data structures and query the data layer.

  Finally, if the test case interacts with the database,
  we enable the SQL sandbox, so changes done to the database
  are reverted at the end of every test. If you are using
  PostgreSQL, you can even run database tests asynchronously
  by setting `use DgsWeb.ConnCase, async: true`, although
  this option is not recommended for other databases.
  """

  use ExUnit.CaseTemplate

  using do
    quote do
      # The default endpoint for testing
      @endpoint DgsWeb.Endpoint

      use DgsWeb, :verified_routes

      # Import conveniences for testing with connections
      import Plug.Conn
      import Phoenix.ConnTest
      import DgsWeb.ConnCase
    end
  end

  setup tags do
    Dgs.DataCase.setup_sandbox(tags)
    {:ok, conn: Phoenix.ConnTest.build_conn()}
  end

  @doc """
  Seeds a confirmed owner and puts their session token on the connection.
  """
  def log_in_owner(conn, attrs \\ %{}) do
    user = create_user(attrs)
    token = sign_in_token!(user)

    conn =
      conn
      |> Plug.Test.init_test_session(%{"user_token" => token})
      |> Phoenix.Controller.fetch_flash()

    {conn, user}
  end

  @doc "Seeds a confirmed user with the given role."
  def create_user(attrs \\ %{}) do
    email = Map.get(attrs, :email, "owner#{System.unique_integer([:positive])}@dgs.local")

    defaults = %{
      email: email,
      hashed_password: Bcrypt.hash_pwd_salt("owner12345"),
      confirmed_at: DateTime.utc_now(),
      role: :owner
    }

    Ash.Seed.seed!(Dgs.Accounts.User, Map.merge(defaults, attrs))
  end

  defp sign_in_token!(user) do
    Dgs.Accounts.User
    |> Ash.Query.for_read(:sign_in_with_password, %{
      email: to_string(user.email),
      password: "owner12345"
    })
    |> Ash.read_one!(authorize?: false)
    |> Map.fetch!(:__metadata__)
    |> Map.fetch!(:token)
  end
end
