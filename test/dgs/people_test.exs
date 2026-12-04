defmodule Dgs.PeopleTest do
  use Dgs.DataCase, async: true

  alias Dgs.People.{Agent, Customer, Person, Supervisor}

  @person %{
    fullname: "Test Person",
    phone: "9876543210",
    date_of_birth: ~D[1990-01-01],
    aadhaar_last4: "1234"
  }

  defp create_person(attrs \\ %{}) do
    Ash.create!(Person, Map.merge(@person, attrs))
  end

  defp create_supervisor do
    supervisor_person =
      create_person(%{phone: "9876543211", aadhaar_last4: "5678"})

    Ash.create!(Supervisor, %{person_id: supervisor_person.id})
  end

  describe "people" do
    test "creates a person with the required fields" do
      assert {:ok, person} = Ash.create(Person, @person)
      assert person.fullname == "Test Person"
      assert person.phone == "9876543210"
    end

    test "rejects a phone number that is not 10 digits" do
      assert {:error, %Ash.Error.Invalid{}} =
               Ash.create(Person, Map.put(@person, :phone, "12345"))
    end

    test "rejects a pincode that is not 6 digits" do
      assert {:error, %Ash.Error.Invalid{}} =
               Ash.create(Person, Map.put(@person, :pincode, "123"))
    end

    test "rejects an Aadhaar entry that is not 4 digits" do
      assert {:error, %Ash.Error.Invalid{}} =
               Ash.create(Person, Map.put(@person, :aadhaar_last4, "12"))
    end
  end

  describe "customer, supervisor and agent" do
    test "one person can only be one customer" do
      person = create_person()

      assert {:ok, _customer} = Ash.create(Customer, %{person_id: person.id})
      assert {:error, %Ash.Error.Invalid{}} = Ash.create(Customer, %{person_id: person.id})
    end

    test "one person can only be one supervisor" do
      person = create_person()

      assert {:ok, _supervisor} = Ash.create(Supervisor, %{person_id: person.id})
      assert {:error, %Ash.Error.Invalid{}} = Ash.create(Supervisor, %{person_id: person.id})
    end

    test "an agent needs a supervisor" do
      person = create_person()
      supervisor = create_supervisor()

      assert {:error, %Ash.Error.Invalid{}} = Ash.create(Agent, %{person_id: person.id})

      assert {:ok, agent} =
               Ash.create(Agent, %{person_id: person.id, supervisor_id: supervisor.id})

      assert agent.supervisor_id == supervisor.id
    end
  end

  describe "admin UI configuration" do
    test "every master-data resource declares a table, a form and routes" do
      resources = [
        {Person, "/admin/people"},
        {Customer, "/admin/customers"},
        {Supervisor, "/admin/supervisors"},
        {Agent, "/admin/agents"}
      ]

      for {resource, route} <- resources do
        table = MishkaGervaz.Resource.Info.Table.config(resource)
        form = MishkaGervaz.Resource.Info.Form.config(resource)

        assert table.identity.route == route
        assert table.source.actions.read == :read
        assert table.source.actions.get == :read
        assert table.columns.list != []

        assert form.source.actions.create == :create
        assert form.source.actions.update == :update
        assert form.source.actions.read == :read
        assert form.fields.list != []
      end
    end
  end
end
