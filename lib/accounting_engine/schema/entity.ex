defmodule AccountingEngine.Schema.Entity do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, Ecto.UUID, autogenerate: true}
  @foreign_key_type Ecto.UUID
  schema "entities" do
    field :entity_code, :string
    field :legal_name, :string
    field :functional_currency, :string
    field :fiscal_year_start, :integer
    field :entity_type, :string # "operating", "holding", etc.
    field :is_active, :boolean, default: true

    belongs_to :parent_entity, AccountingEngine.Schema.Entity

    has_many :accounts, AccountingEngine.Schema.Account
    has_many :accounting_periods, AccountingEngine.Schema.AccountingPeriod
    has_many :journal_entries, AccountingEngine.Schema.JournalEntry

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(entity, attrs) do
    entity
    |> cast(attrs, [:entity_code, :legal_name, :functional_currency, :fiscal_year_start, :entity_type, :is_active, :parent_entity_id])
    |> validate_required([:entity_code, :legal_name, :functional_currency, :fiscal_year_start, :entity_type])
    |> validate_length(:entity_code, min: 2, max: 20)
    |> validate_length(:functional_currency, is: 3)
    |> validate_inclusion(:fiscal_year_start, 1..12)
    |> unique_constraint(:entity_code)
  end
end
