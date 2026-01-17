defmodule AccountingEngine.Repo.Migrations.CreateEntities do
  use Ecto.Migration

  def change do
    create table(:entities, primary_key: false) do
      add :id, :uuid, primary_key: true, default: fragment("gen_random_uuid()")
      add :entity_code, :string, null: false
      add :legal_name, :string, null: false
      add :functional_currency, :string, size: 3, null: false
      add :fiscal_year_start, :integer, null: false # Month 1-12
      add :entity_type, :string, null: false
      add :parent_entity_id, references(:entities, type: :uuid, on_delete: :nothing)
      add :is_active, :boolean, default: true, null: false

      timestamps(type: :utc_datetime)
    end

    create unique_index(:entities, [:entity_code])
  end
end
