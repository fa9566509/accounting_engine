defmodule AccountingEngine.Repo.Migrations.CreateAccountingPeriods do
  use Ecto.Migration

  def change do
    create table(:accounting_periods, primary_key: false) do
      add :id, :uuid, primary_key: true, default: fragment("gen_random_uuid()")
      add :entity_id, references(:entities, type: :uuid, on_delete: :restrict), null: false
      add :period_name, :string, null: false
      add :start_date, :date, null: false
      add :end_date, :date, null: false
      add :fiscal_year, :integer, null: false
      add :period_number, :integer, null: false
      add :status, :string, null: false # future, open, closing, closed, locked
      add :period_type, :string, null: false # standard, adjustment

      add :opened_at, :utc_datetime
      add :opened_by, :uuid
      add :closed_at, :utc_datetime
      add :closed_by, :uuid
      add :closing_checksum, :string

      timestamps(type: :utc_datetime)
    end

    create unique_index(:accounting_periods, [:entity_id, :fiscal_year, :period_number])
    # TODO: Add constraint to prevent checking overlapping dates (requires excludes constraint or trigger)
    create index(:accounting_periods, [:entity_id, :status])
  end
end
