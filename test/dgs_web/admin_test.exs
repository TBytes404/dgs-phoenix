defmodule DgsWeb.AdminTest do
  use DgsWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  alias Dgs.People.{Agent, Customer, Person, Supervisor}

  @person %{
    fullname: "Nadia Sharma",
    phone: "9000000001",
    date_of_birth: ~D[1992-03-04],
    aadhaar_last4: "4321"
  }

  defp create_person(attrs \\ %{}) do
    Person
    |> Ash.Changeset.for_create(:create, Map.merge(@person, attrs))
    |> Ash.create!()
  end

  describe "admin access" do
    test "redirects anonymous visitors to sign in", %{conn: conn} do
      assert {:error, {:redirect, %{to: "/sign-in"}}} = live(conn, ~p"/admin")
    end

    test "redirects supervisors away from the admin area", %{conn: conn} do
      {conn, _user} = log_in_owner(conn, %{role: :supervisor})

      assert {:error, {:redirect, %{to: "/"}}} = live(conn, ~p"/admin")
    end

    test "renders the overview for an owner", %{conn: conn} do
      {conn, _user} = log_in_owner(conn)

      {:ok, view, html} = live(conn, ~p"/admin")

      assert html =~ "Overview"
      assert has_element?(view, "#flash-group")
      assert has_element?(view, "a[href='/admin/people']")
    end
  end

  describe "people table" do
    test "lists people with masked Aadhaar", %{conn: conn} do
      person = create_person()
      {conn, _user} = log_in_owner(conn)

      {:ok, view, _html} = live(conn, ~p"/admin/people")

      html = render_async(view)
      assert has_element?(view, "#people_people_stream")
      assert html =~ person.fullname
      assert html =~ "•••• 4321"
    end

    test "navigates to the create form", %{conn: conn} do
      {conn, _user} = log_in_owner(conn)

      {:ok, view, _html} = live(conn, ~p"/admin/people/new")

      html = render_async(view)
      assert has_element?(view, "#person_form-form")
      assert html =~ "Identity"
      assert html =~ "Address"
    end

    test "creates a person from the form", %{conn: conn} do
      {conn, _user} = log_in_owner(conn)

      {:ok, view, _html} = live(conn, ~p"/admin/people/new")
      render_async(view)

      html =
        view
        |> element("#person_form-form")
        |> render_submit(%{
          "form" => %{
            "fullname" => "Aarav Mehta",
            "phone" => "9000000002",
            "date_of_birth" => "1994-07-08",
            "aadhaar_last4" => "9876",
            "address" => "8, River Lane",
            "landmark" => "Near Clock Tower",
            "pincode" => "700003"
          }
        })

      refute html =~ "is invalid"
      assert_redirect(view, ~p"/admin/people")

      {:ok, index_view, _html} = live(conn, ~p"/admin/people")
      assert render_async(index_view) =~ "Aarav Mehta"

      assert [%Person{fullname: "Aarav Mehta"}] = Ash.read!(Person)
    end

    test "shows validation errors instead of saving", %{conn: conn} do
      {conn, _user} = log_in_owner(conn)

      {:ok, view, _html} = live(conn, ~p"/admin/people/new")
      render_async(view)

      html =
        view
        |> element("#person_form-form")
        |> render_submit(%{
          "form" => %{
            "fullname" => "",
            "phone" => "123",
            "date_of_birth" => "",
            "aadhaar_last4" => ""
          }
        })

      assert html =~ "person_form-field-fullname"
      assert Ash.read!(Person) == []
    end

    test "edits an existing person", %{conn: conn} do
      person = create_person()
      {conn, _user} = log_in_owner(conn)

      {:ok, view, _html} = live(conn, ~p"/admin/people/#{person.id}/edit")

      html = render_async(view)
      assert html =~ "Edit Person"
      assert html =~ person.fullname
    end
  end

  describe "role tables" do
    setup do
      supervisor_person =
        create_person(%{
          fullname: "Meera Iyer",
          phone: "9000000010",
          aadhaar_last4: "1111"
        })

      supervisor = Ash.create!(Supervisor, %{person_id: supervisor_person.id})

      customer_person =
        create_person(%{
          fullname: "Kabir Rao",
          phone: "9000000011",
          aadhaar_last4: "2222"
        })

      customer = Ash.create!(Customer, %{person_id: customer_person.id})

      agent_person =
        create_person(%{
          fullname: "Isha Nair",
          phone: "9000000012",
          aadhaar_last4: "3333"
        })

      agent =
        Ash.create!(Agent, %{
          person_id: agent_person.id,
          supervisor_id: supervisor.id,
          reference: "A-9001"
        })

      %{supervisor: supervisor, customer: customer, agent: agent}
    end

    test "customers index lists the person", %{conn: conn} do
      {conn, _user} = log_in_owner(conn)

      {:ok, view, _html} = live(conn, ~p"/admin/customers")
      html = render_async(view)

      assert html =~ "Kabir Rao"
    end

    test "supervisors index lists the person", %{conn: conn} do
      {conn, _user} = log_in_owner(conn)

      {:ok, view, _html} = live(conn, ~p"/admin/supervisors")

      assert render_async(view) =~ "Meera Iyer"
    end

    test "agents index lists the person, supervisor, and reference", %{conn: conn} do
      {conn, _user} = log_in_owner(conn)

      {:ok, view, _html} = live(conn, ~p"/admin/agents")
      render_async(view)

      assert has_element?(view, "#agents_agents_stream", "Isha Nair")
      assert has_element?(view, "#agents_agents_stream", "Meera Iyer")
      assert has_element?(view, "#agents_agents_stream", "A-9001")
    end

    test "unknown slugs fall back to the overview", %{conn: conn} do
      {conn, _user} = log_in_owner(conn)

      assert {:error, {:live_redirect, %{to: "/admin"}}} = live(conn, ~p"/admin/nonsense")
    end

    test "customer form offers existing people and creates the role", %{conn: conn} do
      person =
        create_person(%{fullname: "Devika Sen", phone: "9000000020", aadhaar_last4: "4444"})

      {conn, _user} = log_in_owner(conn)

      {:ok, view, _html} = live(conn, ~p"/admin/customers/new")
      html = render_async(view)

      assert html =~ "Devika Sen"
      assert html =~ "Select a person"

      view
      |> element("#customer_form-form")
      |> render_submit(%{
        "form" => %{"person_id" => person.id}
      })

      assert_redirect(view, ~p"/admin/customers")

      assert Enum.any?(Ash.read!(Customer), &(&1.person_id == person.id))
    end

    test "agent form offers supervisors", %{conn: conn, supervisor: supervisor} do
      {conn, _user} = log_in_owner(conn)

      {:ok, view, _html} = live(conn, ~p"/admin/agents/new")
      html = render_async(view)

      assert html =~ "Meera Iyer"
      assert html =~ "Select a supervisor"
      assert html =~ "Select a person"
      assert html =~ "Reference"
      assert supervisor.person_id
    end

    test "agent form creates the role with a reference", %{conn: conn, supervisor: supervisor} do
      person =
        create_person(%{fullname: "Rhea Kapoor", phone: "9000000030", aadhaar_last4: "5555"})

      {conn, _user} = log_in_owner(conn)

      {:ok, view, _html} = live(conn, ~p"/admin/agents/new")
      render_async(view)

      view
      |> element("#agent_form-form")
      |> render_submit(%{
        "form" => %{
          "person_id" => person.id,
          "supervisor_id" => supervisor.id,
          "reference" => "A-7777"
        }
      })

      assert_redirect(view, ~p"/admin/agents")

      assert Enum.any?(
               Ash.read!(Agent),
               &(&1.person_id == person.id and &1.reference == "A-7777")
             )
    end
  end
end
