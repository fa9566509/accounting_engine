defmodule AccountingEngine.Schema.AccountingPeriod do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, Ecto.UUID, autogenerate: true}
  @foreign_key_type Ecto.UUID
  schema "accounting_periods" do
    field :period_name, :string
    field :start_date, :date
    field :end_date, :date
    field :fiscal_year, :integer
    field :period_number, :integer
    field :status, Ecto.Enum, values: [:future, :open, :closing, :closed, :locked]
    field :period_type, Ecto.Enum, values: [:standard, :adjustment]

    field :opened_at, :utc_datetime
    field :opened_by, Ecto.UUID
    field :closed_at, :utc_datetime
    field :closed_by, Ecto.UUID
    field :closing_checksum, :string

    belongs_to :entity, AccountingEngine.Schema.Entity
    has_many :journal_entries, AccountingEngine.Schema.JournalEntry, foreign_key: :period_id

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(period, attrs) do
    period
    |> cast(attrs, [:entity_id, :period_name, :start_date, :end_date, :fiscal_year, :period_number,
                    :status, :period_type, :opened_at, :opened_by, :closed_at, :closed_by, :closing_checksum])
    |> validate_required([:entity_id, :period_name, :start_date, :end_date, :fiscal_year, :period_number, :status, :period_type])
    |> validate_dates()
    |> unique_constraint([:entity_id, :fiscal_year, :period_number])
  end

  defp validate_dates(changeset) do
    start_d = get_field(changeset, :start_date)
    end_d = get_field(changeset, :end_date)

    if start_d && end_d && Date.compare(start_d, end_d) == :gt do
      add_error(changeset, :end_date, "must be after start_date")
    else
      changeset
    end
  end
end
