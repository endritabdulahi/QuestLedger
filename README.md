# QuestLedger

Project 2 for Software Engineering for AI. QuestLedger is a Lua quest tracker and route planner for WoW Forever. Its Northshire scenario covers Kobold Camp Cleanup (7), Wolves Across the Border (33), and Investigate Echo Ridge (15).

## Run the offline demo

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
- Rebuild the browser demo with `node offline/build-demo.cjs` on Windows with Node.js and the bundled Lua runtime.

## References and contributions

- [Savaş Takan's Atlas implementation](https://github.com/savastakan/atlas) and [Atlas paper](https://papers.ssrn.com/sol3/papers.cfm?abstract_id=6099031).
- [Wayfarer's Atlas add-on reference](https://github.com/tugra8005/wayfarers-atlas) and its [journey planner demonstration](https://claude.ai/artifact/WvbojRiKXpqAH34kraFgXh).
- Forever quest data for [Kobold Camp Cleanup](https://www.wowhead.com/forever/quest=7/kobold-camp-cleanup), [Wolves Across the Border](https://www.wowhead.com/forever/quest=33/wolves-across-the-border), and [Investigate Echo Ridge](https://www.wowhead.com/forever/quest=15/investigate-echo-ridge).
- Design vocabulary from the course Beamer decks, Alexander Shvets's *Dive Into Design Patterns*, and Harry Percival and Bob Gregory's *Architecture Patterns with Python*.

Implementation and documentation were developed with AI assistance. Git history records the implementation, checkpoint and submission work. Course member names, IDs and individual contributions can be added here with the group's verified details.

## Submission

See [GitHub and GitHub Pages setup](docs/GitHub-submission.md). The private course cover sheet accompanies the ZIP.
