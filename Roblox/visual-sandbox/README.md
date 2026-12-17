# The Eastern Frontier

Open `EasternFrontier.rbxlx` in Roblox Studio and press **Play**. Use **1 / 2 / 3** or the view buttons for the full frontier, Sarai, and the river crossing. Click an army or a building to inspect it. Army selection plays a short lift at its model pivot. The separate 25-tile sandbox is for art review.

## Asset pipeline

1. Open `HordeVisualSandbox.blend` in Blender 5.2.2 LTS to inspect the authored scene. The kit uses linked meshes, flat normals, and named solid-color materials. The script is the reproducible source for the library and layout.
2. Rebuild from this directory with `blender --background --factory-startup --python-exit-code 1 --python build_assets.py`. This writes the Blender source, the mesh-only `HordeVisualSandbox.glb`, and the legacy catalog intermediate. One Blender coordinate unit is one stud. The GLB uses one material primitive per named object, with the face palette baked into vertex colors.
3. In a separate Studio place, use the [Studio 3D Importer](https://create.roblox.com/docs/studio/importer). Use Studs, keep vertex colors and the separate scene nodes, enable **Add to Workspace**, **Insert Using Scene Position**, and **Anchored**, and leave **Merge Meshes** and **Upload to Roblox** off. Check the imported orientation. This run needed a 180° turn about the scene origin to match the intended camera composition.
4. Name the root `Eastern Frontier`. Organize its imported `Unit_*`, `Building_*`, and `Scenery_*` models into folders. Keep army and building MeshParts queryable and scenery nonqueryable. All are anchored with collisions and touch disabled. The supplied `StudioReview.client.luau` goes in `StarterPlayerScripts`. The saved place references imported Roblox MeshPart IDs. It was reopened with the original Studio account. Cross-account access remains unverified. The GLB is the handoff for reimporting under a different owner.

The previous `HordeVisualSandbox.rbxlx` is retained as a comparison build. Its legacy `pack_place.py` pipeline reconstructs meshes during Play. The revised place displays the imported MeshParts directly.

## MCP setup

The maintained community [MCP for Blender](https://github.com/ahujasid/mcp-for-blender) was installed at version 2.5.0 and configured as the `blender` stdio server through `uvx`. Open Blender with the addon enabled and its loopback server available, then start a new MCP client session to load the registered tool. This setup was checked by calling `get_scene_info` through the official MCP Python client against the running Blender addon. Roblox Studio MCP was used for Play mode, camera controls, and screen captures.

## Art and credits

- Team Arsenal project. This pass covered the procedural Blender models, palette, scene composition, Roblox handoff, camera UI and documentation. See the [AI use log](../../AI_TRANSPARENCY.md) for workflow details.
- Original meshes include a Mongol mounted archer and spear guard, Rus shield retainer, council ger, yurts, farm, timber camp, Rus timber settlement, palisade fortress, forest groves, snow ridges, hillocks, bridge and ford. The second pass expands pine groves, adds grasses and reeds, and adds village paths, supplies, fences, and satellite buildings. No downloaded meshes, textures, music, or game assets were used.
- The Battle of Polytopia and Bad North were references for readability and miniature composition. Blizzard-white ridges, aged felt, bronze accents, dark timber and river teal are interpreted in the project's own palette.
- The scene is a static client-side art review. Hardware performance beyond this desktop Studio session remains to be measured.

## Studio evidence

The revised place contains 108 imported mesh objects from 31 authored templates and 23,248 source triangles. Four armies and eleven buildings and crossings have separate model pivots. The sandbox demonstrates selection and a whole-model lift. The units do not have skeletal rigs.

In a separate normal Studio Play session without screen capture running, **B** sampled four seconds per view after a 1.5-second warm-up. At a 758×536 viewport, all three views averaged **17.1 FPS**. The 95th-percentile frame times were **59.7 ms**, **59.5 ms**, and **59.3 ms** for Frontier, Sarai, and River crossing. This is one desktop Studio result and does not meet a 30 FPS target. Standalone client and device testing remain open.

[Frontier overview](evidence/v2-01-frontier.jpg) · [Sarai](evidence/v2-02-sarai.jpg) · [River crossing](evidence/v2-03-crossing.jpg)
