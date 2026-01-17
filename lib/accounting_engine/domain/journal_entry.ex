defmodule AccountingEngine.Domain.JournalEntry do
  @moduledoc """
  Represents the journal entry header and aggregates lines.
  Enforces the double-entry invariant (Debits = Credits).
  """
  use TypedStruct
  alias AccountingEngine.Domain.{JournalLine, EntryStatus, Money, Currency}

  typedstruct enforce: true do
    field :id, Ecto.UUID.t()
    field :entity_id, Ecto.UUID.t()
    field :lines, [JournalLine.t()]
    field :entry_date, Date.t()
    field :description, String.t()
    field :status, EntryStatus.t(), default: :draft
    field :currency, Currency.t() # Functional currency of the entry
  end

  @doc """
  Validates that debits equal credits within a small tolerance.
  """
  @spec balanced?(t()) :: boolean()
  def balanced?(%__MODULE__{lines: lines, currency: currency}) do
    {debits, credits} = sum_lines(lines, currency)

    # 0.01 tolerance for rounding, though ideally should be 0 for same-currency
    diff = Decimal.sub(debits, credits) |> Decimal.abs()
    Decimal.lt?(diff, Decimal.new("0.01"))
  end

  defp sum_lines(lines, expected_currency) do
    Enum.reduce(lines, {Decimal.new(0), Decimal.new(0)}, fn line, {d_acc, c_acc} ->
      d_acc = add_if_matches(d_acc, line.debit_amount, expected_currency)
      c_acc = add_if_matches(c_acc, line.credit_amount, expected_currency)
      {d_acc, c_acc}
    end)
  end

  defp add_if_matches(acc, nil, _), do: acc
  defp add_if_matches(acc, %Money{amount: amt, currency: cur}, expected) when cur == expected do
    Decimal.add(acc, amt)
  end
  defp add_if_matches(acc, _, _), do: acc # Ignore mismatch currency (should be caught by validation)

  @doc """
  Validates general structural integrity (min 2 lines, dates valid, etc).
  """
  @spec valid_structure?(t()) :: {:ok, t()} | {:error, atom()}
  def valid_structure?(%__MODULE__{lines: lines} = entry) do
    cond do
      length(lines) < 2 -> {:error, :min_lines_required}
      !Enum.all?(lines, &JournalLine.valid?/1) -> {:error, :invalid_lines}
      !balanced?(entry) -> {:error, :out_of_balance}
      true -> {:ok, entry}
    end
  end
end
