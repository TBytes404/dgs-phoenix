# Seeds are idempotent: running them twice will not create duplicates.
#
# The owner account below is for local development only. Create the production
# owner through `mix dgs.create_owner` (or an equivalent task) instead.

require Ash.Query

alias Dgs.Accounts.User
alias Dgs.People.{Agent, Customer, Person, Supervisor}

owner_email = "owner@dgs.local"

owner =
  case Ash.read_one(Ash.Query.filter(User, email: owner_email), authorize?: false) do
    {:ok, nil} ->
      Ash.Seed.seed!(User, %{
        email: owner_email,
        hashed_password: Bcrypt.hash_pwd_salt("owner12345"),
        confirmed_at: DateTime.utc_now(),
        role: :owner
      })

    {:ok, user} ->
      user
  end

seed_person = fn phone, attrs ->
  case Ash.read_one(Ash.Query.filter(Person, phone: phone), authorize?: false) do
    {:ok, nil} -> Ash.Seed.seed!(Person, Map.put(attrs, :phone, phone))
    {:ok, person} -> person
  end
end

seed_customer = fn person ->
  case Ash.read_one(Ash.Query.filter(Customer, person_id: person.id), authorize?: false) do
    {:ok, nil} -> Ash.Seed.seed!(Customer, %{person_id: person.id})
    {:ok, customer} -> customer
  end
end

seed_supervisor = fn person ->
  case Ash.read_one(Ash.Query.filter(Supervisor, person_id: person.id), authorize?: false) do
    {:ok, nil} -> Ash.Seed.seed!(Supervisor, %{person_id: person.id})
    {:ok, supervisor} -> supervisor
  end
end

seed_agent = fn person, supervisor, reference ->
  case Ash.read_one(Ash.Query.filter(Agent, person_id: person.id), authorize?: false) do
    {:ok, nil} ->
      Ash.Seed.seed!(Agent, %{
        person_id: person.id,
        supervisor_id: supervisor.id,
        reference: reference
      })

    {:ok, agent} ->
      agent
  end
end

customer_person =
  seed_person.("9876543210", %{
    fullname: "Ravi Kumar",
    address: "12, Lake Road",
    landmark: "Near Ganesh Mandir",
    pincode: "700001",
    date_of_birth: ~D[1990-01-01],
    aadhaar_last4: "1234"
  })

supervisor_person =
  seed_person.("9876543211", %{
    fullname: "Sunita Devi",
    address: "5, Station Lane",
    landmark: "Opposite Post Office",
    pincode: "700002",
    date_of_birth: ~D[1985-06-15],
    aadhaar_last4: "5678"
  })

agent_person =
  seed_person.("9876543212", %{
    fullname: "Arjun Singh",
    address: "8, Market Street",
    landmark: "Beside Tea Stall",
    pincode: "700003",
    date_of_birth: ~D[1995-03-20],
    aadhaar_last4: "9012"
  })

customer = seed_customer.(customer_person)
supervisor = seed_supervisor.(supervisor_person)
agent = seed_agent.(agent_person, supervisor, "A-0001")

IO.puts("""
Seeded:
  owner       #{owner.email} / owner12345
  customer    #{customer_person.fullname}
  supervisor  #{supervisor_person.fullname}
  agent       #{agent_person.fullname} (#{agent.reference})
""")
