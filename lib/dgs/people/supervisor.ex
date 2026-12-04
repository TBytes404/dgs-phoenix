defmodule Dgs.People.Supervisor do
  use Ash.Resource,
    otp_app: :dgs,
    domain: Dgs.People,
    data_layer: AshPostgres.DataLayer,
    primary_read_warning?: false,
    extensions: [MishkaGervaz.Resource]

  postgres do
    table "supervisors"
    repo Dgs.Repo

    references do
      reference :person, on_delete: :restrict
    end
  end

  mishka_gervaz do
    table do
      identity do
        name :supervisors
        route "/admin/supervisors"
      end

      columns do
        default_sort inserted_at: :desc

        column :person do
          source {:person, :fullname}
          label "Supervisor"
        end

        column :phone do
          source {:person, :phone}
          label "Phone"
        end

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
        prefix "supervisors"
      end

      empty_state message: "No supervisors yet",
                  icon: "hero-shield-check",
                  action_label: "Add supervisor",
                  action_path: "/admin/supervisors/new",
                  action_icon: "hero-plus"
    end

    form do
      identity do
        name :supervisor_form
        route "/admin/supervisors"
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
            description "Create the person first, then attach the supervisor role here."
          end
        end

        field :active, :toggle do
          show_on :update

          ui do
            label "Active"
            note "Inactive supervisors are kept but hidden from day-to-day lists."
          end
        end
      end

      submit do
        create label: "Add supervisor"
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
    read :read do
      primary? true
      pagination offset?: true, keyset?: true, countable: true, required?: false
      prepare build(load: [:person])
    end

    create :create do
      primary? true
      accept [:person_id]
    end

    update :update do
      primary? true
      accept [:active]
    end
  end

  attributes do
    uuid_primary_key :id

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
  end

  identities do
    identity :unique_person, [:person_id]
  end
end
