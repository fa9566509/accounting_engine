defmodule AccountingEngine.Repo.Migrations.CreateDimensionalBalances do
  use Ecto.Migration

  def change do
    create table(:dimensional_balances, primary_key: false) do
      # Composite PK including dimension hash for efficiency
      add :entity_id, references(:entities, type: :uuid, on_delete: :restrict), null: false, primary_key: true
      add :period_id, references(:accounting_periods, type: :uuid, on_delete: :restrict), null: false, primary_key: true
      add :account_id, references(:accounts, type: :uuid, on_delete: :restrict), null: false, primary_key: true

      # We use a hash of the dimension_values map to create a fixed-size identifier for the unique combination
      # This allows indexing and unique constraints on arbitrary JSONB structure
      add :dimension_hash, :string, null: false, primary_key: true

      add :dimension_values, :map, default: "{}" # JSONB store of the actual combination
      add :balance, :decimal, precision: 19, scale: 4, default: 0.0
      add :transaction_count, :integer, default: 0
    end

    create index(:dimensional_balances, [:dimension_values], using: :gin)
  end
end
