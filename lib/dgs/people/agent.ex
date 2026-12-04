defmodule Dgs.People.Agent do
  use Ash.Resource,
    otp_app: :dgs,
    domain: Dgs.People,
    data_layer: AshPostgres.DataLayer,
    extensions: [MishkaGervaz.Resource]

  postgres do
    table "agents"
    repo Dgs.Repo

    references do
      reference :person, on_delete: :restrict
      reference :supervisor, on_delete: :restrict
    end

    custom_indexes do
      index [:supervisor_id]
    end
  end

  mishka_gervaz do
    table do
      identity do
        name :agents
        route "/admin/agents"
      end

      columns do
        default_sort inserted_at: :desc

        column :person do
          source {:person, :fullname}
          label "Agent"
        end

        column :phone do
          source {:person, :phone}
          label "Phone"
        end

        column :supervisor do
          source {:supervisor, :person}
          label "Supervisor"

          format fn
            %{fullname: fullname} -> fullname
            _ -> nil
          end
        end

        column :reference

        column :active do
          ui do
            type :badge

            extra %{
              labels: %{"true" => "Active", "false" => "Inactive"},
              colors: %{
                "true" => "bg-emerald-50 text-emerald-700",
                "false" => "bg-slate-100 text-slate-500"
              },
              default_color: "bg-slate-100 text-slate-500"
            }
          end
        end

        column :inserted_at, sortable: true
      end

      filters do
        filter :person_id, :relation do
          resource Dgs.People.Person
          display_field fn person -> "#{person.fullname} · #{person.phone}" end
          search_field :fullname
          mode :search

          ui do
            label "Agent"
          end
        end

        filter :supervisor_id, :relation do
          resource Dgs.People.Supervisor

          display_field fn supervisor ->
            "#{supervisor.person.fullname} · #{supervisor.person.phone}"
          end

          search_field :fullname
          mode :search

          preload do
            always [:person]
          end

          ui do
            label "Supervisor"
          end
        end

        filter :active, :boolean do
          ui do
            label "Status"
          end
        end
      end

      row_actions do
        action :edit, type: :link
      end

      url_sync do
        mode :read_only
        params [:filters, :sort, :page, :search]
        prefix "agents"
      end

      empty_state message: "No agents yet",
                  icon: "hero-user-plus",
                  action_label: "Add agent",
                  action_path: "/admin/agents/new",
                  action_icon: "hero-plus"
    end

    form do
      identity do
        name :agent_form
        route "/admin/agents"
      end

      fields do
        field :person_id, :relation do
          required true
          show_on :create
          resource Dgs.People.Person
          display_field fn person -> "#{person.fullname} · #{person.phone}" end
          mode :search
          include_nil "Select a person"

          ui do
            label "Person"
            description "Create the person first, then attach the agent role here."
          end
        end

        field :supervisor_id, :relation do
          required true
          resource Dgs.People.Supervisor

          display_field fn supervisor ->
            "#{supervisor.person.fullname} · #{supervisor.person.phone}"
          end

          mode :search
          include_nil "Select a supervisor"

          load fn query, _state ->
            Ash.Query.load(query, :person)
          end

          ui do
            label "Supervisor"
          end
        end

        field :reference do
          ui do
            label "Reference"
            placeholder "e.g. A-0001"
          end
        end

        field :active, :toggle do
          show_on :update

          ui do
            label "Active"
            note "Inactive agents are kept but hidden from day-to-day lists."
          end
        end
      end

      submit do
        create label: "Add agent"
        update label: "Save changes"
        cancel label: "Cancel"
      end
    end
  end

  code_interface do
    define :create, action: :create
    define :update, action: :update
    define :get, action: :read, get_by: [:id]
    define :list, action: :read
  end

  actions do
    defaults [:read]

    create :create do
      primary? true
      accept [:person_id, :supervisor_id, :reference]
    end

    update :update do
      primary? true
      accept [:supervisor_id, :active, :reference]
    end
  end

  attributes do
    uuid_primary_key :id

    attribute :reference, :string, public?: true

    attribute :active, :boolean do
      public? true
      default true
      allow_nil? false
    end

    timestamps()
  end

  relationships do
    belongs_to :person, Dgs.People.Person do
      public? true
      allow_nil? false
    end

    belongs_to :supervisor, Dgs.People.Supervisor do
      public? true
      allow_nil? false
    end
  end

  identities do
    identity :unique_person, [:person_id]
  end
end
