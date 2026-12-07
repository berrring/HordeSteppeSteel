# Checkpoint 3 — The Eastern Frontier

Open [Checkpoint3.rbxlx](../Checkpoint3.rbxlx) in Roblox Studio, press **Play**, then choose **New campaign → Start campaign**. The primary game is the Mongol Khanate against the Rus. Start on 12×12. The setup also offers 14×14 and 16×16 boards with an optional numeric seed.

Select an army and click a teal tile to move. Red marks indicate attack range. The bottom command bar keeps **Next army**, **Select all**, **Focus**, and **End turn** in reach. Use the unit card's **Group +** button to add an army to the group. Orders apply to the active army.

Click a settlement to see its yield and defense, then open **Recruit** or **Build** to see its options. Scroll or swipe across the cards when needed. Construction shows the named slot and a gold marker on the map before you confirm. Cards explain availability and the top bar shows each resource balance and per-turn income. The field guide advances as you select an army, move, and end your first turn.

The pause menu saves and restores a checkpoint within the current Studio Play session. Closing Play clears it. Checkpoint 3 keeps session checkpoints and defers persistent saves.

## Build pipeline

- The server imports no new geometry at runtime. It clones a library of 35 Studio-imported MeshPart templates and applies the campaign layout. The 12×12 seed 1811 opening contains 259 active MeshParts sharing 26 mesh IDs.
- The menu and cards frame the same imported mesh IDs in lightweight ViewportFrames. The packer embeds portrait templates in ReplicatedStorage, and the client only creates portraits for the current screen or card shelf.
- The base GLB is [HordeVisualSandbox.glb](../visual-sandbox/HordeVisualSandbox.glb). Generate the additional meshes with `blender --background --factory-startup --python export_extensions.py` from this folder. Import the two GLBs into a Studio donor based on `EasternFrontier.rbxlx` following the [import guide](../visual-sandbox/README.md). Keep the imported scene models and their names. Save that donor locally as `.rbxlx`.
- Run `python pack_checkpoint3.py path/to/donor.rbxlx` from this folder. It embeds the imported MeshParts and the Luau under `src` into the Checkpoint 3 place. Keep the separate unit and building pivots so they can be selected or animated independently.
- Studio rendered the meshes with the account used to import them. Verify a clean download with the account that will present the game. Other accounts may need approved mesh access or to import the supplied GLBs under the intended owner.

## Checkpoint materials

[Four-classmate playtest sheet](PLAYTEST.md) · [Asset credits](ASSET_CREDITS.md) · [Manual verification and interface screenshots](MANUAL_TESTING.md) · [Performance measurements](PERFORMANCE.md)
