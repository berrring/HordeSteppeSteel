# Team Arsenal — Final process document

## Checkpoint 3 and Alpha build history

The optimization pass measured all three board sizes with Roblox MicroProfiler, Scene Analysis, and client frame timing. The renderer reuses same-map terrain, and small scenery now follows the client camera. [Benchmarks and limitations](checkpoint3/PERFORMANCE.md)

The interface revision puts army and settlement actions in a bottom dock. Recruitment and construction open horizontal card shelves, and the menu and cards share the campaign's imported mesh library. Screenshot comparisons and desktop and simulator checks are recorded with the build. [Interface verification](checkpoint3/MANUAL_TESTING.md)

Checkpoint 3 remains a separate academic build in `Checkpoint3.rbxlx`. The final Checkpoint 4 submission is `Horde-2.0-Alpha.rbxlx`; it packages the evolved campaign while preserving the earlier places. The production art path is Blender → vertex-colored GLB → Studio 3D Importer → reusable MeshParts in the campaign asset library. The renderer clones those assets by terrain, faction, and unit role. The shared map profile defines supported sizes, river parameters, settlements, and objectives.

The server continues to validate currency and orders. The client handles the field guide, selection groups, and combat cues. The four additional civilization profiles are expansion data for the rules and renderer. The primary menu remains Mongol versus Rus.

The instructor’s Checkpoint 3 hand-in calls for four independent classmate sessions, the top five observed issues, and a balance change list with reasons. The [playtest sheet](checkpoint3/PLAYTEST.md) preserves the observation form. The portable place keeps Play-session checkpoints, and persistent saves are deferred. [Build and test materials](checkpoint3/README.md)

Original process entry dated December 3, 2026. See the [submission index](../SUBMISSION_INDEX.md) for the current package.

## 1. Summary

**Course status: submitted and complete.** Team Arsenal reported completion on December 17, 2026. The final build is [Horde 2.0 Alpha](Horde-2.0-Alpha.rbxlx). See the [implemented features and function map](checkpoint3/CHANGELOG.md). The checkpoint notes below describe the earlier course builds.

- A turn-based strategy game built in Roblox Studio with Luau.
- In Checkpoint 2, the player commands the Mongols against Rus on a 12×12 board.
- The player moves armies, fights, recruits units and builds to fund later turns.
- The server resolves orders, paid AI actions and capital victory or defeat.
- The preserved academic builds are [CP1](Checkpoint1.rbxl), [CP2](Checkpoint2.rbxl) and [CP3](Checkpoint3.rbxlx). The submitted Checkpoint 4 build is [Horde 2.0 Alpha](Horde-2.0-Alpha.rbxlx). Requirements and evidence are listed in the [submission index](../SUBMISSION_INDEX.md). People-dependent checks are recorded in the [review forms](HUMAN_EVIDENCE_FORMS.md) and [CP3 playtest sheet](checkpoint3/PLAYTEST.md).

## 2. Team and roles

- **Aziret — campaign controller and turn loop.** GameManager, Match orchestration and terminal outcomes.
- **Ayaz — economy and HUD.** Costs, income, recruitment, buildings and feedback.
- **Iskender — combat and enemy AI.** Combat calculation, retreat rules and Rus decisions.
- **Alen — map, camera and visuals.** Board presentation, crossing markers, models and camera.

These are the documented subsystem assignments. Individual contributions and AI assistance are recorded in the links below. See the [CP1 contribution evidence](checkpoint1/TEAM_CONTRIBUTIONS_CHECKPOINT_1.md) for recorded contributions and the [AI log](../AI_TRANSPARENCY.md) for assistance disclosure.

## 3. Pipeline

1. Edit Luau in the relevant source tree. [CP1](checkpoint1/src), [CP2](src) and [Alpha](checkpoint3/src) mirror their Studio services.
2. Keep unit, color and terrain definitions in shared modules. Author or preserve model templates in the place's `ServerStorage.HordeAssets`. The renderer builds the board and selects the templates or native equivalents for play.
3. Sync changes to a working copy of the standalone place in the corresponding services. Use the [Roblox README](README.md) for the optional model package build. The package and the standalone place files are separate deliverables.
4. Start Play in Studio. Run the manual campaign route and, when rules change, the focused server checks described in the [manual checklist](MANUAL_CHECKLIST.md).
5. Save and version the standalone place. Record the exact build, seed and outcome with its evidence. For independent verification, repeat the run from a clean download.

