# Horde: Steppe & Steel

Team Arsenal's turn-based strategy game runs in **Roblox Studio**. The archived Godot rules and retired Python prototype provide historical context.

## Play

Download the repository from **Code → Download ZIP**, extract it, and open one of these files using **File → Open from File** in Roblox Studio. Press **Play → New Campaign → Start Campaign**. The standalone places include the scripts and art needed to play.

| Build | What to play |
| --- | --- |
| [Checkpoint 1](Roblox/Checkpoint1.rbxl) | Mongols versus Rus on the original 12-province road map. Start here for the short turn-loop demo. |
| [Checkpoint 2](Roblox/Checkpoint2.rbxl) | Mongols versus Rus on the 12×12 strategy board, with retreat, recruitment, construction and a stronger AI. |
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
