#ifndef ENGINE_CONTROLLER_H
#define ENGINE_CONTROLLER_H

#include "Controller.h"

class EngineController : public Controller {
public:
  EngineController(
    MainBoard* mainBoard,
    ExpansionBoard* expansionBoard1,
    ExpansionBoard* expansionBoard2,
    Crc* configurationCrc,
    SerialTransfer* serialTransfer
  );
  void begin();
  void loop();

  void setFuelInjectorValue(int value);
  void setIgnitionTimingValue(int value);

private:
  int fuelInjectorValue;
  int ignitionTimingValue;
};

#endif
