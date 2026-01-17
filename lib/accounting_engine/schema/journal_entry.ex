defmodule AccountingEngine.Schema.JournalEntry do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, Ecto.UUID, autogenerate: true}
  @foreign_key_type Ecto.UUID
  schema "journal_entries" do
    field :entry_number, :integer
    field :entry_date, :date
    field :posting_date, :utc_datetime
    field :status, Ecto.Enum, values: [:draft, :posted, :reversed, :void], default: :draft
    field :description, :string
    field :currency, :string # Functional currency
    field :source_system, :string
    field :source_document_id, :string
    field :created_by, Ecto.UUID
    field :posted_by, Ecto.UUID
    field :posted_at, :utc_datetime

    field :approval_chain, :map, default: %{}
    field :metadata, :map, default: %{}
    field :version, :integer, default: 1

    belongs_to :entity, AccountingEngine.Schema.Entity
    belongs_to :period, AccountingEngine.Schema.AccountingPeriod, foreign_key: :period_id
    belongs_to :reversal_of_entry, AccountingEngine.Schema.JournalEntry, foreign_key: :reversal_of
    belongs_to :reversed_by_entry, AccountingEngine.Schema.JournalEntry, foreign_key: :reversed_by

    has_many :lines, AccountingEngine.Schema.JournalLine, on_replace: :delete

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(entry, attrs) do
    entry
    |> cast(attrs, [:entity_id, :period_id, :entry_date, :description, :currency,
                    :source_system, :source_document_id, :created_by, :status])
    |> validate_required([:entity_id, :period_id, :entry_date, :description, :currency, :created_by, :status])
    |> cast_assoc(:lines, required: true)
  end
end
