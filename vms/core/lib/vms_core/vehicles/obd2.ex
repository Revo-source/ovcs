defmodule VmsCore.Vehicles.OBD2 do
  @moduledoc """
    Implements a basic OBD2 mapper reading RPM, speed, coolant temperature and throttle position
  """
  use GenServer
  require Logger
  alias VmsCore.{Bus}
  alias Decimal, as: D
  alias Cantastic.{Signal, Receiver, Emitter, Frame}

  @zero D.new(0)
  @loop_period 20

  def start_link(_) do
    GenServer.start_link(__MODULE__, nil, name: __MODULE__)
  end

  @impl true
  def init(_) do
    :ok = Receiver.subscribe(self(), :obd2, ["response"])
    :ok = Emitter.configure(:obd2, "command", %{
      parameters_builder_function: :default,
      initial_data: %{
        "data_length" => 0x02,
        "mode" => "current",
        "pid" => "rotation_per_minute"
      }
    })
    {:ok, timer} = :timer.send_interval(@loop_period, :loop)
    {:ok, %{
      loop_timer: timer,
      rotation_per_minute: @zero,
      speed: @zero,
      coolant_temperature: @zero,
      throttle_position: @zero,
      current_pid: "rotation_per_minute"
    }}
  end

  @impl true
  def handle_info(:loop, state) do
    state = state
      |> emit_commands()
      |> emit_metrics()

    {:noreply, state}
  end

  def handle_info({:handle_frame, %Frame{name: "response", signals: %{"pid" => %Signal{value: "rotation_per_minute"}} = signals}}, state) do
    %{"value" => %Signal{value: value}} = signals
    {:noreply, %{
      state |
        rotation_per_minute: value |> D.mult("0.25")
      }
    }
  end

  def handle_info({:handle_frame, %Frame{name: "response", signals: %{"pid" => %Signal{value: "speed"}} = signals}}, state) do
    %{"value" => %Signal{raw_value: raw_value}} = signals
    <<value::little-integer-size(8), _::binary>> = raw_value
    {:noreply, %{
      state |
        speed: D.new(value)
      }
    }
  end

  def handle_info({:handle_frame, %Frame{name: "response", signals: %{"pid" => %Signal{value: "coolant_temperature"}} = signals}}, state) do
    %{"value" => %Signal{raw_value: raw_value}} = signals
    <<value::little-integer-size(8), _::binary>> = raw_value
    {:noreply, %{
      state |
        coolant_temperature: D.new(value) |> D.sub(40)
      }
    }
  end

  def handle_info({:handle_frame, %Frame{name: "response", signals: %{"pid" => %Signal{value: "throttle_position"}} = signals}}, state) do
    %{"value" => %Signal{raw_value: raw_value}} = signals
    <<value::little-integer-size(8), _::binary>> = raw_value
    {:noreply, %{
      state |
        throttle_position: D.new(value) |> D.mult(100) |> D.div(255)
      }
    }
  end

  defp emit_commands(state) do
    :ok = Emitter.update(:obd2, "command", fn (data) ->
      %{data | "pid" => state.current_pid}
    end)
    Emitter.send_frame(:obd2, "command")

    next_pid = case state.current_pid do
      "speed" -> "rotation_per_minute"
      "rotation_per_minute" -> "coolant_temperature"
      "coolant_temperature" -> "throttle_position"
      "throttle_position" -> "speed"
    end
    %{state | current_pid: next_pid}
  end

  defp emit_metrics(state) do
    Bus.broadcast("messages", %Bus.Message{name: :rotation_per_minute, value: state.rotation_per_minute, source: __MODULE__})
    Bus.broadcast("messages", %Bus.Message{name: :speed, value: state.speed, source: __MODULE__})
    Bus.broadcast("messages", %Bus.Message{name: :coolant_temperature, value: state.coolant_temperature, source: __MODULE__})
    Bus.broadcast("messages", %Bus.Message{name: :throttle_position, value: state.throttle_position, source: __MODULE__})
    state
  end

  def read_dtcs() do
    :ok = Emitter.update(:obd2, "command", fn (data) ->
      %{data | "mode" => "dtc"}
    end)
    Emitter.send_frame(:obd2, "command")
  end

  def clear_dtcs() do
    :ok = Emitter.update(:obd2, "command", fn (data) ->
      %{data | "mode" => "clear_dtc"}
    end)
    Emitter.send_frame(:obd2, "command")
  end

  def handle_info({:handle_frame, %Frame{name: "response", signals: %{"pid" => %Signal{value: "dtc"}} = signals}}, state) do
    # TODO: Parse DTCs
    {:noreply, state}
  end
end
