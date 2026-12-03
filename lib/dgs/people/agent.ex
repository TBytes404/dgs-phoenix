defmodule Dgs.People.Agent do
  use Ash.Resource,
    otp_app: :dgs,
    domain: Dgs.People,
    data_layer: AshPostgres.DataLayer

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
      accept [:person_id, :supervisor_id]
    end

    update :update do
      primary? true
      accept [:supervisor_id, :active]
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

    belongs_to :supervisor, Dgs.People.Supervisor do
      public? true
      allow_nil? false
    end
  end

  identities do
    identity :unique_person, [:person_id]
  end
end
