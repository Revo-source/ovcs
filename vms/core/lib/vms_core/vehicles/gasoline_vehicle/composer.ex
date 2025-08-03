defmodule VmsCore.Vehicles.GasolineVehicle.Composer do
  @moduledoc """
    Combine all the modules required to run the GasolineVehicle car
  """
  defdelegate generic_controllers, to:  VmsCore.Vehicles.GasolineVehicle.Composer.GenericController
  defdelegate dashboard_configuration, to:  VmsCore.Vehicles.GasolineVehicle.Composer.Dashboard

  alias VmsCore.Components.{
    Bosch,
    OVCS,
    Volkswagen.Polo9N,
    Gasoline,
  }
  alias VmsCore.{Managers, Vehicles, Vehicles.GasolineVehicle}

  def children do
    [
      # Controllers
      %{
        id: GasolineVehicle.FrontController,
        start: {
          OVCS.GenericController,
          :start_link, [%{
            process_name: GasolineVehicle.FrontController,
            control_digital_pins: true,
            control_other_pins: false,
            enabled_external_pwms: []
          }]
        }
      },
      %{
        id: GasolineVehicle.ControlsController,
        start: {
          OVCS.GenericController,
          :start_link, [%{
            process_name: GasolineVehicle.ControlsController,
            control_digital_pins: true,
            control_other_pins: false,
            enabled_external_pwms: [0]
          }]
        }
      },
      %{
        id: GasolineVehicle.RearController,
        start: {
          OVCS.GenericController,
          :start_link, [%{
            process_name: GasolineVehicle.RearController,
            control_digital_pins: true,
            control_other_pins: false,
            enabled_external_pwms: []
          }]
        }
      },

      # VwPolo
      {Polo9N.Dashboard, %{
        contact_source: Polo9N.IgnitionLock,
        rotation_per_minute_source: Gasoline.Engine
      }},
      {Polo9N.ABS, %{
        contact_source: Polo9N.IgnitionLock,
        rotation_per_minute_source: Gasoline.Engine
      }},
      {Polo9N.PassengerCompartment, []},
      {Polo9N.IgnitionLock, []},
      {Polo9N.PowerSteeringPump, %{
        selected_gear_source: Managers.Gear
      }},
      {Polo9N.FakeOilPressureSensor, %{
        controller: GasolineVehicle.FrontController,
        relay_pin: 3,
        rotation_per_minute_source: Gasoline.Engine
      }},

      #Bosch
      {Bosch.IBoosterGen2, %{
        selected_control_level_source: Managers.ControlLevel,
        contact_source: Polo9N.IgnitionLock,
        controller: GasolineVehicle.FrontController,
        power_relay_pin: 5
      }},

      # OVCS
      {OVCS.RadioControl.Steering, %{
        radio_control_channel: 1
      }},
      {OVCS.RadioControl.Throttle, %{
        radio_control_channel: 2
      }},
      {OVCS.RadioControl.RequestedControlLevel, %{
        radio_control_channel: 5
      }},
      {OVCS.RadioControl.Direction, %{
        radio_control_channel: 6
      }},
      {OVCS.ROSControl.Steering, %{}},
      {OVCS.ROSControl.Throttle, %{}},
      {OVCS.ROSControl.Direction, %{}},
      {Managers.ControlLevel, %{
        requested_control_level_source: OVCS.RadioControl.RequestedControlLevel,
        requested_gear_sources: %{
          manual: OVCS.Infotainment,
          radio: nil,
          autonomous: nil
        },
        requested_direction_sources: %{
          manual: nil,
          radio: OVCS.RadioControl.Direction,
          autonomous: ROSControl.Direction
        },
        requested_throttle_sources: %{
          manual: OVCS.ThrottlePedal,
          radio: OVCS.RadioControl.Throttle,
          autonomous: ROSControl.Throttle
        },
        requested_steering_sources: %{
          manual: nil,
          radio: OVCS.RadioControl.Steering,
          autonomous: ROSControl.Steering
        },
        manual_breaking_source: Bosch.IBoosterGen2,
        radio_breaking_source: OVCS.RadioControl.Throttle,
        default_control_level: :manual,
        ready_to_drive_source: Vehicles.GasolineVehicle,
        speed_source: Polo9N.ABS,
      }},
      {Managers.Gear, %{
        selected_control_level_source: Managers.ControlLevel,
        ready_to_drive_source: Vehicles.GasolineVehicle,
        speed_source: Polo9N.ABS,
        contact_source: Polo9N.IgnitionLock
      }},
      {OVCS.ThrottlePedal, %{
        controller: GasolineVehicle.ControlsController,
        throttle_a_pin: 0,
        throttle_b_pin: 1
      }},
      {Vehicles.GasolineVehicle.OVCSCANForwarder, %{
        passenger_compartement_source: Polo9N.PassengerCompartment,
        speed_source: Polo9N.ABS
      }},
      {OVCS.Infotainment, []},
      {OVCS.SteeringColumn, %{
        selected_control_level_source: Managers.ControlLevel,
        power_relay_controller: GasolineVehicle.FrontController,
        power_relay_pin: 6,
        actuation_controller: GasolineVehicle.ControlsController,
        direction_pin: 1,
        external_pwm_id: 0
      }},
      {OVCS.WaterPump, %{
        controller:  GasolineVehicle.FrontController,
        power_relay_pin: 4,
        selected_gear_source: Managers.Gear
      }},

      {VmsCore.Status, %{
        ready_to_drive_source: Vehicles.GasolineVehicle,
        vms_status_source: Vehicles.GasolineVehicle,
        bms_status_source: nil
      }},
      {VmsCore.Components.OVCS.Status, %{
        bms_status_source: nil
      }},
      # Vehicle
      {Vehicles.GasolineVehicle, []},
    ]
  end
end
