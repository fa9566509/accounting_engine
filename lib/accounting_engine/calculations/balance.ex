defmodule AccountingEngine.Calculations.Balance do
  @moduledoc """
  Pure functional core for balance calculations.
  Calculates balances from raw journal lines for verification purposes.
  """
  import Ecto.Query
  alias AccountingEngine.Repo
  alias AccountingEngine.Schema.{JournalLine, JournalEntry}

  @doc """
  Calculates the current balance for an account by summing all posted journal lines.
  Returns {:ok, Decimal.t()}
  """
  def calculate_account_balance(entity_id, account_id, period_id) do
    query = from l in JournalLine,
      join: e in JournalEntry, on: l.journal_entry_id == e.id,
      where: l.account_id == ^account_id,
      where: e.entity_id == ^entity_id,
      where: e.period_id == ^period_id,
      where: e.status == :posted,
      select: sum(
        # We need logic here: for balance query we want net movement.
        # But this function returns Net Movement for the Period, not ending balance (which implies B/F)
        # Assuming this milestone is about Period Movement Checking
        fragment("COALESCE(?, 0) - COALESCE(?, 0)", l.debit_amount, l.credit_amount)
      )

    case Repo.one(query) do
      nil -> {:ok, Decimal.new(0)}
      amount -> {:ok, amount}
    end
  end

  @doc """
  Verifies if the materialized balance matches the calculated balance.
  """
  def verify_materialized_balance(entity_id, account_id, period_id) do
    # Convert UUID strings to binary for Postgrex
    {:ok, entity_uuid} = Ecto.UUID.dump(entity_id)
    {:ok, account_uuid} = Ecto.UUID.dump(account_id)
    {:ok, period_uuid} = Ecto.UUID.dump(period_id)

    # This query fetches from the materialized table
    mat_query = "SELECT balance FROM account_balances WHERE entity_id = $1 AND account_id = $2 AND period_id = $3"

    with {:ok, calculated} <- calculate_account_balance(entity_id, account_id, period_id),
         {:ok, result} <- Repo.query(mat_query, [entity_uuid, account_uuid, period_uuid]) do

      materialized = case result.rows do
        [[bal]] -> bal
        [] -> Decimal.new(0)
      end

      if Decimal.equal?(calculated, materialized) do
        {:ok, :matches}
      else
        {:error, :mismatch, %{calculated: calculated, materialized: materialized}}
      end
    end
  end
end
