defmodule AccountingEngine.Domain.EntryStatus do
  @moduledoc """
  State machine for Journal Entries.
  """

  @type t :: :draft | :posted | :reversed | :void

  @transitions %{
    draft: [:posted, :void],
    posted: [:reversed],
    reversed: [],
    void: []
  }

  @doc """
  Checks if a transition from `current` to `target` is valid.
  """
  @spec can_transition?(t(), t()) :: boolean()
  def can_transition?(current, target) do
    if allowed = Map.get(@transitions, current) do
      target in allowed
    else
      false
    end
  end

  @doc """
  Returns the valid next states for a given state.
  """
  @spec next_states(t()) :: [t()]
  def next_states(current), do: Map.get(@transitions, current, [])
end
