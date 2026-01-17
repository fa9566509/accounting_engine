defmodule AccountingEngine.Repo.Migrations.CreateAccountBalances do
  use Ecto.Migration

  def up do
    create table(:account_balances, primary_key: false) do
      add :account_id, references(:accounts, type: :uuid, on_delete: :restrict), null: false, primary_key: true
      add :period_id, references(:accounting_periods, type: :uuid, on_delete: :restrict), null: false, primary_key: true
      add :entity_id, references(:entities, type: :uuid, on_delete: :restrict), null: false

      add :balance, :decimal, precision: 19, scale: 4, default: 0.0
      add :debit_total, :decimal, precision: 19, scale: 4, default: 0.0
      add :credit_total, :decimal, precision: 19, scale: 4, default: 0.0
      add :transaction_count, :integer, default: 0
      add :last_updated, :utc_datetime, default: fragment("NOW()")
    end

    create index(:account_balances, [:entity_id, :period_id])

    # SQL Function to auto-update balances
    execute """
    CREATE OR REPLACE FUNCTION update_account_balance()
    RETURNS TRIGGER AS $$
    BEGIN
      INSERT INTO account_balances (account_id, period_id, entity_id, balance, debit_total, credit_total, transaction_count, last_updated)
      SELECT
        NEW.account_id,
        je.period_id,
        je.entity_id,
        COALESCE(NEW.debit_amount, 0) - COALESCE(NEW.credit_amount, 0), -- This is raw net change, normal balance handling is app logic
        COALESCE(NEW.debit_amount, 0),
        COALESCE(NEW.credit_amount, 0),
        1,
        NOW()
      FROM journal_entries je
      WHERE je.id = NEW.journal_entry_id
      ON CONFLICT (account_id, period_id)
      DO UPDATE SET
        balance = account_balances.balance + EXCLUDED.balance,
        debit_total = account_balances.debit_total + EXCLUDED.debit_total,
        credit_total = account_balances.credit_total + EXCLUDED.credit_total,
        transaction_count = account_balances.transaction_count + 1,
        last_updated = NOW();

      RETURN NEW;
    END;
    $$ LANGUAGE plpgsql;
    """

    execute """
    CREATE TRIGGER update_balance_after_insert
    AFTER INSERT ON journal_lines
    FOR EACH ROW
    EXECUTE FUNCTION update_account_balance();
    """
  end

  def down do
    execute "DROP TRIGGER IF EXISTS update_balance_after_insert ON journal_lines"
    execute "DROP FUNCTION IF EXISTS update_account_balance()"
    drop table(:account_balances)
  end
end
