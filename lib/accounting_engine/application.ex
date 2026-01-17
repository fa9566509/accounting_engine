defmodule AccountingEngine.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      AccountingEngineWeb.Telemetry,
      AccountingEngine.Repo,
      {DNSCluster, query: Application.get_env(:accounting_engine, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: AccountingEngine.PubSub},
      {Oban, Application.fetch_env!(:accounting_engine, Oban)},
      AccountingEngine.Cache.BalanceCache,
      # Start a worker by calling: AccountingEngine.Worker.start_link(arg)
      # {AccountingEngine.Worker, arg},
      # Start to serve requests, typically the last entry
      AccountingEngineWeb.Endpoint
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: AccountingEngine.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    AccountingEngineWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
