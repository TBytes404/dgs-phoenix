defmodule Dgs.Release do
  @moduledoc """
  Used for executing DB release tasks when run in production without Mix
  installed.
  """
  require Ash.Query

  @app :dgs

  @doc """
  Creates the first owner account. Safe to run more than once.

      bin/dgs eval 'Dgs.Release.create_owner("owner@example.com", "a-strong-password")'
  """
  def create_owner(email, password) do
    load_app()

    {:ok, _, _} =
      Ecto.Migrator.with_repo(Dgs.Repo, fn _repo ->
        case Ash.read_one(
               Ash.Query.filter(Dgs.Accounts.User, email: email),
               authorize?: false
             ) do
          {:ok, nil} ->
            Ash.Seed.seed!(Dgs.Accounts.User, %{
              email: email,
              hashed_password: Bcrypt.hash_pwd_salt(password),
              confirmed_at: DateTime.utc_now(),
              role: :owner
            })

          {:ok, user} ->
            IO.puts("Owner #{user.email} already exists.")
            user

          {:error, error} ->
            raise error
        end
      end)

    :ok
  end

  def migrate do
    load_app()

    for repo <- repos() do
      {:ok, _, _} = Ecto.Migrator.with_repo(repo, &Ecto.Migrator.run(&1, :up, all: true))
    end
  end

  def rollback(repo, version) do
    load_app()
    {:ok, _, _} = Ecto.Migrator.with_repo(repo, &Ecto.Migrator.run(&1, :down, to: version))
  end

  defp repos do
    Application.fetch_env!(@app, :ecto_repos)
  end

  defp load_app do
    # Many platforms require SSL when connecting to the database
    Application.ensure_all_started(:ssl)
    Application.ensure_all_started(:bcrypt_elixir)
    Application.ensure_loaded(@app)
  end
end
