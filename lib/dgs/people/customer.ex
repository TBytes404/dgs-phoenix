defmodule Dgs.People.Customer do
  use Ash.Resource,
    otp_app: :dgs,
    domain: Dgs.People,
    data_layer: AshPostgres.DataLayer,
    extensions: [MishkaGervaz.Resource]

  postgres do
    table "customers"
    repo Dgs.Repo

    references do
      reference :person, on_delete: :restrict
    end
  end

  mishka_gervaz do
    table do
      identity do
        name :customers
        route "/admin/customers"
      end

      columns do
        default_sort inserted_at: :desc

        column :person do
          source {:person, :fullname}
          label "Customer"
        end

        column :phone do
          source {:person, :phone}
          label "Phone"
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
            label "Customer"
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
        prefix "customers"
      end

      empty_state message: "No customers yet",
                  icon: "hero-user-group",
                  action_label: "Add customer",
                  action_path: "/admin/customers/new",
                  action_icon: "hero-plus"
    end

    form do
      identity do
        name :customer_form
        route "/admin/customers"
      end

      fields do
        field :person_id, :relation do
          required true
          show_on :create
          resource Dgs.People.Person
          display_field fn person -> "#{person.fullname} · #{person.phone}" end
          mode :static
          include_nil "Select a person"

          ui do
            label "Person"
            description "Create the person first, then attach the customer role here."
          end
        end

        field :reference do
          ui do
            label "Reference"
            placeholder "e.g. C-0001"
          end
        end

        field :active, :toggle do
          show_on :update

          ui do
            label "Active"
            note "Inactive customers are kept but hidden from day-to-day lists."
          end
        end
      end

      submit do
        create label: "Add customer"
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
      accept [:person_id, :reference]
    end

    update :update do
      primary? true
      accept [:active, :defaulter, :reference]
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

    # Kept for now. In the MVP this is recalculated from collections instead of
    # being edited by hand.
    attribute :defaulter, :boolean do
      public? true
      default false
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
