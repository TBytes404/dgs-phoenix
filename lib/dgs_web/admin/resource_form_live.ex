defmodule DgsWeb.Admin.ResourceFormLive do
  @moduledoc """
  Full-page create and edit form for a master-data resource.

  The Gervaz form component owns validation and persistence, and reports back
  with `{:form_saved, mode, record}` or `{:form_cancelled, resource}`; this
  page turns those into navigation and flash messages.
  """

  use DgsWeb, :live_view

  alias DgsWeb.Admin.Resources
  alias MishkaGervaz.Resource.Info.Form, as: FormInfo

  @impl true
  def mount(%{"resource" => slug}, _session, socket) do
    case Resources.fetch(slug) do
      {:ok, entry} ->
        {:ok,
         socket
         |> assign(:slug, slug)
         |> assign(:entry, entry)
         |> assign(:resource, entry.resource)
         |> assign(:form_id, FormInfo.component_id(entry.resource))}

      :error ->
        {:ok, push_navigate(socket, to: ~p"/admin")}
    end
  end

  @impl true
  def handle_params(params, _uri, socket) do
    case socket.assigns.live_action do
      :new ->
        {:noreply,
         socket
         |> assign(:record_id, nil)
         |> assign(:page_title, "New #{socket.assigns.entry.singular}")
         |> assign(:page_description, new_description(socket.assigns.slug))}

      :edit ->
        case Ash.get(socket.assigns.resource, params["id"]) do
          {:ok, record} ->
            {:noreply,
             socket
             |> assign(:record_id, record.id)
             |> assign(:page_title, "Edit #{socket.assigns.entry.singular}")
             |> assign(:page_description, edit_description(socket.assigns.slug))}

          {:error, _error} ->
            socket =
              socket
              |> put_flash(:error, "#{socket.assigns.entry.singular} not found.")
              |> push_navigate(to: Resources.index_path(socket.assigns.slug))

            {:noreply, socket}
        end
    end
  end

  @impl true
  def handle_info({:form_saved, :create, _record}, socket) do
    {:noreply,
     socket
     |> put_flash(:info, "#{socket.assigns.entry.singular} added.")
     |> push_navigate(to: Resources.index_path(socket.assigns.slug))}
  end

  def handle_info({:form_saved, :update, _record}, socket) do
    {:noreply,
     socket
     |> put_flash(:info, "#{socket.assigns.entry.singular} saved.")
     |> push_navigate(to: Resources.index_path(socket.assigns.slug))}
  end

  def handle_info({:form_cancelled, _resource}, socket) do
    {:noreply, push_navigate(socket, to: Resources.index_path(socket.assigns.slug))}
  end

  def handle_info({:put_flash, kind, message}, socket) do
    {:noreply, put_flash(socket, kind, message)}
  end

  def handle_info(_message, socket), do: {:noreply, socket}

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
          navigate={Resources.index_path(@slug)}
          class="inline-flex items-center gap-2 rounded-xl border border-base-300 bg-base-100 px-3.5 py-2 text-sm font-semibold text-base-content/70 shadow-sm transition hover:bg-base-200 hover:text-base-content"
        >
          <.icon name="hero-arrow-left" class="size-4" /> Back to {@entry.plural}
        </.link>
      </:actions>

      <div class="gervaz-surface mx-auto w-full max-w-3xl rounded-2xl border border-base-300 bg-base-100 p-4 shadow-sm sm:p-6">
        <.live_component
          module={MishkaGervaz.Form.Web.Live}
          id={@form_id}
          resource={@resource}
          current_user={@current_user}
          record_id={@record_id}
        />
      </div>
    </Layouts.app>
    """
  end

  defp new_description("people") do
    "Add someone to the master list first; roles are attached afterwards."
  end

  defp new_description("customers") do
    "Pick an existing person and attach the customer role."
  end

  defp new_description("supervisors") do
    "Pick an existing person and attach the supervisor role."
  end

  defp new_description("agents") do
    "Pick an existing person, choose their supervisor, and attach the agent role."
  end

  defp new_description(_slug), do: nil

  defp edit_description("people"), do: "Update this person's identity and address details."
  defp edit_description("customers"), do: "Update this customer's reference or status."
  defp edit_description("supervisors"), do: "Update this supervisor's status."
  defp edit_description("agents"), do: "Update this agent's supervisor or status."
  defp edit_description(_slug), do: nil
end
