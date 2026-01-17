alias AccountingEngine.Repo
alias AccountingEngine.Schema.{Entity, Account, AccountingPeriod}

# 1. Create a Seed Entity
IO.puts "Creating Seed Entity..."
entity = %Entity{
  entity_code: "ACME_CORP",
  legal_name: "ACME Corporation",
  functional_currency: "USD",
  fiscal_year_start: 1,
  entity_type: "operating"
} |> Repo.insert!(on_conflict: :nothing)

# 2. Create Chart of Accounts (Basic)
IO.puts "Creating Chart of Accounts..."
accounts = [
  %{code: "1000", name: "Cash", type: :asset, normal: :debit},
  %{code: "1100", name: "Accounts Receivable", type: :asset, normal: :debit},
  %{code: "2000", name: "Accounts Payable", type: :liability, normal: :credit},
  %{code: "3000", name: "Common Stock", type: :equity, normal: :credit},
  %{code: "4000", name: "Sales Revenue", type: :revenue, normal: :credit},
  %{code: "5000", name: "Salaries Expense", type: :expense, normal: :debit}
]

Enum.each(accounts, fn acc ->
  %Account{
    entity_id: entity.id,
    account_code: acc.code,
    account_name: acc.name,
    account_type: acc.type,
    normal_balance: acc.normal,
    valid_from: Date.utc_today()
  } |> Repo.insert!(on_conflict: :nothing)
end)

# 3. Create Accounting Period
IO.puts "Creating Accounting Period..."
start_date = Date.utc_today() |> Date.beginning_of_month()
end_date = Date.utc_today() |> Date.end_of_month()

%AccountingPeriod{
  entity_id: entity.id,
  period_name: "Current Month",
  start_date: start_date,
  end_date: end_date,
  fiscal_year: start_date.year,
  period_number: start_date.month,
  status: :open,
  period_type: :standard
} |> Repo.insert!(on_conflict: :nothing)

IO.puts "Seeding complete!"
