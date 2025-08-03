#include "EngineController.h"
#include "Debug.h"

EngineController::EngineController(
  MainBoard* mainBoard,
  ExpansionBoard* expansionBoard1,
  ExpansionBoard* expansionBoard2,
  Crc* configurationCrc,
  SerialTransfer* serialTransfer
) : Controller(mainBoard, expansionBoard1, expansionBoard2, configurationCrc, serialTransfer) {
  // Constructor
}

void EngineController::begin() {
  // Initialization
  Debug.println("EngineController::begin()");
}

void EngineController::loop() {
  // Main loop
}

void EngineController::setFuelInjectorValue(int value) {
  this->fuelInjectorValue = value;
  Debug.print("Setting fuel injector value to: ");
  Debug.println(value);
}

void EngineController::setIgnitionTimingValue(int value) {
  this->ignitionTimingValue = value;
  Debug.print("Setting ignition timing value to: ");
  Debug.println(value);
}
