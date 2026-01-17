defmodule AccountingEngine.Domain.JournalLine do
  @moduledoc """
  Represents a single line in a journal entry.
  """
  use TypedStruct
  alias AccountingEngine.Domain.Money

  typedstruct enforce: true do
    field :id, Ecto.UUID.t()
    field :account_id, Ecto.UUID.t()
    field :debit_amount, Money.t() | nil, default: nil
    field :credit_amount, Money.t() | nil, default: nil
    field :memo, String.t() | nil, default: nil
    field :dimension_values, map(), default: %{}
  end

  @doc """
  Validates that line has exactly one of debit or credit, and it is positive.
  """
  @spec valid?(t()) :: boolean()
  def valid?(%__MODULE__{debit_amount: d, credit_amount: c}) do
    case {d, c} do
      {%Money{} = debit, nil} -> Decimal.gt?(debit.amount, 0)
      {nil, %Money{} = credit} -> Decimal.gt?(credit.amount, 0)
      _ -> false
    end
  end
end
