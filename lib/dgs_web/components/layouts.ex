defmodule DgsWeb.Layouts do
  @moduledoc """
  This module holds layouts and related functionality
  used by your application.
  """
  use DgsWeb, :html

  alias DgsWeb.Admin.Resources

  # Embed all files in layouts/* within this module.
  # The default root.html.heex file contains the HTML
  # skeleton of your application, namely HTML headers
  # and other static content.
  embed_templates "layouts/*"

  @doc """
  Renders the admin shell: sidebar, top bar, page header and flash messages.

  ## Examples

      <Layouts.app flash={@flash} current_user={@current_user} active="people">
        <h1>Content</h1>
      </Layouts.app>

  """
  attr :flash, :map, required: true, doc: "the map of flash messages"
  attr :current_user, :map, required: true, doc: "the signed-in owner"
  attr :active, :string, default: nil, doc: "the active sidebar slug"
  attr :page_title, :string, default: nil
  attr :page_description, :string, default: nil
  slot :actions
  slot :inner_block, required: true

  def app(assigns) do
    assigns = assign(assigns, :nav_items, nav_items())

    ~H"""
    <div class="min-h-screen bg-base-200 text-base-content">
      <aside class="fixed inset-y-0 left-0 z-40 hidden w-64 flex-col border-r border-base-300 bg-base-100 lg:flex">
        <div class="flex h-16 items-center gap-3 border-b border-base-300 px-5">
          <div class="grid size-9 place-items-center rounded-xl bg-primary text-primary-content shadow-sm">
            <span class="text-sm font-black tracking-tight">D</span>
          </div>
          <div class="leading-tight">
            <p class="text-sm font-bold tracking-tight">DGS</p>
            <p class="text-[11px] font-medium text-base-content/50">Collections</p>
          </div>
        </div>

        <nav class="flex-1 space-y-1 overflow-y-auto px-3 py-4">
          <.nav_item
            slug="dashboard"
            path="/admin"
            label="Overview"
            icon="hero-squares-2x2"
            active={@active}
          />

          <p class="px-3 pb-1 pt-4 text-[10px] font-bold uppercase tracking-[0.14em] text-base-content/40">
            Master data
          </p>

          <.nav_item
            :for={item <- @nav_items}
            slug={item.slug}
            path={Resources.index_path(item.slug)}
            label={item.plural}
            icon={item.icon}
            active={@active}
          />
        </nav>

        <div class="border-t border-base-300 p-3">
          <div class="flex items-center gap-3 rounded-xl px-2 py-2">
            <div class="grid size-9 shrink-0 place-items-center rounded-full bg-base-200 text-xs font-bold uppercase text-base-content/70">
              {initial(@current_user)}
            </div>
            <div class="min-w-0 flex-1 leading-tight">
              <p class="truncate text-xs font-semibold">{@current_user.email}</p>
              <p class="text-[11px] font-medium capitalize text-base-content/50">
                {@current_user.role}
              </p>
            </div>
            <.link
              href={~p"/sign-out"}
              class="grid size-8 shrink-0 place-items-center rounded-lg text-base-content/50 transition-colors hover:bg-base-200 hover:text-base-content"
              title="Sign out"
            >
              <.icon name="hero-arrow-right-on-rectangle" class="size-4" />
            </.link>
          </div>
        </div>
      </aside>

      <div class="lg:pl-64">
        <header class="sticky top-0 z-30 border-b border-base-300 bg-base-100/90 backdrop-blur">
          <div class="flex h-16 items-center gap-3 px-4 sm:px-6 lg:px-8">
            <details class="relative lg:hidden">
              <summary class="grid size-9 cursor-pointer list-none place-items-center rounded-xl border border-base-300 bg-base-100 text-base-content/70 transition-colors hover:bg-base-200 [&::-webkit-details-marker]:hidden">
                <.icon name="hero-bars-3" class="size-5" />
              </summary>
              <div class="absolute left-0 top-12 z-50 w-64 rounded-2xl border border-base-300 bg-base-100 p-2 shadow-xl">
                <.nav_item
                  slug="dashboard"
                  path="/admin"
                  label="Overview"
                  icon="hero-squares-2x2"
                  active={@active}
                />
                <.nav_item
                  :for={item <- @nav_items}
                  slug={item.slug}
                  path={Resources.index_path(item.slug)}
                  label={item.plural}
                  icon={item.icon}
                  active={@active}
                />
                <.link
                  href={~p"/sign-out"}
                  class="mt-1 flex items-center gap-3 rounded-xl px-3 py-2.5 text-sm font-medium text-base-content/70 hover:bg-base-200"
                >
                  <.icon name="hero-arrow-right-on-rectangle" class="size-4" /> Sign out
                </.link>
              </div>
            </details>

            <div class="min-w-0">
              <p class="truncate text-sm font-semibold">{@page_title || "Overview"}</p>
              <p class="truncate text-[11px] text-base-content/50">DGS collections workspace</p>
            </div>

            <div class="ml-auto flex items-center gap-2">
              <.theme_toggle />
            </div>
          </div>
        </header>

        <main class="mx-auto w-full max-w-[1500px] px-4 py-6 sm:px-6 lg:px-8 lg:py-8">
          <div
            :if={@page_title}
            class="mb-6 flex flex-col gap-3 sm:flex-row sm:items-end sm:justify-between"
          >
            <div class="min-w-0">
              <h1 class="text-2xl font-bold tracking-tight text-base-content sm:text-3xl">
                {@page_title}
              </h1>
              <p :if={@page_description} class="mt-1 max-w-2xl text-sm text-base-content/60">
                {@page_description}
              </p>
            </div>
            <div :if={@actions != []} class="flex shrink-0 items-center gap-2">
              {render_slot(@actions)}
            </div>
          </div>

          {render_slot(@inner_block)}
        </main>
      </div>

      <.flash_group flash={@flash} />
    </div>
    """
  end

  attr :slug, :string, required: true
  attr :path, :string, required: true
  attr :label, :string, required: true
  attr :icon, :string, required: true
  attr :active, :string, default: nil

  defp nav_item(assigns) do
    ~H"""
    <.link
      navigate={@path}
      class={[
        "group flex items-center gap-3 rounded-xl px-3 py-2.5 text-sm font-medium transition-colors",
        if(@active == @slug,
          do: "bg-primary/10 text-primary",
          else: "text-base-content/70 hover:bg-base-200 hover:text-base-content"
        )
      ]}
    >
      <.icon name={@icon} class="size-[18px] shrink-0 opacity-80" />
      <span class="truncate">{@label}</span>
    </.link>
    """
  end

  defp nav_items do
    Enum.map(Resources.slugs(), fn slug ->
      {:ok, entry} = Resources.fetch(slug)
      Map.put(entry, :slug, slug)
    end)
  end

  defp initial(%{email: email}) when is_binary(email) do
    email |> String.first() |> to_string() |> String.upcase()
  end

  defp initial(_user), do: "D"

  @doc """
  Shows the flash group with standard titles and content.

  ## Examples

      <.flash_group flash={@flash} />
  """
  attr :flash, :map, required: true, doc: "the map of flash messages"
  attr :id, :string, default: "flash-group", doc: "the optional id of flash container"

  def flash_group(assigns) do
    ~H"""
    <div id={@id} aria-live="polite">
      <.flash kind={:info} flash={@flash} />
      <.flash kind={:error} flash={@flash} />

      <.flash
        id="client-error"
        kind={:error}
        title={gettext("We can't find the internet")}
        phx-disconnected={
          show(".phx-client-error #client-error")
          |> JS.remove_attribute("hidden", to: ".phx-client-error #client-error")
        }
        phx-connected={hide("#client-error") |> JS.set_attribute({"hidden", ""})}
        hidden
      >
        {gettext("Attempting to reconnect")}
        <.icon name="hero-arrow-path" class="ml-1 size-3 motion-safe:animate-spin" />
      </.flash>

      <.flash
        id="server-error"
        kind={:error}
        title={gettext("Something went wrong!")}
        phx-disconnected={
          show(".phx-server-error #server-error")
          |> JS.remove_attribute("hidden", to: ".phx-server-error #server-error")
        }
        phx-connected={hide("#server-error") |> JS.set_attribute({"hidden", ""})}
        hidden
      >
        {gettext("Attempting to reconnect")}
        <.icon name="hero-arrow-path" class="ml-1 size-3 motion-safe:animate-spin" />
      </.flash>
    </div>
    """
  end

  @doc """
  Provides dark vs light theme toggle based on themes defined in app.css.

  See <head> in root.html.heex which applies the theme before page load.
  """
  def theme_toggle(assigns) do
    ~H"""
    <div class="card relative flex flex-row items-center border-2 border-base-300 bg-base-300 rounded-full">
      <div class="absolute w-1/3 h-full rounded-full border-1 border-base-200 bg-base-100 brightness-200 left-0 [[data-theme=light]_&]:left-1/3 [[data-theme=dark]_&]:left-2/3 [[data-theme-source=system]_&]:!left-0 transition-[left]" />

      <button
        class="flex p-2 cursor-pointer w-1/3"
        phx-click={JS.dispatch("phx:set-theme")}
        data-phx-theme="system"
      >
        <.icon name="hero-computer-desktop-micro" class="size-4 opacity-75 hover:opacity-100" />
      </button>

      <button
        class="flex p-2 cursor-pointer w-1/3"
        phx-click={JS.dispatch("phx:set-theme")}
        data-phx-theme="light"
      >
        <.icon name="hero-sun-micro" class="size-4 opacity-75 hover:opacity-100" />
      </button>

      <button
        class="flex p-2 cursor-pointer w-1/3"
        phx-click={JS.dispatch("phx:set-theme")}
        data-phx-theme="dark"
      >
        <.icon name="hero-moon-micro" class="size-4 opacity-75 hover:opacity-100" />
      </button>
    </div>
    """
  end
end
