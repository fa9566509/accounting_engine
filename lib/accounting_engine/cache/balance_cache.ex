defmodule AccountingEngine.Cache.BalanceCache do
  @moduledoc """
  Read-through cache for account balances using ETS.
  Optimizes high-frequency balance checks.
  """
  use GenServer
  alias AccountingEngine.Calculations.Balance

  @table_name :account_balance_cache

  def start_link(_) do
    GenServer.start_link(__MODULE__, nil, name: __MODULE__)
  end

  @doc """
  Gets the balance for an account/period. Checks ETS first, then DB.
  """
  def get_balance(entity_id, account_id, period_id) do
    key = {entity_id, account_id, period_id}

    case :ets.lookup(@table_name, key) do
      [{^key, balance}] -> {:ok, balance}
      [] ->
        # Cache miss - fetch from DB (Calculation module actually queries the source of truth)
        # For materialized view read, we should use Balance.verify_materialized_balance logic or direct query
        # Here we prefer the calculated truth for the "Cache" to be safe, or the materialized view for speed.
        # Let's use the materialized view via a direct query helper in Balance module if it existed,
        # or just fallback to calculation.

        # NOTE: For this phase, let's use the calculation to ensure cache is correct
        case Balance.calculate_account_balance(entity_id, account_id, period_id) do
          {:ok, balance} ->
            :ets.insert(@table_name, {key, balance})
            {:ok, balance}
          error -> error
        end
    end
  end

  @doc """
  Invalidates cache entry. Should be called by listeners/triggers application side if we had them.
  Since we have DB triggers, we might need a Postgres NOTIFY/LISTEN to invalidate this.
  For now, simplistic invalidation.
  """
  def invalidate(entity_id, account_id, period_id) do
    GenServer.cast(__MODULE__, {:invalidate, {entity_id, account_id, period_id}})
  end

  @impl true
  def init(_) do
    :ets.new(@table_name, [:set, :named_table, :public, read_concurrency: true])
    {:ok, nil}
  end

  @impl true
  def handle_cast({:invalidate, key}, state) do
    :ets.delete(@table_name, key)
    {:noreply, state}
  end
end
