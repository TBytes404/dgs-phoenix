defmodule DgsWeb.Router do
  use DgsWeb, :router

  import Oban.Web.Router
  use AshAuthentication.Phoenix.Router

  import AshAuthentication.Plug.Helpers

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {DgsWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
    plug :load_from_session
  end

  pipeline :api do
    plug :accepts, ["json"]
    plug :load_from_bearer
    plug :set_actor, :user
  end

  scope "/", DgsWeb do
    pipe_through :browser

    ash_authentication_live_session :authenticated_routes do
      # in each liveview, add one of the following at the top of the module:
      #
      # If an authenticated user must be present:
      # on_mount {DgsWeb.LiveUserAuth, :live_user_required}
      #
      # If an authenticated user *may* be present:
      # on_mount {DgsWeb.LiveUserAuth, :live_user_optional}
      #
      # If an authenticated user must *not* be present:
      # on_mount {DgsWeb.LiveUserAuth, :live_no_user}
    end
  end

  scope "/admin", DgsWeb.Admin do
    pipe_through :browser

    ash_authentication_live_session :admin_routes,
      on_mount: [
        {DgsWeb.LiveUserAuth, :live_user_required},
        {DgsWeb.LiveUserAuth, :require_owner}
      ] do
      live "/", DashboardLive, :index
      live "/:resource/new", ResourceFormLive, :new
      live "/:resource/:id/edit", ResourceFormLive, :edit
      live "/:resource", ResourceIndexLive, :index
    end
  end

  scope "/", DgsWeb do
    pipe_through :browser

    get "/", PageController, :home
    auth_routes AuthController, Dgs.Accounts.User, path: "/auth"

    sign_out_route AuthController, "/sign-out",
      overrides: [DgsWeb.AuthOverrides, AshAuthentication.Phoenix.Overrides.Default]

    # Remove these if you'd like to use your own authentication views
    sign_in_route reset_path: "/reset",
                  auth_routes_prefix: "/auth",
                  on_mount: [{DgsWeb.LiveUserAuth, :live_no_user}],
                  overrides: [DgsWeb.AuthOverrides, AshAuthentication.Phoenix.Overrides.Default]

    # Remove this if you do not want to use the reset password feature
    reset_route auth_routes_prefix: "/auth",
                overrides: [DgsWeb.AuthOverrides, AshAuthentication.Phoenix.Overrides.Default]

    # Kept so owner accounts created by the release task can be confirmed.
    # There is no public registration route, so this cannot be self-served.
    confirm_route Dgs.Accounts.User, :confirm_new_user,
      auth_routes_prefix: "/auth",
      overrides: [DgsWeb.AuthOverrides, AshAuthentication.Phoenix.Overrides.Default]
  end

  # Other scopes may use custom stacks.
  # scope "/api", DgsWeb do
  #   pipe_through :api
  # end

  # Enable LiveDashboard and Swoosh mailbox preview in development
  if Application.compile_env(:dgs, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should anyway).
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: DgsWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end

    scope "/" do
      pipe_through :browser

      oban_dashboard("/oban")
    end
  end

  if Application.compile_env(:dgs, :dev_routes) do
    import AshAdmin.Router

    scope "/dev" do
      pipe_through :browser

      ash_admin "/ash"
    end
  end
end
