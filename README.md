# Horde: Steppe & Steel

Team Arsenal's turn-based strategy game runs in **Roblox Studio**. The [submission index](SUBMISSION_INDEX.md) links the exact builds, test results, recordings and review forms for Checkpoints 1–4. Horde 2.0 Alpha is the final build submitted for Checkpoint 4.

## Play

**Engine:** Roblox Studio with Luau. The last documented Studio version is 0.749.0.7491426 from December 3. Install Studio and sign in before opening the selected place below.

Download the selected revision from **Code → Download ZIP**, extract it, and open one of these files using **File → Open from File** in Roblox Studio. Press **Play → New campaign → Start campaign**. The places include their runtime scripts. Alpha uses Roblox-hosted meshes and sound effects. Accounts without mesh permissions may see incomplete scenery.

| Build | What to play |
| --- | --- |
| [Horde 2.0 Alpha](Roblox/Horde-2.0-Alpha.rbxlx) | Final course build with city development, Silk Road trade, encounter camera, updated battlefield art and campaign UI. [Release features](Roblox/checkpoint3/CHANGELOG.md). |
| [Checkpoint 1](Roblox/Checkpoint1.rbxl) | Mongols versus Rus on the original 12-province road map. Start here for the short turn-loop demo. |
| [Checkpoint 2](Roblox/Checkpoint2.rbxl) | Mongols versus Rus on the 12×12 strategy board, with retreat, recruitment, construction and a stronger AI. |
| [Checkpoint 3](Roblox/Checkpoint3.rbxlx) | Mongols versus Rus with imported Eastern Frontier art, a bottom command bar, and a first-turn tutorial. [CP3-RC1 build identity](Roblox/checkpoint3/PLAYTEST_CANDIDATE.md). |
| [Frontier Skirmish](Roblox/FrontierSkirmish.rbxl) | Choose Mongols, Cumans, Byzantines, Seljuks or Khwarazm against Rus. Optional prototype outside the graded checkpoint scope. |

Select an army or settlement. Teal indicates available movement and red indicates enemy targets. Use **WASD** or right drag to pan, wheel to zoom, **Q/E** to rotate and **F** to focus. End Turn hands control to Rus. Session checkpoints last until Studio Play stops.

The art uses Steppe Green, Wood Brown, Bronze Gold, Snow White and Deep Steel Blue as its base. CP1 and CP2 maps use native geometry. CP3 uses imported Blender art. Smaller viewports can crowd labels. The [known issues](Roblox/PROCESS.md#known-issues), [playtest sheet](Roblox/checkpoint3/PLAYTEST.md) and [review forms](Roblox/HUMAN_EVIDENCE_FORMS.md) record the scope of the available evidence.

## Team Arsenal

| Student | Documented subsystem assignments |
| --- | --- |
| Aziret | Campaign controller and turn loop |
| Ayaz | Economy and HUD |
| Iskender | Combat and enemy AI |
| Alen | Map, camera and visuals |

[Checkpoint guide cross-check](Roblox/CHECKPOINT_REVIEW.md) · [Open, controls and tests](Roblox/README.md) · [Architecture decisions](DECISION_LOG.md) · [Team contribution evidence](Roblox/checkpoint1/TEAM_CONTRIBUTIONS_CHECKPOINT_1.md) · [Defense guide](Roblox/checkpoint1/CHECKPOINT_1_TEAM_DEFENSE_GUIDE.md).

## Repository map

- `Roblox/checkpoint1/src` — CP1 authored province campaign.
- `Roblox/src` — CP2 and Frontier Skirmish implementation. `Roblox/tests` contains the shared rules suites.
- `Roblox/checkpoint3/src` — Horde 2.0 Alpha production source. Its parent folder contains the test driver, art pipeline, credits and evidence.
- `legacy/godot-reference` and `legacy/python-prototype` — earlier code, isolated from the Roblox builds. Their test totals are historical.

See the [process document](Roblox/PROCESS.md) for the architecture, owners, known issues and CP2 hand-in.

See the [final release record](Roblox/CHECKPOINT4_RELEASE.md), [QA evidence](Roblox/checkpoint3/ALPHA_QA.md) and [defense guide](Roblox/CHECKPOINT4_DEFENSE.md).
