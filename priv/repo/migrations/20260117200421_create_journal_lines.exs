defmodule AccountingEngine.Repo.Migrations.CreateJournalLines do
  use Ecto.Migration

  def change do
    create table(:journal_lines, primary_key: false) do
      add :id, :uuid, primary_key: true, default: fragment("gen_random_uuid()")
      add :journal_entry_id, references(:journal_entries, type: :uuid, on_delete: :restrict), null: false
      add :account_id, references(:accounts, type: :uuid, on_delete: :restrict), null: false
      add :line_number, :integer, null: false

      add :debit_amount, :decimal, precision: 19, scale: 4
      add :credit_amount, :decimal, precision: 19, scale: 4

      add :functional_currency, :string, size: 3, null: false

      add :transaction_currency, :string, size: 3
      add :transaction_amount, :decimal, precision: 19, scale: 4
      add :exchange_rate, :decimal, precision: 19, scale: 10
      add :exchange_rate_date, :date

      add :dimension_values, :map, default: "{}" # JSONB
      add :memo, :string

      timestamps(type: :utc_datetime)
    end

    create index(:journal_lines, [:journal_entry_id])
    create index(:journal_lines, [:account_id])
    create unique_index(:journal_lines, [:journal_entry_id, :line_number])

    create constraint(:journal_lines, :check_debit_credit_exclusive, check: "
      (debit_amount IS NOT NULL AND credit_amount IS NULL) OR
      (debit_amount IS NULL AND credit_amount IS NOT NULL)
    ")
  end
end
