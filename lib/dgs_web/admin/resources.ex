defmodule DgsWeb.Admin.Resources do
  @moduledoc """
  Registry of the master-data resources exposed under `/admin`.

  Each entry maps a URL slug to its Ash resource and the copy the admin shell
  uses for navigation, page titles and empty states.
  """

  alias Dgs.People.{Agent, Customer, Person, Supervisor}

  @resources %{
    "people" => %{
      resource: Person,
      singular: "Person",
      plural: "People",
      description: "Everyone registered with DGS, before any role is attached.",
      icon: "hero-identification"
    },
    "customers" => %{
      resource: Customer,
      singular: "Customer",
      plural: "Customers",
      description: "People who book and pay for collections.",
      icon: "hero-user-group"
    },
    "supervisors" => %{
      resource: Supervisor,
      singular: "Supervisor",
      plural: "Supervisors",
      description: "People who oversee agents and receive printed sheets.",
      icon: "hero-shield-check"
    },
    "agents" => %{
      resource: Agent,
      singular: "Agent",
      plural: "Agents",
      description: "Field agents who collect payments for a supervisor.",
      icon: "hero-user-plus"
    }
  }

  @slugs Map.keys(@resources)

  @doc "Every resource entry, keyed by slug."
  @spec all() :: %{String.t() => map()}
  def all, do: @resources

  @doc "The ordered slugs used by the sidebar."
  @spec slugs() :: [String.t()]
  def slugs, do: ["people", "customers", "supervisors", "agents"]

  @doc "Fetch a resource entry by slug."
  @spec fetch(String.t()) :: {:ok, map()} | :error
  def fetch(slug) when slug in @slugs, do: {:ok, Map.fetch!(@resources, slug)}
  def fetch(_slug), do: :error

  @doc "The URL of a resource's index page."
  @spec index_path(String.t()) :: String.t()
  def index_path(slug), do: "/admin/#{slug}"

  @doc "The URL of a resource's create page."
  @spec new_path(String.t()) :: String.t()
  def new_path(slug), do: "/admin/#{slug}/new"

  @doc "The URL of a record's edit page."
  @spec edit_path(String.t(), String.t()) :: String.t()
  def edit_path(slug, id), do: "/admin/#{slug}/#{id}/edit"
end
