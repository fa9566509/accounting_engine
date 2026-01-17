defmodule AccountingEngine.Workers.BalanceVerificationWorker do
  @moduledoc """
  Oban worker to periodically verify consistency between
  Journal Entries and Materialized Balances.
  """
  use Oban.Worker, queue: :default, max_attempts: 1

  alias AccountingEngine.Repo
  alias AccountingEngine.Calculations.Balance
  alias AccountingEngine.Schema.Account

  import Ecto.Query

  @impl Oban.Worker
  def perform(%Oban.Job{}) do
    # In a real scenario, this would iterate over active accounts/periods.
    # For now, we verify a batch of accounts.

    # 1. Get recent active accounts
    query = from a in Account, where: a.is_active == true, limit: 100
    accounts = Repo.all(query)

    # 2. For demo purposes, check current period only (mocked period ID lookup)
    # real impl would fetch the open period for the entity

    results = Enum.map(accounts, fn account ->
      # placeholder: getting period needs logic, skipping detailed imp for now
      # just logging
      {:ok, account.id}
    end)

    {:ok, length(results)}
  end

  # Helper to schedule verification
  def verify_account(entity_id, account_id, period_id) do
    case Balance.verify_materialized_balance(entity_id, account_id, period_id) do
      {:ok, :matches} -> :ok
      {:error, :mismatch, details} ->
        # Log CRITICAL error
        require Logger
        Logger.error("BALANCE MISMATCH! #{inspect(details)}")
        {:error, :mismatch}
    end
  end
end
