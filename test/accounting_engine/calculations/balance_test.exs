defmodule AccountingEngine.Calculations.BalanceTest do
  use AccountingEngine.DataCase

  alias AccountingEngine.Calculations.Balance
  alias AccountingEngine.Repo
  alias AccountingEngine.Schema.{JournalEntry, JournalLine, Account, AccountingPeriod, Entity}

  setup do
    # Create test data using the seeds logic or factories (simplified here)
    entity = Repo.insert!(%Entity{
      entity_code: "TEST", legal_name: "Test", functional_currency: "USD",
      fiscal_year_start: 1, entity_type: "op"
    })

    period = Repo.insert!(%AccountingPeriod{
      entity_id: entity.id, period_name: "P1", start_date: ~D[2024-01-01],
      end_date: ~D[2024-01-31], fiscal_year: 2024, period_number: 1,
      status: :open, period_type: :standard
    })

    account = Repo.insert!(%Account{
      entity_id: entity.id, account_code: "1000", account_name: "Cash",
      account_type: :asset, normal_balance: :debit, valid_from: ~D[2024-01-01]
    })

    %{entity: entity, period: period, account: account}
  end

  test "calculates balance correctly from posted entries", %{entity: entity, period: period, account: account} do
    # Create a Posted Entry
    entry = Repo.insert!(%JournalEntry{
      entity_id: entity.id, period_id: period.id, entry_date: ~D[2024-01-01],
      description: "Test", currency: "USD", status: :posted, created_by: Ecto.UUID.generate()
    })

    Repo.insert!(%JournalLine{
      journal_entry_id: entry.id, account_id: account.id, line_number: 1,
      debit_amount: Decimal.new("100.00"), functional_currency: "USD"
    })

    # Materialized view should trigger automatically.
    # We verify calculation first
    assert {:ok, bal} = Balance.calculate_account_balance(entity.id, account.id, period.id)
    assert Decimal.equal?(bal, Decimal.new("100.00"))

    # Verify materialized
    assert {:ok, :matches} = Balance.verify_materialized_balance(entity.id, account.id, period.id)
  end

  test "ignores draft entries", %{entity: entity, period: period, account: account} do
     entry = Repo.insert!(%JournalEntry{
      entity_id: entity.id, period_id: period.id, entry_date: ~D[2024-01-01],
      description: "Draft", currency: "USD", status: :draft, created_by: Ecto.UUID.generate()
    })

    Repo.insert!(%JournalLine{
      journal_entry_id: entry.id, account_id: account.id, line_number: 1,
      debit_amount: Decimal.new("50.00"), functional_currency: "USD"
    })

    assert {:ok, bal} = Balance.calculate_account_balance(entity.id, account.id, period.id)
    assert Decimal.equal?(bal, Decimal.new("0.00"))
  end
end
