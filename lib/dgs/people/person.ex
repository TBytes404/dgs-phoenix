defmodule Dgs.People.Person do
  use Ash.Resource,
    otp_app: :dgs,
    domain: Dgs.People,
    data_layer: AshPostgres.DataLayer,
    extensions: [MishkaGervaz.Resource]

  postgres do
    table "people"
    repo Dgs.Repo

    check_constraints do
      check_constraint :phone, "people_phone_10_digits",
        check: "phone ~ '^[0-9]{10}$'",
        message: "must be 10 digits"

      check_constraint :pincode, "people_pincode_6_digits",
        check: "pincode IS NULL OR pincode ~ '^[0-9]{6}$'",
        message: "must be 6 digits"

      check_constraint :aadhaar_last4, "people_aadhaar_last4_4_digits",
        check: "aadhaar_last4 ~ '^[0-9]{4}$'",
        message: "must be 4 digits"
    end

    custom_indexes do
      index [:phone]
      index [:fullname, :date_of_birth, :aadhaar_last4]
    end
  end

  mishka_gervaz do
    table do
      identity do
        name :people
        route "/admin/people"
      end

      columns do
        default_sort inserted_at: :desc

        column :fullname, sortable: true
        column :phone
        column :date_of_birth, sortable: true
        column :address

        column :pincode do
          label "PIN"
        end

        column :aadhaar_last4 do
          label "Aadhaar"
          format fn value -> "•••• " <> to_string(value) end
        end

        column :inserted_at, sortable: true
      end

      filters do
        filter :search, :text, fields: [:fullname, :phone]
      end

      row_actions do
        action :edit, type: :link
      end

      url_sync do
        mode :read_only
        params [:filters, :sort, :page, :search]
        prefix "people"
      end

      empty_state message: "No people yet",
                  icon: "hero-users",
                  action_label: "Add person",
                  action_path: "/admin/people/new",
                  action_icon: "hero-plus"
    end

    form do
      identity do
        name :person_form
        route "/admin/people"
      end

      fields do
        field :fullname do
          required true

          ui do
            label "Full name"
            placeholder "As written on their ID"
            span 2
          end
        end

        field :phone do
          required true

          ui do
            label "Phone"
            placeholder "10-digit mobile number"
          end
        end

        field :date_of_birth do
          required true
          max fn -> Date.utc_today() end

          ui do
            label "Date of birth"
            span 2
          end
        end

        field :aadhaar_last4 do
          required true

          ui do
            label "Aadhaar (last 4)"
            placeholder "1234"
            description "Only the last four digits are stored."
          end
        end

        field :address, :textarea do
          ui do
            label "Address"
            placeholder "House, street, area"
            rows 3
            span 2
          end
        end

        field :landmark do
          ui do
            label "Landmark"
            placeholder "Near temple, opposite school…"
            span 2
          end
        end

        field :pincode do
          ui do
            label "PIN code"
            placeholder "6-digit PIN"
          end
        end
      end

      groups do
        group :identity do
          fields [:fullname, :phone, :date_of_birth, :aadhaar_last4]

          ui do
            label "Identity"
          end
        end

        group :address do
          fields [:address, :landmark, :pincode]

          ui do
            label "Address"
          end
        end
      end

      submit do
        create label: "Add person"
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

      accept [
        :fullname,
        :address,
        :landmark,
        :pincode,
        :phone,
        :date_of_birth,
        :aadhaar_last4
      ]
    end

    update :update do
      primary? true

      accept [
        :fullname,
        :address,
        :landmark,
        :pincode,
        :phone,
        :date_of_birth,
        :aadhaar_last4
      ]
    end
  end

  attributes do
    uuid_primary_key :id

    attribute :fullname, :string do
      public? true
      allow_nil? false
      constraints min_length: 1, max_length: 200
    end

    attribute :address, :string, public?: true

    attribute :landmark, :string, public?: true

    attribute :pincode, :string do
      public? true
      constraints match: ~r/^\d{6}$/
    end

    attribute :phone, :string do
      public? true
      allow_nil? false
      constraints match: ~r/^\d{10}$/
    end

    attribute :date_of_birth, :date do
      public? true
      allow_nil? false
    end

    attribute :aadhaar_last4, :string do
      public? true
      allow_nil? false
      sensitive? true
      constraints match: ~r/^\d{4}$/
    end

    timestamps()
  end
end
