defmodule AccountingEngine.Repo.Migrations.CreateJournalEntries do
  use Ecto.Migration

  def change do
    create table(:journal_entries, primary_key: false) do
      add :id, :uuid, primary_key: true, default: fragment("gen_random_uuid()")
      add :entity_id, references(:entities, type: :uuid, on_delete: :restrict), null: false
      add :period_id, references(:accounting_periods, type: :uuid, on_delete: :restrict), null: false

      add :entry_number, :integer # Sequential per entity
      add :entry_date, :date, null: false
      add :posting_date, :utc_datetime
      add :status, :string, null: false # draft, posted, reversed, void
      add :description, :text, null: false
      add :currency, :string, size: 3, null: false # Functional currency

      add :source_system, :string
      add :source_document_id, :string

      add :created_by, :uuid, null: false
      add :posted_by, :uuid
      add :posted_at, :utc_datetime

      add :reversal_of, references(:journal_entries, type: :uuid, on_delete: :nothing)
      add :reversed_by, references(:journal_entries, type: :uuid, on_delete: :nothing)

      add :approval_chain, :map, default: "[]" # JSONB
      add :metadata, :map, default: "{}" # JSONB
      add :version, :integer, default: 1, null: false

      timestamps(type: :utc_datetime)
    end

    create index(:journal_entries, [:entity_id, :entry_date])
    create index(:journal_entries, [:period_id])
    create index(:journal_entries, [:entity_id, :entry_number], unique: true, where: "entry_number IS NOT NULL")
  end
end
