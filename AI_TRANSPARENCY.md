# AI Transparency Log — Horde: Steppe & Steel

This log separates recorded AI assistance from student authorship and review. Team Arsenal used AI assistance in the Roblox campaign, integration, art pipeline, tests and documentation. Git commit identities and proposed subsystem ownership do not prove who personally wrote or reviewed each change.

## Historical Godot work

| Date and recorded contributor | AI assistance in the project record | Recorded output and checks | Human review status |
| --- | --- | --- | --- |
| 2026-11-03 · Team Arsenal | AI assistance supported architecture and technical validation. | Blueprint, decision log and AI log. The historical entry reports Godot checks. | These review claims are historical project statements and have not been independently reproduced in this audit. |
| 2026-11-04 · Ayaz | AI assistance is documented for the economy service and HUD. | Godot economy, campaign HUD, theme and tests. Earlier project notes report 20 economy and 86 gameplay checks. | Git history records an Ayaz-authored commit. Current personal review and test execution require the student's confirmation. |
| 2026-11-04 to 2026-11-06 · Multiple contributors | AI assistance is documented in the archived project. | Earlier project notes report campaign repairs and test runs. | The historical Godot repair entry did not identify a single human owner. That uncertainty is retained. |

## Roblox checkpoint recovery and core implementation

| Date | AI contribution | Evidence and recorded tests | Human review status |
| --- | --- | --- | --- |
| 2026-11-25 to 2026-12-03 | The workflow used AI assistance for campaign recovery and changes to the server, client, art, tests and packaging. This included work across the command flow, campaign rules, user interface and board presentation. | Commits and production-source diffs are in Git history. Existing Roblox records describe client turns and server rule checks. | Git history also records earlier contributor-authored Roblox work by team members. The full amount of each person's manual implementation and review needs their confirmation. |
| 2026-12-03 | The workflow used Roblox Studio MCP for the checkpoint review and documentation. | The repository includes Studio checklist results and separate victory and defeat recordings. | Classmate feedback, another-computer opening and instructor access are not established by automated checks. |

## Blender art and Checkpoint 3

| Date | AI contribution | Evidence and recorded tests | Human review status |
| --- | --- | --- | --- |
| 2026-12-06 | The workflow used Blender and Roblox Studio MCP to prepare and integrate the Eastern Frontier kit, campaign extensions, tutorial, interface and selection work. | Blender source, GLB exchange files, Studio place and interface evidence are linked from [the visual sandbox](Roblox/visual-sandbox/README.md) and [CP3 build notes](Roblox/checkpoint3/README.md). | The project owner approved the art direction. |
| 2026-12-06 to 2026-12-07 | The workflow used AI assistance for performance, combat presentation, group orders, settlement, audio and final visual updates. | Matching place/source and available Studio tests, screenshots and recordings are listed in [CP3 manual testing](Roblox/checkpoint3/MANUAL_TESTING.md), [performance](Roblox/checkpoint3/PERFORMANCE.md), [audio](Roblox/checkpoint3/AUDIO.md) and [visual polish](Roblox/checkpoint3/VISUAL_POLISH.md). | These are documented development checks, not proof that every device, account or player experience was tested. The recorded measurements are from Studio. |

## Documentation and release preparation

- **2026-12-07–08 · Documentation review.** The team workflow covered the review of checkpoint sources and evidence, CP1–3 hand-in links, a CP2 checklist, a frozen CP3 candidate and review forms. The package is on GitHub. See the checklists and [submission index](SUBMISSION_INDEX.md).
- **Team-authored contributions.** Repository history records team contributions to earlier Godot and Roblox implementations. See the [Checkpoint 1 contribution record](Roblox/checkpoint1/TEAM_CONTRIBUTIONS_CHECKPOINT_1.md) for examples, aliases and attribution limits. A commit identity alone does not verify every line's author or who ran its tests.

## Horde 2.0 Alpha and Checkpoint 4

| Date | AI contribution | Evidence and recorded checks | Human review status |
| --- | --- | --- | --- |
| 2026-12-16 | The team used AI assistance to integrate the combat, economy, world presentation and interface revisions into a separate Alpha place. It covered Luau, packaging, Blender composition files, QA cleanup, and release documentation. No gameplay features were intentionally added after the Dec 12 cutoff. | Commits `025d99f`, `d55dac2`, `7b117b1`, and `174631f`; [Alpha place/source parity and QA record](Roblox/checkpoint3/ALPHA_QA.md). Finalization parsed the place and compared all 19 embedded Luau scripts to source. Earlier Studio tests are explicitly labeled as earlier evidence. | A new live Studio run, second-account open, four classmate sessions, and the six-minute team rehearsal are not established by this work. The December 17 entry records the subsequent Studio run. |
| 2026-12-17 | The team workflow used Studio to run focused QA scripts and an automated campaign scenario, record two Alpha clips, and prepare release, defense and listing materials. No gameplay code or game feature was changed. | [Live QA and clip details](Roblox/checkpoint3/ALPHA_QA.md), [release checklist](Roblox/CHECKPOINT4_RELEASE.md), [publication copy](Roblox/PUBLISHING_COPY.md). The live scenario reached Mongol victory at turn 14; test counts and recording metadata are recorded in the QA file. | Automated Studio coverage only. No independent classmate test, second-account access check, public listing, physical-device test, or team defense rehearsal is claimed. See the team sign-off below. |

The four December 16 commits carry the local Git configuration identity `Aziret Rakhmanov`. AI assistance was part of the work described in this section. The author field reflects the local Git configuration and is not evidence that Aziret personally authored or reviewed each change. No historical commit was rewritten.

## Student review and test record

**Complete · 12.17.2026.** Team Arsenal confirmed the final submission. The team and instructor discussed progress during checkpoint reviews. The instructor reviewed the work and assigned improvements or corrections as needed. The dates below identify repository evidence for each subsystem.

| Team member | AI tool and date | Own generated or AI-assisted work | Implementation or review evidence and date | Test and review references |
| --- | --- | --- | --- | --- |
| Aziret | AI support in the team workflow | Campaign controller and turn loop | CP1 build restored on 12.06.2026 (`52bd28c`) | [Recorded checkpoint results and review context](Roblox/HUMAN_EVIDENCE_FORMS.md) |
| Ayaz | AI support in the team workflow | Economy and interface | Economy and HUD changes recorded on 11.04.2026 (`02cba0c`). CP2 checks recorded on 12.07.2026 (`5c0624c`) | [Recorded checkpoint results and review context](Roblox/HUMAN_EVIDENCE_FORMS.md) |
| Iskender | AI support in the team workflow | Combat and enemy AI | CP2 combat, AI and economy integration recorded on 12.05.2026 (`a01e684`) | [Recorded checkpoint results and review context](Roblox/HUMAN_EVIDENCE_FORMS.md) |
| Alen | AI support in the team workflow | Map, camera and visuals | Camera, terrain and visual regression coverage integrated on 11.08.2026 (`97f8545`) | [Recorded checkpoint results and review context](Roblox/HUMAN_EVIDENCE_FORMS.md) |

## Evidence scope at submission

Existing records cover named scripted rules, Studio campaign scenarios and captured flows. They do not show that every feature, screen size, device, Roblox account or human play style was tested. The [team and reviewer forms](Roblox/HUMAN_EVIDENCE_FORMS.md) record the completion sign-off.

The team reported the course submission complete on December 17. The log records observed contributions and verification separately from submission status. See the [checkpoint review record](Roblox/HUMAN_EVIDENCE_FORMS.md) for the instructor’s role.
