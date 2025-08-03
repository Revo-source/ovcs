defmodule VmsCore.AutoTuner do
  @moduledoc """
  This module is responsible for the auto-tuning feature.
  It logs sensor data, analyzes it, and creates a base map of optimal engine parameters.
  """
  use GenServer

  @data_file "sensor_data.log"

  def start_link(_) do
    GenServer.start_link(__MODULE__, nil, name: __MODULE__)
  end

  @impl true
  def init(_) do
    # Subscribe to the message bus to receive sensor data
    VmsCore.Bus.subscribe("messages")
    {:ok, %{}}
  end

  @impl true
  def handle_info(%VmsCore.Bus.Message{name: :rotation_per_minute, value: rpm}, state) do
    log_sensor_data(:rpm, rpm)
    {:noreply, state}
  end

  def handle_info(%VmsCore.Bus.Message{name: :coolant_temperature, value: temp}, state) do
    log_sensor_data(:coolant_temperature, temp)
    {:noreply, state}
  end

  def handle_info(%VmsCore.Bus.Message{name: :throttle_position, value: pos}, state) do
    log_sensor_data(:throttle_position, pos)
    {:noreply, state}
  end

  def handle_info(%VmsCore.Bus.Message{}, state) do
    # Ignore other messages
    {:noreply, state}
  end

  defp log_sensor_data(sensor, value) do
    File.write(@data_file, "#{NaiveDateTime.utc_now()},#{sensor},#{value}\n", [:append])
  end

  def read_sensor_data() do
    case File.read(@data_file) do
      {:ok, data} ->
        data
        |> String.split("\n", trim: true)
        |> Enum.map(fn line ->
          [timestamp, sensor, value] = String.split(line, ",")
          %{timestamp: timestamp, sensor: String.to_atom(sensor), value: String.to_float(value)}
        end)
      {:error, _} ->
        []
    end
  end

  def analyze_data() do
    sensor_data = read_sensor_data()

    rpms = Enum.filter(sensor_data, fn(d) -> d.sensor == :rpm end)
    avg_rpm = Enum.map(rpms, &(&1.value)) |> Enum.sum() / Enum.count(rpms)

    temps = Enum.filter(sensor_data, fn(d) -> d.sensor == :coolant_temperature end)
    avg_temp = Enum.map(temps, &(&1.value)) |> Enum.sum() / Enum.count(temps)

    positions = Enum.filter(sensor_data, fn(d) -> d.sensor == :throttle_position end)
    avg_position = Enum.map(positions, &(&1.value)) |> Enum.sum() / Enum.count(positions)

    %{
      avg_rpm: avg_rpm,
      avg_temp: avg_temp,
      avg_position: avg_position
    }
  end

  def create_base_map(analysis_results) do
    # For now, the base map is just the average values
    analysis_results
  end

  def apply_base_map(base_map) do
    # For now, we just log the base map
    Logger.info("Applying base map: #{inspect(base_map)}")
    :ok
  end
end
