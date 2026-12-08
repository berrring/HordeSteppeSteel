# Checkpoint 3 visual polish

Sarai's round council dais and Novgorod's rectangular stone plinth distinguish the two capitals. Their landmarks sit higher than ordinary settlements. Farms, timber yards, forts, and garrisons keep separate positions on each tile.

Horse archers have a taller profile, light cavalry keeps a narrow seat and long profile, heavy cavalry has a broader silhouette, and spearmen stand taller than shield infantry. Model and portrait dimensions use the same settings. The board uses a thin gold outline around the selected army, quieter territory edges, cooler river water, warmer afternoon light, and larger groves. Nearby grass and reeds still use the shared pool and camera culling.

The title has a slow camera sweep across a miniature frontier. The victory and defeat scenes use their own camera compositions and lighting above the existing campaign summary and actions. These scenes are destroyed when the player leaves the screen.

## Blender handoff

From this folder, run `blender --background --factory-startup --python-exit-code 1 --python compose_visuals.py`. The script imports the existing Eastern Frontier GLB, stages three compositions, and writes `FeatureScenes.luau` in Roblox coordinates. The place packer embeds this layout and reuses the kit's existing mesh IDs. It does not require new Roblox uploads.

## Studio screenshots

| Screen | Before | After |
| --- | --- | --- |
| Main menu | [Before](evidence/visual/before-menu.jpg) | [After](evidence/visual/after-menu.jpg) |
| Campaign opening | [Before](evidence/visual/before-campaign.jpg) | [After](evidence/visual/after-campaign.jpg) |
| Sarai close-up | [Before](evidence/visual/before-settlement.jpg) | [After](evidence/visual/after-settlement.jpg) |
| Sarkel combat approach | [Before](evidence/visual/before-combat.jpg) | [After](evidence/visual/after-combat.jpg) |
| Victory | [Before](evidence/visual/before-victory.jpg) | [After](evidence/visual/after-victory.jpg) |
| Defeat | [Before](evidence/visual/before-defeat.jpg) | [After](evidence/visual/after-defeat.jpg) |

The board comparisons use 12×12 seed 1811. The Sarai and Sarkel pairs use identical temporary Studio camera poses. The baseline title and board captures use a wider Studio viewport because the original place was captured through the visible desktop window. The baseline result dialogs use the same pre-polish presentation from the city review build.

## Regression results

All 36 rules checks and the group movement smoke check passed. The reference scenarios still reach victory on turn 11 and passive defeat on turn 5. A separate live replay from the Sarkel approach won on turn 17 on both builds with 65 moves and 33 attacks. Both result screens displayed and the final client console reported no errors. The title camera moved during Play and the existing music continued on the title screen.

The final place still uses 35 unique imported mesh IDs. The board retains its detail culling and uses one temporary outline for the selected army. The final five-second desktop Studio opening sample was 17.1 FPS in the 502×521 viewport. The available baseline sample ran in a different viewport or rendering state, so it cannot establish a frame-rate delta. Standalone and mobile performance were outside this pass.
