# Horde: Steppe & Steel

Team Arsenal's turn-based strategy game runs in **Roblox Studio**. The archived Godot rules and retired Python prototype provide historical context.

## Play

**Engine:** Roblox Studio with Luau. The December 3 local Studio run used version 0.749.0.7491426. Install Studio and sign in before starting the five-minute quick start below.

Download the repository from **Code → Download ZIP**, extract it, and open one of these files using **File → Open from File** in Roblox Studio. Press **Play → New Campaign → Start Campaign**. The standalone places include the scripts and art needed to play.

| Build | What to play |
| --- | --- |
| [Checkpoint 1](Roblox/Checkpoint1.rbxl) | Mongols versus Rus on the original 12-province road map. Start here for the short turn-loop demo. |
| [Checkpoint 2](Roblox/Checkpoint2.rbxl) | Mongols versus Rus on the 12×12 strategy board, with retreat, recruitment, construction and a stronger AI. |
| [Checkpoint 3](Roblox/Checkpoint3.rbxlx) | Mongols versus Rus with imported Eastern Frontier art, a bottom command bar, and responsive campaign setup. [Playtest build notes](Roblox/checkpoint3/README.md). |
| [Frontier Skirmish](Roblox/FrontierSkirmish.rbxl) | Choose Mongols, Cumans, Byzantines, Seljuks or Khwarazm against Rus. Optional prototype outside the graded checkpoint scope. |

Select an army or settlement. Teal indicates available movement and red indicates enemy targets. Use **WASD** or right drag to pan, wheel to zoom, **Q/E** to rotate and **F** to focus. End Turn hands control to Rus. Session checkpoints last until Studio Play stops.

The art uses Steppe Green, Wood Brown, Bronze Gold, Snow White and Deep Steel Blue as its base. Original showcase models and the mounted archer reference are preserved. Portable native geometry replaces opaque archived mesh geometry on the active maps. Smaller viewports can hide crowded labels until the camera is moved. Physical-device, peer and balance testing remain open.

## Team Arsenal

| Student | Blueprint ownership, pending team confirmation |
| --- | --- |
| Aziret | Campaign controller and turn loop |
| Ayaz | Economy and HUD |
| Iskender | Combat and enemy AI |
| Alen | Map, camera and visuals |

[Checkpoint guide cross-check](Roblox/CHECKPOINT_REVIEW.md) · [Open, controls and tests](Roblox/README.md) · [Architecture decisions](DECISION_LOG.md) · [Team contribution evidence](Roblox/checkpoint1/TEAM_CONTRIBUTIONS_CHECKPOINT_1.md) · [Defense guide](Roblox/checkpoint1/CHECKPOINT_1_TEAM_DEFENSE_GUIDE.md).

## Repository map

- `Roblox/src` — shared rules, authoritative server and client UI/camera.
- `Roblox/tests` — Luau campaign and rules checks.
- `Roblox/checkpoint1` — CP1 source, evidence and defense notes.
- `legacy` — Godot reference. The standalone Roblox places are the current entry points.

See the [process document](Roblox/PROCESS.md) for the architecture, owners, known issues and CP2 hand-in.

[Checkpoint 2 hand-in package](Roblox/CP2_HAND_IN.md).
