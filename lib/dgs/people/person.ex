defmodule Dgs.People.Person do
  use Ash.Resource,
    otp_app: :dgs,
    domain: Dgs.People,
    data_layer: AshPostgres.DataLayer

  postgres do
    table "people"
    repo Dgs.Repo
  end

  code_interface do
    define :create, action: :create
    define :update, action: :update
    define :get, action: :read, get_by: [:id]
    define :list, action: :read
  end

  actions do
    default_accept :*
    defaults [:read, :create, :update]
  end

  attributes do
    uuid_primary_key :id

    attribute :fullname, :string do
      public? true
      allow_nil? false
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
      constraints match: ~r/^\d{4}$/
    end

    timestamps()
  end
end
