#include "led_driver.h"
#include "sets.h"

void toggleDND() {
  Mode next;
  if (currentMode() == Mode::DND) {
    const uint8_t previous = (uint8_t)db[kk::dnd_return_mode];
    next = previous < CYCLE_COUNT ? (Mode)previous : Mode::LAMP;
  } else {
    db[kk::dnd_return_mode] = (uint8_t)currentMode();
    next = Mode::DND;
  }
  db[kk::mode] = (uint8_t)next;
  db[kk::dnd] = (next == Mode::DND);
  db.update();
  showModeIndicator(next);
}

void renderDND() {
  static Timer tmr(30);
  static uint8_t breath = 30;
  static int8_t  dir    = 1;

  if (!tmr.period()) return;

  if (!cfg::power()) {
    fill_solid(leds, LED_AMOUNT, CRGB::Black);
    FastLED.setBrightness(0);
    showLedsSafe();
    return;
  }

  breath += dir;
  if (breath >= 100) { breath = 100; dir = -1; }
  if (breath <= 30)  { breath = 30;  dir =  1; }

  fill_solid(leds, LED_AMOUNT, CRGB::Red);
  applyGlobalBrightness((uint8_t)map(breath, 0, 100, 0, 255));
  showLedsSafe();
}
