defmodule DgsWeb.Admin.ResourceIndexLive do
  @moduledoc """
  Renders the declarative Gervaz table for a master-data resource.

  The resource slug in the URL selects which Ash resource to draw; everything
  about the table — columns, filters, actions and pagination — comes from the
  resource's `mishka_gervaz` DSL.
  """

  use DgsWeb, :live_view

  alias DgsWeb.Admin.Resources
  alias MishkaGervaz.Table.Web.UrlSync

  @impl true
  def mount(%{"resource" => slug}, _session, socket) do
    case Resources.fetch(slug) do
      {:ok, entry} ->
        {:ok,
         socket
         |> assign(:slug, slug)
         |> assign(:entry, entry)
         |> assign(:resource, entry.resource)
         |> assign(:table_id, slug)
         |> assign(:url_state, nil)}

      :error ->
        {:ok, push_navigate(socket, to: ~p"/admin")}
    end
  end

  @impl true
  def handle_params(params, uri, socket) do
    url_state = UrlSync.decode(params, uri, socket.assigns.resource)

    {:noreply,
     socket
     |> assign(:url_state, url_state)
     |> assign(:page_title, socket.assigns.entry.plural)
     |> assign(:page_description, socket.assigns.entry.description)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app
      flash={@flash}
      current_user={@current_user}
      active={@slug}
      page_title={@page_title}
      page_description={@page_description}
    >
      <:actions>
        <.link
          navigate={Resources.new_path(@slug)}
          class="inline-flex items-center gap-2 rounded-xl bg-primary px-3.5 py-2 text-sm font-semibold text-primary-content shadow-sm transition hover:opacity-90"
        >
          <.icon name="hero-plus" class="size-4" /> New {@entry.singular}
        </.link>
      </:actions>

      <div class="gervaz-surface rounded-2xl border border-base-300 bg-base-100 p-3 shadow-sm sm:p-4">
        <.live_component
          module={MishkaGervaz.Table.Web.Live}
          id={@table_id}
          resource={@resource}
          current_user={@current_user}
          url_state={@url_state}
        />
      </div>
    </Layouts.app>
    """
  end
end