See the [architecture sketch](#architecture-sketch) below.

## 4. Key decisions

- **2026-11-26, Roblox Studio as the active engine.** This is the first checkpoint date on record for the active engine. Standalone places give reviewers a direct entry point and a client/server split. The earlier Godot implementation stayed archived.
- **2026-12-02, shared combat calculation.** The AI scores attacks with the same rules the server uses. Separate formulas were rejected because their estimates could diverge from results.
- **2026-12-02, server commits combat and retreat.** The calculator returns a result and Match applies it to state. A calculator that directly owns mutable state was rejected to keep previews and tests independent of mutation.
- **2026-12-03, native geometry for active maps.** Native parts were visible in Studio where opaque legacy mesh geometry failed to render. Reusing the opaque visual geometry for play was rejected. The original models remain in the showcase.
- **2026-12-03, separate checkpoint places.** Preserve the authored CP1 road map and open CP2 directly on the expanded board. A single build that mixes the two grading scopes was rejected.

Dates reflect documented checkpoint or implementation evidence. See [Decision Log](../DECISION_LOG.md).

## 5. Problems and fixes

- **Opaque Horse Archer rendered invisible.** The source hierarchy existed in Studio but its opaque mesh was unavailable for editing. Native geometry restored a visible miniature. [Asset evidence](checkpoint1/docs/Checkpoint1-Assets.md)
- **A repeated build could be requested from the UI.** Match now enforces the once-only rule, and the HUD reports “Already built.” The recorded repeat charged nothing. [CP2 checks](CHECKPOINT_REVIEW.md)
- **Overlapping or stale turn requests.** The server validates phase and turn tickets. The checks record rejected duplicates and stale requests. [Manual checklist](MANUAL_CHECKLIST.md)

## 6. What was cut

- Separate tactical battle scene and replay, procedural audio and dual-mode camera remain in the Godot reference. The CP2 build uses map combat and the strategy camera.
- Persistent saves are deferred. Checkpoints exist only during the running Studio session.
- Additional playable factions are outside the graded CP2 scope. Frontier Skirmish contains the optional prototype.
- The archived showcase meshes remain available as reference. Portable native equivalents are used on active maps.

## 7. AI use log

See [AI Transparency](../AI_TRANSPARENCY.md). For this hand-in, Codex consolidated existing source and checkpoint evidence into the documentation and demo checklist. Individual review evidence is recorded where available in the linked log.

## 8. Assets and credits

Use the [unified credits and permissions table](checkpoint3/ASSET_CREDITS.md) for Blender, audio, native parts and legacy assets.

- **Portable units, settlements and terrain.** Roblox native geometry from [CampaignArt](src/ServerScriptService/HordeServer/CampaignArt.luau) and [Renderer](src/ServerScriptService/HordeServer/Renderer.luau). Project attribution is Team Arsenal. Individual art attribution and separate redistribution terms are unconfirmed.
- **Refined showcase and original mounted archer reference.** Preserved in [HordeSteppeSteel.rbxm](HordeSteppeSteel.rbxm). See the [asset inventory](checkpoint1/docs/Checkpoint1-Assets.md) for model names and origins. Original authors, external source URLs and licences are unconfirmed.
- **Engine and native primitives.** Roblox Studio by Roblox. See the [Roblox Studio documentation](https://create.roblox.com/docs/studio/setup). This credit does not grant rights to any third-party asset.

## 9. How to run

Download the selected revision from the [submission index](../SUBMISSION_INDEX.md). Extract the ZIP, open that checkpoint's place in Roblox Studio, then press **Play → New campaign → Start campaign**. Select an army, move to a marked tile and end the turn. Use the [Horde 2.0 Alpha](Horde-2.0-Alpha.rbxlx) for the Checkpoint 4 defense; use [CP3-RC1](checkpoint3/PLAYTEST_CANDIDATE.md) as the frozen Checkpoint 3 peer-test reference.

## Architecture sketch

```text
Player → Campaign UI and CameraController
              │ order via Command remote
              ▼
           GameManager → Match (authoritative state and order validation)
                            ├─ Board / Config (path costs, terrain, roster)
                            ├─ Economy (costs and income)
                            ├─ Combat (damage and outcome calculation)
                            └─ AI (Rus orders; uses shared combat rules)
              │
              ├─ committed snapshot / feedback → Campaign UI
              └─ Renderer / CampaignArt → Workspace board and units
```

CP3 extends the same authority boundary.

```text
Campaign UI / group selection → Command → GameManager → Match / Board
Client renderer and HUD ← server snapshot ← committed order / AI turn
Combat effects and CampaignAudio ← CombatCue and committed action feedback
Workspace board ← server Renderer ← imported MeshPart library
Camera and Scenery → client-only presentation
```

## Known issues

1. Small landscape viewports can crowd map labels. Pan or zoom to read a covered label.
2. Physical touch testing remains open. Studio landscape simulation is not a device test.
3. Checkpoints reset when the Play server closes.
4. Legacy showcase mesh references may warn or render invisibly. CP1 and CP2 use native equivalents on their boards. CP3 and Alpha reference imported meshes whose availability depends on Roblox asset permissions.
5. Independent classmate balance and second-account checks remain open.
6. Frontier Skirmish factions lack a separate human balance pass.
7. CP3 physical-device performance and hosted audio access remain open. See [the performance report](checkpoint3/PERFORMANCE.md) and [candidate checks](checkpoint3/PLAYTEST_CANDIDATE.md).

## Checkpoint 4 release and defense

The Alpha place is in GitHub `main` at integration commit `174631f`. The exact build SHA-256 and remaining second-account and human-playtest gates are in [the Checkpoint 4 release checklist](CHECKPOINT4_RELEASE.md). The six-minute pitch, demo route, Q&A prompts, and practice sheet are in [the defense run sheet](CHECKPOINT4_DEFENSE.md). Exact-Alpha opening and automated victory clips are under `checkpoint3/evidence/cp4`; label the victory clip as automated rather than a human defense demo.

## One-minute CP2 demo and hand-in

- **0–15 s:** Open the CP2 campaign and select a Mongol army.
- **15–30 s:** Show reachable tiles and an attack, or show a recorded legal retreat if the opening cannot reach combat in time.
- **30–45 s:** Open a city and show paid recruitment or construction. Use a prepared campaign state for a repeatable one-minute demo.
- **45–60 s:** End Turn and show Rus responding and control returning to the player.
- Submit the [repository](https://github.com/berrring/HordeSteppeSteel), [CP2 build](Checkpoint2.rbxl), [manual recordings](MANUAL_CHECKLIST.md) and the cut list above.
- The final course submission is recorded in the [submission index](../SUBMISSION_INDEX.md). The archived forms identify evidence that was not recorded.
