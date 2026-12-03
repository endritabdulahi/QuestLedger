# Live WoW Forever verification

The project targets interface 16001. The in-game check is pending because the client is not installed on the development PC. Use the intended Forever client and a character with a supported Northshire quest, preferably an early Human character.

1. With the game closed, copy the inner QuestLedger folder into the client's Interface/AddOns directory. Confirm you can see QuestLedger.toc directly inside it.
2. Enable QuestLedger at character selection. Enter the game and run `/ql demo` and `/ql compare`. Expect Atlas 315 s and Exact 220 s from Gate. Confirm `/ql atlas` and `/ql exact` each display the expected route.
3. Accept quest 7 (Kobold Camp Cleanup) or 33 (Wolves Across the Border). Run `/ql live`. Confirm the quest is shown as an objective. Use `/ql from auto` for map-based start selection, or `/ql from Abbey` for a known manual start.
4. Complete the quest objective in the game. With the panel visible, confirm the next stage becomes turn-in. Turn the quest in and confirm it leaves the active route. If available, accept quest 15 (Investigate Echo Ridge) and check that it appears.
5. Record the client build, supported quest and result for each step. If a step fails, capture the on-screen message and any Lua error.

The offline lifecycle test passed with simulated WoW `QUEST_LOG_UPDATE` events and a mock quest log. Quest 7 appeared as an objective after acceptance, changed to turn-in after objective completion, and left the tracker on turn-in. See [the event replay](../Open-Quest-Event-Demo.html) and [the captured test output](../tests/simulated-quest-verification.txt).
