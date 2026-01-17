defmodule AccountingEngine.Schema.Account do
  use Ecto.Schema
  import Ecto.Changeset
  alias AccountingEngine.Domain.AccountType

  @primary_key {:id, Ecto.UUID, autogenerate: true}
  @foreign_key_type Ecto.UUID
  schema "accounts" do
    field :account_code, :string
    field :account_name, :string
    field :account_type, Ecto.Enum, values: [:asset, :liability, :equity, :revenue, :expense]
    field :account_subtype, :string
    field :normal_balance, Ecto.Enum, values: [:debit, :credit]
    field :is_active, :boolean, default: true
    field :is_control_account, :boolean, default: false
    field :valid_from, :date
    field :valid_to, :date
    field :requires_dimensions, :map, default: %{}
    field :allowed_posting, :boolean, default: true
    field :version, :integer, default: 1

    belongs_to :entity, AccountingEngine.Schema.Entity
    belongs_to :parent_account, AccountingEngine.Schema.Account

    has_many :children, AccountingEngine.Schema.Account, foreign_key: :parent_account_id

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(account, attrs) do
    account
    |> cast(attrs, [:entity_id, :account_code, :account_name, :account_type, :account_subtype,
                    :normal_balance, :parent_account_id, :is_active, :is_control_account,
                    :valid_from, :valid_to, :requires_dimensions, :allowed_posting])
    |> validate_required([:entity_id, :account_code, :account_name, :account_type, :normal_balance, :valid_from])
    |> validate_consistency()
    |> unique_constraint([:entity_id, :account_code])
  end

  defp validate_consistency(changeset) do
    account_type = get_field(changeset, :account_type)
    normal_balance = get_field(changeset, :normal_balance)

    if account_type && normal_balance do
      expected = AccountType.normal_balance(account_type)
      if expected != normal_balance do
        add_error(changeset, :normal_balance, "must be #{expected} for #{account_type}")
      else
        changeset
      end
    else
      changeset
    end
  end
end
