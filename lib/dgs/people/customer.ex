defmodule Dgs.People.Customer do
  use Ash.Resource,
    otp_app: :dgs,
    domain: Dgs.People,
    data_layer: AshPostgres.DataLayer

  postgres do
    table "customers"
    repo Dgs.Repo

    references do
      reference :person, on_delete: :restrict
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
      accept [:person_id]
    end

    update :update do
      primary? true
      accept [:active, :defaulter]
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
