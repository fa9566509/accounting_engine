defmodule AccountingEngine.Domain.MoneyTest do
  use ExUnit.Case, async: true
  alias AccountingEngine.Domain.Money

  describe "new/2" do
    test "creates money with valid inputs" do
      assert {:ok, %Money{amount: expected}} = Money.new("100.00", :USD)
      assert Decimal.equal?(expected, Decimal.new("100.00"))
    end

    test "fails with float input" do
      assert {:error, :float_not_allowed} = Money.new(100.0, :USD)
    end

    test "fails with invalid currency" do
      assert {:error, :invalid_currency} = Money.new("100.00", :INVALID)
    end
  end

  describe "add/2" do
    test "adds compatible currencies" do
      m1 = Money.new!("10.50", :USD)
      m2 = Money.new!("20.00", :USD)
      assert {:ok, result} = Money.add(m1, m2)
      assert Decimal.equal?(result.amount, Decimal.new("30.50"))
      assert result.currency == :USD
    end

    test "fails on mismatch" do
      m1 = Money.new!("10.00", :USD)
      m2 = Money.new!("10.00", :EUR)
      assert {:error, :currency_mismatch} = Money.add(m1, m2)
    end
  end
end
