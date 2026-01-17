defmodule AccountingEngine.Domain.Money do
  @moduledoc """
  Core Money type for the Accounting Engine.
  Wraps Decimal with strict currency checking.
  """
  use TypedStruct

  typedstruct enforce: true do
    field :amount, Decimal.t()
    field :currency, AccountingEngine.Domain.Currency.t()
  end

  @type amount_input :: String.t() | integer() | float() | Decimal.t()

  @doc """
  Creates a new Money struct. Fails if amount is invalid or currency is unknown.
  """
  @spec new(amount_input(), atom()) :: {:ok, t()} | {:error, term()}
  def new(amount, currency) do
    with {:ok, decimal} <- parse_amount(amount),
         true <- AccountingEngine.Domain.Currency.valid?(currency) do
      {:ok, %__MODULE__{amount: decimal, currency: currency}}
    else
      false -> {:error, :invalid_currency}
      error -> error
    end
  end

  @spec new!(amount_input(), atom()) :: t()
  def new!(amount, currency) do
    case new(amount, currency) do
      {:ok, money} -> money
      {:error, reason} -> raise ArgumentError, "Invalid money: #{inspect(reason)}"
    end
  end

  @doc """
  Creates a zero amount for the given currency.
  """
  @spec zero(atom()) :: t()
  def zero(currency) do
    new!("0", currency)
  end

  @doc """
  Adds two Money structs. Fails if currencies mismatch.
  """
  @spec add(t(), t()) :: {:ok, t()} | {:error, :currency_mismatch}
  def add(%__MODULE__{currency: c} = a, %__MODULE__{currency: c} = b) do
    new_amount = Decimal.add(a.amount, b.amount)
    {:ok, %__MODULE__{amount: new_amount, currency: c}}
  end

  def add(_, _), do: {:error, :currency_mismatch}

  @doc """
  Subtracts two Money structs (a - b). Fails if currencies mismatch.
  """
  @spec subtract(t(), t()) :: {:ok, t()} | {:error, :currency_mismatch}
  def subtract(%__MODULE__{currency: c} = a, %__MODULE__{currency: c} = b) do
    new_amount = Decimal.sub(a.amount, b.amount)
    {:ok, %__MODULE__{amount: new_amount, currency: c}}
  end

  def subtract(_, _), do: {:error, :currency_mismatch}

  defp parse_amount(val) when is_integer(val), do: {:ok, Decimal.new(val)}
  defp parse_amount(val) when is_binary(val) do
    case Decimal.parse(val) do
      {d, ""} -> {:ok, d}
      _ -> {:error, :invalid_amount_format}
    end
  end
  defp parse_amount(%Decimal{} = val), do: {:ok, val}
  defp parse_amount(val) when is_float(val), do: {:error, :float_not_allowed}
  defp parse_amount(_), do: {:error, :invalid_amount_type}
end
