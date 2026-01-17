defmodule AccountingEngine.Domain.AccountType do
  @moduledoc """
  Defines the 5 fundamental account types and their normal balance.
  """

  @type t :: :asset | :liability | :equity | :revenue | :expense

  @types [:asset, :liability, :equity, :revenue, :expense]

  @doc """
  Returns true if the atom is a valid account type.
  """
  @spec valid?(atom()) :: boolean()
  def valid?(type), do: type in @types

  @doc """
  Returns the normal balance side (:debit or :credit) for the account type.
  """
  @spec normal_balance(t()) :: :debit | :credit
  def normal_balance(:asset), do: :debit
  def normal_balance(:expense), do: :debit
  def normal_balance(:liability), do: :credit
  def normal_balance(:equity), do: :credit
  def normal_balance(:revenue), do: :credit

  @doc """
  Returns true if the account type has a normal debit balance.
  """
  @spec is_debit_normal?(t()) :: boolean()
  def is_debit_normal?(type), do: normal_balance(type) == :debit

  @doc """
  Returns true if the account type has a normal credit balance.
  """
  @spec is_credit_normal?(t()) :: boolean()
  def is_credit_normal?(type), do: normal_balance(type) == :credit
end
