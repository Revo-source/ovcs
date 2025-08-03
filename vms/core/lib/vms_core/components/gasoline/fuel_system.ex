defmodule VmsCore.Components.Gasoline.FuelSystem do
  @moduledoc """
  Represents the fuel system of a gasoline engine.
  """
  use GenServer

  def start_link(_) do
    GenServer.start_link(__MODULE__, nil, name: __MODULE__)
  end

  @impl true
  def init(_) do
    {:ok, %{fuel_pressure: 0}}
  end
end
