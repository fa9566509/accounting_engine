defmodule AccountingEngine.Repo.Migrations.CreateAccounts do
  use Ecto.Migration

  def change do
    create table(:accounts, primary_key: false) do
      add :id, :uuid, primary_key: true, default: fragment("gen_random_uuid()")
      add :entity_id, references(:entities, type: :uuid, on_delete: :restrict), null: false
      add :account_code, :string, null: false
      add :account_name, :string, null: false
      add :account_type, :string, null: false # asset, liability, etc.
      add :account_subtype, :string
      add :normal_balance, :string, null: false # debit, credit
      add :parent_account_id, references(:accounts, type: :uuid, on_delete: :restrict)
      add :is_active, :boolean, default: true, null: false
      add :is_control_account, :boolean, default: false, null: false
      add :valid_from, :date, null: false
      add :valid_to, :date
      add :requires_dimensions, :map, default: "{}" # JSONB
      add :allowed_posting, :boolean, default: true, null: false
      add :version, :integer, default: 1, null: false

      timestamps(type: :utc_datetime)
    end

    create unique_index(:accounts, [:entity_id, :account_code])
    create index(:accounts, [:entity_id, :is_active])
  end
end
