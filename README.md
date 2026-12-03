# QuestLedger

QuestLedger is a Lua quest tracker and route planner for WoW Forever. Its Northshire scenario covers Kobold Camp Cleanup (7), Wolves Across the Border (33), and Investigate Echo Ridge (15).

## Run the offline demo

Open [Open-Quest-Event-Demo.html](Open-Quest-Event-Demo.html) and use **Accept quest**, **Complete objective**, and **Turn in quest**. This browser replay shows the Lua add-on's captured responses to simulated WoW `QUEST_LOG_UPDATE` events for Kobold Camp Cleanup (quest 7). At a fixed Gate start, the Atlas route goes from Camp → Abbey (94 s total) to Abbey (12 s), then clears (0 s). Live WoW Forever verification is pending.

Extract the ZIP. Open **Open-Demo.html** in a browser. Choose **Atlas** or **Exact minimum**, then use **Complete next stage** to update the route. Use **Reset scenario** to restore all nine stages. This page uses route output exported by the same Lua planner in the add-on.

On Windows x64, **Start-Demo.cmd** runs the Lua planner interactively. Press Enter to finish the next stage, `x` to switch method, `w` to print the travel edges, `r` to reset and `q` to quit. The bundled Lua 5.1.5 runtime includes its license. With another Lua 5.1 installation, run `lua offline/demo.lua` from the project directory.

## Install in Forever

1. Close the client. Copy the inner **QuestLedger** folder containing `QuestLedger.toc` into the client's `Interface/AddOns` folder. The manifest should end up at `Interface/AddOns/QuestLedger/QuestLedger.toc`.
2. Enable **QuestLedger** in the character-select AddOns menu and enter the game. The manifest targets interface **16001**.
3. Type `/ql demo`, `/ql compare`, then try `/ql exact` and `/ql atlas`. Use **Finish next** to act on the simulated route.
4. To read the live quest log, type `/ql live`. Click **Replan** or let quest log events refresh the panel. Use `/ql from Abbey` to set a starting point or `/ql from auto` to use map position when available.

Live mode plans stages for mapped quests already in the log. The offline scenario also demonstrates pickups and the dependency of quest 15 on turning in quest 7. Unmapped quests are listed separately. Waypoints and travel weights approximate Northshire, and the route omits combat, gathering and quest dialogue time. Client integration was tested against mock WoW APIs. Use the [live test checklist](docs/Live-WoW-test.md) to verify a running Forever client.

## Explain the result

From Gate, Atlas returns 315 s and Exact returns the model's 220 s minimum. The 95 s gap is about 43% of the exact route. Atlas adapts Savaş Takan's edge-routing heuristic by adding zero-cost self-loops for currently eligible quest stages. Each round favors coverage and then lower travel cost. Some routes that look good in the current round require extra travel later. Exact compares legal stage sequences using all-pairs shortest travel legs and reconstructs the minimum open walk. Exact mode is limited to five quests.

- [Report](docs/Report.pdf) and [presentation](docs/Presentation.pdf)
- [Class diagram and redraw version](docs/Class-diagram.pdf), [printable design defense](docs/Design-defense.pdf), and [speaker notes](docs/Demo-and-design.md)
- Run `runtime\lua51.exe tests\test.lua` on Windows, or `lua tests/test.lua` with Lua 5.1. Eleven suites cover planner correctness, all 384 Northshire start and stage combinations, and the game shell with mock APIs.
- Run `runtime\lua51.exe tests\simulated-quest.lua` (or `lua tests/simulated-quest.lua` with Lua 5.1) to reproduce the quest lifecycle test. The harness loads the add-on manifest, dispatches each simulated event, and checks the text written to the panel.
- Rebuild the browser demo with `node offline/build-demo.cjs` on Windows with Node.js and the bundled Lua runtime.
