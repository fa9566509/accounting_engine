defmodule AccountingEngine.Property.JournalEntryTest do
  use ExUnit.Case, async: true
  use ExUnitProperties
  alias AccountingEngine.Domain.{JournalEntry, JournalLine, Money}

  def money_gen(currency) do
    gen all amount <- StreamData.positive_integer() do
      # Use integers to avoid complex decimals in generation for now
      decimal = Decimal.new(amount)
      Money.new!(decimal, currency)
    end
  end

  def line_gen(currency) do
    gen all debit? <- StreamData.boolean(),
            money <- money_gen(currency) do
      base = %JournalLine{
        id: Ecto.UUID.generate(),
        account_id: Ecto.UUID.generate(),
        dimension_values: %{}
      }

      if debit? do
        %{base | debit_amount: money, credit_amount: nil}
      else
        %{base | debit_amount: nil, credit_amount: money}
      end
    end
  end

  # Generates a balanced list of lines
  def balanced_lines_gen(currency) do
    gen all amount <- StreamData.positive_integer(),
            split_idx <- StreamData.integer(1..5) do
      total = Decimal.new(amount)
      total_money = Money.new!(total, currency)

      # Simple case: 1 debit, 1 credit matching
      l1 = %JournalLine{
        id: Ecto.UUID.generate(),
        account_id: Ecto.UUID.generate(),
        debit_amount: total_money,
        credit_amount: nil
      }
      l2 = %JournalLine{
        id: Ecto.UUID.generate(),
        account_id: Ecto.UUID.generate(),
        debit_amount: nil,
        credit_amount: total_money
      }
      [l1, l2]
    end
  end

  property "validly generated entries are balanced" do
    check all currency <- StreamData.member_of([:USD, :EUR]),
              lines <- balanced_lines_gen(currency) do
      entry = %JournalEntry{
        id: Ecto.UUID.generate(),
        entity_id: Ecto.UUID.generate(),
        lines: lines,
        entry_date: Date.utc_today(),
        description: "Test Entry",
        currency: currency
      }

      assert JournalEntry.balanced?(entry)
      assert {:ok, _} = JournalEntry.valid_structure?(entry)
    end
  end

  property "unbalanced entries are rejected" do
    check all currency <- StreamData.member_of([:USD, :EUR]),
              lines <- balanced_lines_gen(currency) do
      # Corrupt the second line
      [l1, l2] = lines
      corrupt_l2 = %{l2 | credit_amount: Money.add(l2.credit_amount, Money.new!("1.00", currency)) |> elem(1)}

      entry = %JournalEntry{
        id: Ecto.UUID.generate(),
        entity_id: Ecto.UUID.generate(),
        lines: [l1, corrupt_l2],
        entry_date: Date.utc_today(),
        description: "Corrupt Entry",
        currency: currency
      }

      refute JournalEntry.balanced?(entry)
      assert {:error, :out_of_balance} = JournalEntry.valid_structure?(entry)
    end
  end
end
