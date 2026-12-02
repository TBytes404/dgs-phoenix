defmodule Dgs.Accounts do
  use Ash.Domain, otp_app: :dgs, extensions: [AshAdmin.Domain]

  admin do
    show? true
  end

  resources do
    resource Dgs.Accounts.Token
    resource Dgs.Accounts.User
  end
end
