# Horde asset credits and permissions

The Alpha reuses the imported Team Arsenal mesh IDs and geometry. The updated dioramas were composed from that kit in Blender. The Alpha omits the rejected music and wind references and uses a bundled Roblox effect for the bow cue. Historical audio attribution remains below. Recheck hosted mesh and audio availability from the intended publishing account.

| Asset or set | Source and attribution | Verified use and open items |
| --- | --- | --- |
| Eastern Frontier terrain, units and settlements | Team Arsenal project kit generated with Codex assistance. [Blender project and GLB](../visual-sandbox/README.md). | Import and rendering were observed on the development account. Confirm team redistribution terms and imported mesh access on the reviewer's account. |
| Campaign extension models | Codex-assisted Team Arsenal kit. [Blender source](CampaignExtensions.blend) and [exchange GLB](CampaignExtensions.glb). | Source geometry is included. Individual sign-off and cross-account Roblox access are pending. |
| Native board art and legacy showcase | Roblox primitives and project models. [CP1 asset inventory](../checkpoint1/docs/Checkpoint1-Assets.md). | Native playable equivalents were tested. Some archived opaque assets have unconfirmed provenance and redistribution terms. |
| Mongolian Throat Singing 1, `1845938388` | Courtesy of APM Music via Roblox. [Creator Store listing](https://create.roblox.com/store/asset/1845938388/Mongolian-Throat-Singing-1). | Roblox documents in-experience use and conditions for synchronized gameplay footage. Raw audio is referenced by ID. [Roblox music terms](https://en.help.roblox.com/hc/en-us/articles/360000927163-Using-Licensed-Music-on-Roblox), [video conditions](https://en.help.roblox.com/hc/en-us/articles/360038525351-Using-Licensed-Music-in-Videos). |
| Wind, `2306939610` and Swoosh, `134012322` | Creator Store listings credited to mpflask and Poseidas in the [audio inventory](AUDIO.md). | Referenced by ID. Confirm access from the review account. Separate redistribution rights remain unconfirmed. [Roblox audio asset documentation](https://create.roblox.com/docs/audio/assets). |
| Sword impact, `12222216` | Audio attributed in the project to the [Roblox Sword model](https://create.roblox.com/store/asset/47433/Sword). | Verify exact asset provenance and review-account access. Separate redistribution rights remain unconfirmed. |
| UI, movement and construction cues | Roblox client-bundled audio, listed in the [audio inventory](AUDIO.md). | Runtime client references. No raw clips are packaged. |
| Visual reference games | The Battle of Polytopia and Bad North informed readability and miniature composition. | Project-created geometry and colors are used in the campaign. |

Track confirmations through the [human evidence forms](../HUMAN_EVIDENCE_FORMS.md#swap-review).

## Blender art notes

- **Eastern Frontier V2 library.** Original Team Arsenal project art generated with Codex assistance. The kit supplies terrain, foliage, river details, crossings, yurts, timber halls, palisades, agriculture, and the approved Mongol horse archer, spear guard, and Rus retainer. [Blender source and import workflow](../visual-sandbox/README.md)
- **Campaign extensions.** Codex generated light and heavy cavalry, Mongol infantry, a Rus spear guard, and the Byzantine, Seljuk, and Khwarazm regional buildings in Blender. Cumans use the pastoral hamlet art profile. The four expansion factions share some unit meshes and use different rosters and faction colors. [Blender generator](export_extensions.py)
- **Visual references.** The Battle of Polytopia informed readability and Bad North informed miniature composition. The mesh geometry and colors were made for this project.
- **Engine.** Roblox Studio and Luau. The place uses imported MeshPart references. The two GLBs are the source exchange files if a different creator needs to import the meshes.
