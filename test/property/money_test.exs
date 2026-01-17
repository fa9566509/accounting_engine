defmodule AccountingEngine.Property.MoneyTest do
  use ExUnit.Case, async: true
  use ExUnitProperties
  alias AccountingEngine.Domain.Money

  def money_generator do
    gen all amount <- StreamData.decimal(),
            currency <- StreamData.member_of([:USD, :EUR, :GBP]) do
      # Ensure positive amounts for simplicity in basic arithmetic checks if needed,
      # but Money should handle negatives too.
      Money.new!(amount, currency)
    end
  end

  property "addition is commutative" do
    check all m1 <- money_generator(),
              m2 <- money_generator(),
              m1.currency == m2.currency do
      {:ok, sum1} = Money.add(m1, m2)
      {:ok, sum2} = Money.add(m2, m1)
      assert Decimal.equal?(sum1.amount, sum2.amount)
    end
  end

  property "subtraction is inverse of addition" do
    check all m1 <- money_generator(),
              m2 <- money_generator(),
              m1.currency == m2.currency do
      {:ok, sum} = Money.add(m1, m2)
      {:ok, original} = Money.subtract(sum, m2)
      assert Decimal.equal?(original.amount, m1.amount)
    end
  end

  property "zero is additive identity" do
    check all m <- money_generator() do
      zero = Money.zero(m.currency)
      {:ok, same} = Money.add(m, zero)
      assert Decimal.equal?(same.amount, m.amount)
    end
  end
end
