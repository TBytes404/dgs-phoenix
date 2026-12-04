defmodule Dgs.People do
  use Ash.Domain,
    otp_app: :dgs,
    extensions: [MishkaGervaz.Domain]

  mishka_gervaz do
    table do
      actor_key :current_user
      master_check fn user -> match?(%{role: :owner}, user) end
      ui_adapter MishkaGervaz.UIAdapters.Tailwind

      actions do
        read :read
        get :read
      end

      pagination do
        type :numbered
        page_size 20
        page_size_options [10, 20, 50]
      end
    end

    form do
      actor_key :current_user
      master_check fn user -> match?(%{role: :owner}, user) end
      ui_adapter MishkaGervaz.UIAdapters.Tailwind

      actions do
        create :create
        update :update
        read :read
      end
    end
  end

  resources do
    resource Dgs.People.Person
    resource Dgs.People.Customer
    resource Dgs.People.Supervisor
    resource Dgs.People.Agent
  end
end
