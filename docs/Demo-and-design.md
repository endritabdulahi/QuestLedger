# QuestLedger classroom demo and design defense

## Speaker notes

1. **QuestLedger.** Open the browser demo before presenting. Start at Gate and explain that the panel is a quest-stage tracker for a small Northshire map.
2. **Three quests, nine steps.** Explain the three stages of each quest. Point to the requirement that Kobold Camp Cleanup be handed in before Investigate Echo Ridge can be picked up.
3. **From arcs to stages.** Draw a zero-cost loop at Abbey with the current quest stage as its ID. Road edges cost time. Atlas selects an eligible-stage chain, favoring coverage and then lower cost, and repeats after updating the stage state.
4. **Exact finds 220 s.** Compare both methods on the untouched Gate scenario. Switch from Atlas to Exact and identify the change in ordering. The 95-second difference is a model result. Describe Floyd–Warshall travel legs and memoized enumeration of legal actions.
5. **Finish and replan.** Finish one action, check the changed start and next stop, reset, and note that the game shell reads quest updates in live mode. A mock client exercised slash commands and the event handler. Model travel costs exclude time spent on objectives.
6. **Replay simulated game events.** Open [Open-Quest-Event-Demo.html](../Open-Quest-Event-Demo.html). Accept quest 7 to see Camp followed by Abbey (94 s from Gate), complete the objective to see Abbey only (12 s), and turn in to clear the tracker and route. The replay uses output captured from the add-on after simulated `QUEST_LOG_UPDATE` events. Live WoW Forever verification is pending.

## Diagram to redraw

Draw `Addon → Tracker → Planner → Atlas`. Below Planner, draw `Graph` and connect both Planner and Atlas to it. Draw `Catalog → Graph` to show who builds the map. Label the chain with `snapshot`, `route`, `plan` and `round`. Circle `optimum` beside `plan` to show the independent comparison.

## Design choices you can point to

| Topic | Code and rationale |
|---|---|
| Single Responsibility | `Catalog.buildGraph` owns data, `Tracker.snapshot` translates quest state and `Planner.plan` computes routes. |
| Open/Closed | Extend the quest table and graph data without changing Atlas's coverage algorithm. The current game UI and exact-mode cap still bound the product's scale. |
| Liskov Substitution | Atlas and the reconstructed exact planner expose the same route fields to the UI for solvable inputs. They are alternate implementations of that result contract. An unreachable exact plan can return an infinite minimum through its separate score result. |
| Interface Segregation | `Atlas.round` receives the road and stage graph plus required edge keys. It needs no quest log, map API or frame methods. |
| Dependency Inversion | `Tracker.snapshot(rows, completed)` consumes normalized rows and a completion callback. The game shell supplies the API-dependent callback and tests supply a simple function. |
| Facade | `Tracker.route(start, state)` gives the UI a one-call path through map construction and planning. |
| Adapter | `QuestLog.read` normalizes modern and legacy quest-log records before passing them to Tracker. |
| Factory Method | `Reader.read` calls `createRow(index)`. ModernReader and LegacyReader override the method to create normalized records using their respective APIs. |
| Chain of Responsibility | The modern handler claims supported quest-log reads. It passes the environment to the legacy handler when the modern API is unavailable. |

**Why exact at all?** It supplies a small-instance reference, checks feasibility and reveals the heuristic cost gap. **Why cap exact?** The number of stage sequences grows with the quest count. **How is success tested?** The Lua suite checks continuity, stage order and the reconstructed minimum across all 384 Northshire profiles and starts.

The in-game log path is `Addon → QuestLog.read → modern → legacy (fallback)`. Draw Reader above ModernReader and LegacyReader. Label their shared method `createRow(index)`.
