defmodule Dgs.People.Person do
  use Ash.Resource,
    otp_app: :dgs,
    domain: Dgs.People,
    data_layer: AshPostgres.DataLayer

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
