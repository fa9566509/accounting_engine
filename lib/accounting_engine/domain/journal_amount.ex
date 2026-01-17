defmodule AccountingEngine.Domain.JournalAmount do
  @moduledoc """
  Represents a single side of a journal entry line (Debit or Credit).
  Used for type-safe arithmetic and validation.
  """
  alias AccountingEngine.Domain.Money

  @type side :: :debit | :credit
  @type t :: {side(), Money.t()}

  @doc """
  Creates a Debit amount.
  """
  @spec debit(Money.t()) :: t()
  def debit(%Money{} = money), do: {:debit, money}

  @doc """
  Creates a Credit amount.
  """
  @spec credit(Money.t()) :: t()
  def credit(%Money{} = money), do: {:credit, money}

  @doc """
  Flips the side of the amount (Debit -> Credit, Credit -> Debit).
  """
  @spec flip(t()) :: t()
  def flip({:debit, money}), do: {:credit, money}
  def flip({:credit, money}), do: {:debit, money}

  @doc """
  Converts to a signed decimal relative to the account's normal balance.
  If the side matches normal balance -> Positive.
  If the side is opposite -> Negative.
  """
  @spec to_signed_decimal(t(), :debit | :credit) :: Decimal.t()
  def to_signed_decimal({side, %Money{amount: amount}}, normal_balance) do
    if side == normal_balance do
      amount
    else
      Decimal.negate(amount)
    end
  end
end
