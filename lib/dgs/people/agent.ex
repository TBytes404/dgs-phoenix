defmodule Dgs.People.Agent do
  use Ash.Resource,
    otp_app: :dgs,
    domain: Dgs.People,
    data_layer: AshPostgres.DataLayer

  postgres do
    table "agents"
    repo Dgs.Repo
  end

  code_interface do
    define :create, action: :create
    define :get, action: :read, get_by: [:id]
    define :list, action: :read
  end

  actions do
    default_accept :*
    defaults [:read, :create]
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

    belongs_to :supervisor, Dgs.People.Supervisor do
      public? true
      allow_nil? false
    end
  end

  identities do
    identity :unique_person, [:person_id]
  end
end
