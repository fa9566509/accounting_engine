defmodule AccountingEngine.Repo do
  use Ecto.Repo,
    otp_app: :accounting_engine,
    adapter: Ecto.Adapters.Postgres
end
