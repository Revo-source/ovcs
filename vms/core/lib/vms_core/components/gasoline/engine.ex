defmodule VmsCore.Components.Gasoline.Engine do
  @moduledoc """
  Represents a gasoline engine.
  """
  use GenServer

  def start_link(_) do
    GenServer.start_link(__MODULE__, nil, name: __MODULE__)
  end

  @impl true
  def init(_) do
    {:ok, %{rpm: 0}}
  end
end
