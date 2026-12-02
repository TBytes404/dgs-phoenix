defmodule Dgs.Secrets do
  use AshAuthentication.Secret

  def secret_for([:authentication, :tokens, :signing_secret], Dgs.Accounts.User, _opts, _context) do
    Application.fetch_env(:dgs, :token_signing_secret)
  end
end
