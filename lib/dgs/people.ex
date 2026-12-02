defmodule Dgs.People do
  use Ash.Domain,
    otp_app: :dgs

  resources do
    resource Dgs.People.Person
    resource Dgs.People.Customer
    resource Dgs.People.Supervisor
    resource Dgs.People.Agent
  end
end
