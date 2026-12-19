#include "../src/dnd_policy.h"

static_assert(!effectiveDnd(false, FocusPhase::Idle), "no reason");
static_assert(effectiveDnd(false, FocusPhase::Work), "Pomodoro work");
static_assert(!effectiveDnd(false, FocusPhase::Break), "break is not focus");
static_assert(effectiveDnd(true, FocusPhase::Idle), "manual DND survives timer pause/stop/done");
static_assert(effectiveDnd(true, FocusPhase::Work), "both reasons");
static_assert(effectiveDnd(true, FocusPhase::Break), "manual DND survives break");

int main() {}
