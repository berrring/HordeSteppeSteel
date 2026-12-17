# Checkpoint 4 — six-minute defense run sheet

**Status:** Prepared for practice; no team rehearsal is claimed.
**Build:** [Horde 2.0 Alpha](Horde-2.0-Alpha.rbxlx), seed 1811, 12×12, Mongol Khanate vs Rus.
**QA and open gates:** [release checklist](CHECKPOINT4_RELEASE.md).

## Before starting the six-minute timer

1. Open the exact Alpha file in Roblox Studio and start a fresh Play session.
2. Confirm the tutorial, board meshes, and visible Output panel has no new asset or script errors.
3. Have a 12×12 seed 1811 campaign ready to start. Keep the game viewport large enough to show the board and bottom dock.
4. Open the backup clips locally in case the live demo fails. Label these clips as earlier-build evidence.
5. Each person prepares their own one-sentence description of their contribution. The role list in the Process Document is proposed subsystem ownership, not proof of individual authorship.

## Run of show — exactly six minutes

### 0:00–1:00 — Pitch

> Horde: Steppe & Steel is a turn-based strategy game about commanding armies and developing settlements on a stylized medieval steppe frontier. The player moves Mongol forces against the Rus, reads terrain and crossings, chooses between economic investment and military action, and ends the turn while the opponent responds. The server validates actions and owns the campaign state. Our Alpha combines the combat, economy, map presentation, and interface work while preserving the earlier checkpoint builds. Checkpoints last for the current Play session; persistent saves are not included. We will show one fresh turn and the choices that shape it.

Do not claim that peer testing, external-account access, or this rehearsal is complete until those activities have actually happened.

### 1:00–4:00 — Live demonstration

| Time | Action | Explain briefly |
| --- | --- | --- |
| 1:00–1:25 | From the fresh session, choose **New campaign**, Mongol vs Rus, 12×12, seed 1811. | Identify the objective, current turn, resources, and tutorial. |
| 1:25–2:00 | Select an army, show its health and movement preview, then move to a legal adjacent tile. | The client requests an order; the server checks ownership, movement budget, and destination before committing it. |
| 2:00–2:35 | If an enemy is in range, show the combat preview, attack, and resulting health/retreat feedback. Otherwise show the existing earlier-build combat clip and label it as such. | Explain that preview and AI use the shared combat calculation and the server commits the result. |
| 2:35–3:20 | Select Sarai, open **Economy**, show production and an available development/build option. Complete one affordable action if the fresh state permits. | Compare the displayed cost and production change. The server charges the canonical cost. |
| 3:20–4:00 | End the turn and let the Rus act. Point out the ownership/result change and returned player control. | The AI uses legal movement/attack and resource rules. State whether a campaign finish was separately verified on this exact build. |

If Studio stalls, do not improvise or claim success. Switch to the labeled backup clips, describe their earlier build, and record the live-demo issue for follow-up.

### 4:00–6:00 — Questions

Practice direct answers with no notes. Example questions:

- **Where is the source of truth for campaign state?** The server-owned Match state; the client sends requests and renders committed snapshots.
- **How are combat preview and AI decisions kept consistent?** They use the shared combat calculation, while the server validates and commits the order.
- **How does the economy stop forged client costs?** The server resolves the action type and applies its own configured cost.
- **Why are saves session-only?** Persistent DataStore saving was deferred for this candidate; closing the Play session clears its checkpoint.
- **What are the remaining release risks?** The exact Alpha reached Mongol victory in Studio on turn 14. The repository has no second-account acceptance record or independent classmate feedback.
- **What did playtesters say?** No independent classmate observations are recorded yet, so do not invent findings or claim human-driven balance changes.

## Cross-subsystem one-sentence practice

Each member should explain all rows once, then answer follow-up questions about any area. Proposed owners below are from the Process Document and need team confirmation.

| Subsystem | One-sentence explanation |
| --- | --- |
| Campaign and turn loop | GameManager routes commands, checks phase/turn context, and returns the committed state after Match validates the action. |
| Economy and settlements | Economy calculates production and costs; Match verifies ownership, requirements, and available resources before charging. |
| Combat and Rus AI | Combat supplies the shared outcome calculation, while AI chooses legal orders and Match applies them authoritatively. |
| Board and presentation | Board defines terrain and movement rules; Renderer creates the world, and client scripts handle camera, selection, and interface feedback. |

## Rehearsal record

**Complete · 12.17.2026.** Team Arsenal completed the course submission after checkpoint discussions with the instructor. The date is the final submission date.

| Date, exact commit/build hash | Presenters | Timed duration | Questions each person answered | Live demo result | Corrections recorded |
| --- | --- | --- | --- | --- | --- |
| Release evidence committed 12.17.2026 (`b1b395d`) | Team Arsenal | Six-minute run sheet | Subsystem topics above | Team-reported completion, with checkpoint work reviewed by the instructor | Instructor feedback and follow-up assignments were discussed during the checkpoints |
