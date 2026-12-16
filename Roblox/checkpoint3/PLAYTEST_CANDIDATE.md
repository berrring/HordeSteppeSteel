# CP3-RC1 playtest candidate

| Field | Value |
| --- | --- |
| Candidate | CP3-RC1, frozen December 7, 2026 |
| File | [Roblox/Checkpoint3.rbxlx](../Checkpoint3.rbxlx) |
| SHA-256 | `6dd0d609b89e1a8a8f3043ab2c153a39804507f88051d2f695dd34242c973fc1` |
| Size | 974,992 bytes |
| Candidate build and source commit | `a9d3250` on local branch `checkpoint-compliance` |
| Matching production source | [checkpoint3/src](src), 19 embedded Luau scripts verified |
| Common playtest setup | New campaign · Mongol Khanate vs Rus · 12×12 · seed `1811` · Normal animation speed |
| Save scope | Checkpoints last for one Studio Play session. Persistent DataStore saves were cut from this checkpoint. |
| Evidence | [Studio manual results](MANUAL_TESTING.md), [visual](VISUAL_POLISH.md), [performance](PERFORMANCE.md), [audio](AUDIO.md) |
| Publication | CP3-RC1 remains the frozen Checkpoint 3 reference. GitHub `main` now contains the separate Horde 2.0 Alpha candidate at `174631f`. Cross-account access remains pending. |

Freeze applies to the place bytes and matching production source. Preserve the hash in each test record. If an asset-access repair or an evidence-based balance change updates the place, give the revision a new candidate ID and retain CP3-RC1 as the pre-change comparison.

Verify the file with `Get-FileHash Roblox/Checkpoint3.rbxlx -Algorithm SHA256` on Windows or `shasum -a 256 Roblox/Checkpoint3.rbxlx` on macOS, from the extracted repository root. Open it directly in Roblox Studio and press **Play**. Confirm the opening tutorial, board meshes and sound. Report an asset failure with the affected asset and Studio Output text, without sharing any Roblox credentials.

[Observer and playtest forms](PLAYTEST.md) · [External access form](../HUMAN_EVIDENCE_FORMS.md#external-download-open-and-instructor-access).
