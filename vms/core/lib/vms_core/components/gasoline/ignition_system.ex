defmodule VmsCore.Components.Gasoline.IgnitionSystem do
  @moduledoc """
  Represents the ignition system of a gasoline engine.
  """
  use GenServer

  def start_link(_) do
    GenServer.start_link(__MODULE__, nil, name: __MODULE__)
  end

  @impl true
  def init(_) do
    {:ok, %{timing_advance: 0}}
  end
end
