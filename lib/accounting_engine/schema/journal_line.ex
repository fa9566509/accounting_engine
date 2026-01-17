defmodule AccountingEngine.Schema.JournalLine do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, Ecto.UUID, autogenerate: true}
  @foreign_key_type Ecto.UUID
  schema "journal_lines" do
    field :line_number, :integer
    field :debit_amount, :decimal
    field :credit_amount, :decimal
    field :functional_currency, :string
    field :transaction_currency, :string
    field :transaction_amount, :decimal
    field :exchange_rate, :decimal
    field :exchange_rate_date, :date
    field :dimension_values, :map, default: %{}
    field :memo, :string

    belongs_to :journal_entry, AccountingEngine.Schema.JournalEntry
    belongs_to :account, AccountingEngine.Schema.Account

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(line, attrs) do
    line
    |> cast(attrs, [:account_id, :line_number, :debit_amount, :credit_amount, :functional_currency,
                    :transaction_currency, :transaction_amount, :exchange_rate, :dimension_values, :memo])
    |> validate_required([:account_id, :line_number, :functional_currency])
    |> validate_amounts()
  end

  defp validate_amounts(changeset) do
    debit = get_field(changeset, :debit_amount)
    credit = get_field(changeset, :credit_amount)

    cond do
      is_nil(debit) and is_nil(credit) ->
        add_error(changeset, :base, "Either debit_amount or credit_amount must be set")
      debit && credit ->
        add_error(changeset, :base, "Cannot set both debit_amount and credit_amount")
      true ->
        changeset
    end
  end
end
