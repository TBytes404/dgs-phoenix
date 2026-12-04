defmodule DgsWeb.Admin.DashboardLive do
  @moduledoc """
  The owner's landing page inside `/admin`.

  It shows how much master data exists and what is coming next. Money screens
  will join it once the booking/payment model is confirmed.
  """

  use DgsWeb, :live_view

  alias Dgs.People.{Agent, Customer, Person, Supervisor}
  alias DgsWeb.Admin.Resources

  @impl true
  def mount(_params, _session, socket) do
    counts = %{
      people: Ash.count!(Person),
      customers: Ash.count!(Customer),
      supervisors: Ash.count!(Supervisor),
      agents: Ash.count!(Agent)
    }

    recent_people =
      Person
      |> Ash.Query.sort(inserted_at: :desc)
      |> Ash.read!()
      |> Enum.take(5)

    cards = [
      %{
        slug: "people",
        label: "People",
        value: counts.people,
        hint: "Everyone registered with DGS",
        icon: "hero-identification",
        accent: "bg-sky-50 text-sky-600"
      },
      %{
        slug: "customers",
        label: "Customers",
        value: counts.customers,
        hint: "People who book collections",
        icon: "hero-user-group",
        accent: "bg-emerald-50 text-emerald-600"
      },
      %{
        slug: "supervisors",
        label: "Supervisors",
        value: counts.supervisors,
        hint: "Oversee agents and sheets",
        icon: "hero-shield-check",
        accent: "bg-amber-50 text-amber-600"
      },
      %{
        slug: "agents",
        label: "Agents",
        value: counts.agents,
        hint: "Field collection agents",
        icon: "hero-user-plus",
        accent: "bg-violet-50 text-violet-600"
      }
    ]

    {:ok,
     socket
     |> assign(:active, "dashboard")
     |> assign(:page_title, "Overview")
     |> assign(:page_description, "Master data at a glance. Collections and payments come next.")
     |> assign(:cards, cards)
     |> assign(:recent_people, recent_people)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app
      flash={@flash}
      current_user={@current_user}
      active={@active}
      page_title={@page_title}
      page_description={@page_description}
    >
      <:actions>
        <.link
          navigate={Resources.new_path("people")}
          class="inline-flex items-center gap-2 rounded-xl bg-primary px-3.5 py-2 text-sm font-semibold text-primary-content shadow-sm transition hover:opacity-90"
        >
          <.icon name="hero-plus" class="size-4" /> Add person
        </.link>
      </:actions>

      <div class="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <.link
          :for={card <- @cards}
          navigate={Resources.index_path(card.slug)}
          class="group rounded-2xl border border-base-300 bg-base-100 p-5 shadow-sm transition hover:-translate-y-0.5 hover:border-primary/30 hover:shadow-md"
        >
          <div class="flex items-start justify-between gap-3">
            <div class={["grid size-10 place-items-center rounded-xl", card.accent]}>
              <.icon name={card.icon} class="size-5" />
            </div>
            <.icon
              name="hero-arrow-up-right"
              class="size-4 text-base-content/20 transition group-hover:text-primary"
            />
          </div>
          <p class="mt-4 text-3xl font-bold tracking-tight">{card.value}</p>
          <p class="mt-0.5 text-sm font-semibold">{card.label}</p>
          <p class="mt-1 text-xs text-base-content/50">{card.hint}</p>
        </.link>
      </div>

      <div class="mt-6 grid gap-4 lg:grid-cols-5">
        <section class="rounded-2xl border border-base-300 bg-base-100 shadow-sm lg:col-span-3">
          <div class="flex items-center justify-between gap-3 border-b border-base-300 px-5 py-4">
            <div>
              <h2 class="text-sm font-bold">Recently added people</h2>
              <p class="text-xs text-base-content/50">The newest records in the master list.</p>
            </div>
            <.link
              navigate={Resources.index_path("people")}
              class="text-xs font-semibold text-primary hover:underline"
            >
              View all
            </.link>
          </div>

          <div :if={@recent_people == []} class="px-5 py-10 text-center text-sm text-base-content/50">
            No people yet. Add the first person to get started.
          </div>

          <ul :if={@recent_people != []} class="divide-y divide-base-300">
            <li :for={person <- @recent_people} class="flex items-center gap-3 px-5 py-3.5">
              <div class="grid size-9 shrink-0 place-items-center rounded-full bg-base-200 text-xs font-bold uppercase text-base-content/60">
                {String.first(person.fullname)}
              </div>
              <div class="min-w-0 flex-1">
                <p class="truncate text-sm font-semibold">{person.fullname}</p>
                <p class="truncate text-xs text-base-content/50">{person.phone}</p>
              </div>
              <.link
                navigate={Resources.edit_path("people", person.id)}
                class="rounded-lg px-2.5 py-1.5 text-xs font-semibold text-base-content/60 transition hover:bg-base-200 hover:text-base-content"
              >
                Edit
              </.link>
            </li>
          </ul>
        </section>

        <section class="rounded-2xl border border-dashed border-base-300 bg-base-100/60 p-5 lg:col-span-2">
          <div class="grid size-10 place-items-center rounded-xl bg-base-200 text-base-content/50">
            <.icon name="hero-banknotes" class="size-5" />
          </div>
          <h2 class="mt-4 text-sm font-bold">Collections are next</h2>
          <p class="mt-1.5 text-sm leading-relaxed text-base-content/60">
            Bookings, installments, payments and handovers are intentionally left out of this
            milestone while the money model is confirmed.
          </p>
          <p class="mt-3 inline-flex items-center gap-1.5 rounded-full bg-base-200 px-2.5 py-1 text-[11px] font-semibold text-base-content/50">
            <span class="size-1.5 rounded-full bg-amber-500" /> Model pending
          </p>
        </section>
      </div>
    </Layouts.app>
    """
  end
end
