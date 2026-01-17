defmodule AccountingEngine.Domain.Currency do
  @moduledoc """
  Defines supported currencies and validation logic.
  Values are atom representations of ISO 4217 codes (e.g., :USD).
  """

  @type t :: atom()

  @doc """
  Returns true if the currency code is valid/supported.
  """
  @spec valid?(atom()) :: boolean()
  def valid?(currency) when is_atom(currency) do
    # Check if the currency code is valid using Cldr
    case Cldr.Currency.known_currency_code?(currency) do
      true -> true
      _ -> false
    end
  end

  def valid?(_), do: false
end
