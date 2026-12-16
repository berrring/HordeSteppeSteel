# Checkpoint 4 — Release candidate and defense rehearsal

**Review date:** December 17, 2026
**Release build:** [Horde-2.0-Alpha.rbxlx](Horde-2.0-Alpha.rbxlx)
**SHA-256:** `EE35EC7CA2BBB00E4C045F81C00609367D2A7B2E1E47ED6EBD8F9C5132CB650B`
**GitHub:** [berrring/HordeSteppeSteel](https://github.com/berrring/HordeSteppeSteel)
**Alpha integration commit on main:** `174631f2c3d83a86eb5dd467a10ea42224804a84`
**Defense run sheet:** [six-minute rehearsal](CHECKPOINT4_DEFENSE.md)

Checkpoint 4 freezes gameplay scope after December 12. The Alpha integrates the four previously approved stages (Combat, Economy, World & Army Visuals, and UI & Gameplay Experience). The owner confirmed keeping that integration for Checkpoint 4. No additional gameplay features were added during this release-documentation pass. CP1, CP2 and CP3 academic places remain in the repository.

## Checklist

| Requirement | Status | Evidence or next action |
| --- | --- | --- |
| Publish one stable, identifiable build | **PARTIAL** | Alpha is on `main` at the commit above. Its place parses as XML and all 19 embedded Luau scripts match `Roblox/checkpoint3/src`. A clean Studio reopen is still required. |
| Fix the top issues from playtesting | **BLOCKED: human evidence missing** | [The classmate sheet](checkpoint3/PLAYTEST.md) has no completed sessions or observations. We cannot identify or claim to have fixed human-reported top issues without those observations. Run the sessions, rank findings, and fix only confirmed release-blocking issues. |
| Start and finish a Mongol campaign from a fresh session | **VERIFIED (Studio automated run)** | Opened this Alpha in Studio, started a fresh 12×12 Mongol vs Rus campaign (seed 1811), then used the project's legal command endpoint to complete the campaign. Mongol victory returned on turn 14 after 48 moves, 29 attacks, 12 recruits, and one construction. This was an automated in-Studio run, not a human playtest. Recording: [Alpha Mongol victory](checkpoint3/evidence/cp4/Alpha-Mongol-victory.mp4). |
| Open the build using another authorized account | **PENDING** | A separate authorized account is unavailable in this work session. Ask a teammate/reviewer to download the ZIP, open the exact Alpha place, and record mesh/audio warnings and the result. |
| Final README, Decision Log, and AI Log match project state | **PARTIAL** | Root README, [AI Transparency Log](../AI_TRANSPARENCY.md), [Decision Log](../DECISION_LOG.md), and [Submission Index](../SUBMISSION_INDEX.md) now identify Alpha and this Studio verification accurately, and disclose Codex's substantial implementation role. Each student must still complete their own AI-use and review entry; team roles/authorship must be confirmed by the team. |
| Six-minute defense is prepared | **PREPARED; rehearsal pending** | Use the timed [defense run sheet](CHECKPOINT4_DEFENSE.md). The team has not yet rehearsed or verified the assigned speaking roles. |
| Backup demo video | **COMPLETE for exact Alpha capture** | [Fresh Alpha opening](checkpoint3/evidence/cp4/Alpha-start-30s.mp4) and [automated Mongol victory](checkpoint3/evidence/cp4/Alpha-Mongol-victory.mp4) were captured in Studio at 944×672 H.264, with 0 capture drops and no capture warnings. The victory clip is 30.028 seconds and its live campaign ended at turn 14. The demo is automated, not a recording of a human defense rehearsal. |

## Roblox publishing copy

Paste-ready title, description, short social text and tags are in [PUBLISHING_COPY.md](PUBLISHING_COPY.md). The copy describes the current Alpha accurately and calls out session-only checkpoints and the absent background music. No public experience was published by this documentation task.

## Release evidence

- [Alpha QA report](checkpoint3/ALPHA_QA.md) distinguishes previous Studio test results from current packaging checks.
- [Performance measurements](checkpoint3/PERFORMANCE.md) include desktop Studio samples and their process/background limitations.
- [Visual comparisons](checkpoint3/VISUAL_POLISH.md), [manual testing](checkpoint3/MANUAL_TESTING.md), and the linked screenshots and recordings are historical CP3-stage evidence.
- [AI use log](../AI_TRANSPARENCY.md), [decision history](../DECISION_LOG.md), [asset permissions](checkpoint3/ASSET_CREDITS.md), and [submission index](../SUBMISSION_INDEX.md) are part of the hand-in.

## Final release gate

The project owner confirmed that the Alpha's Dec 16 commits package the four previously approved stages for Checkpoint 4. No further gameplay features are planned for this phase.

The exact Alpha was opened and played to a Mongol victory in Studio. Current-session focused checks also passed: 29 economy smoke checks, 19 client/server QA checks, 19 match smoke checks across 12×12, 14×14, and 16×16, plus group movement and active/passive campaign scenarios. Studio Output showed `[HORDE] Campaign server ready.` and no errors during the observed run. This does not replace human classmate sessions, a second-account check, a team defense rehearsal, or standalone-client performance testing.

The actual Roblox experience has not been published. Public listing setup, ownership settings, age/device configuration, and an external account access check remain owner/human release steps.
