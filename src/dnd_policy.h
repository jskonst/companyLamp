#pragma once

// Paused/stopped/completed timers do not claim group focus.
enum class FocusPhase { Idle, Work, Break };

constexpr bool effectiveDnd(bool manual, FocusPhase phase) {
  return manual || phase == FocusPhase::Work;
}

FocusPhase pomodoroFocusPhase();
