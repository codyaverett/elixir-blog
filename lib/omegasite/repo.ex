defmodule Omegasite.Repo do
  use Ecto.Repo,
    otp_app: :omegasite,
    adapter: Ecto.Adapters.Postgres
end
