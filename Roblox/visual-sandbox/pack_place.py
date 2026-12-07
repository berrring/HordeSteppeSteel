"""Embed Blender's mesh payload in a separate local Roblox XML place."""
from pathlib import Path
from xml.sax.saxutils import escape
import json
import math

root = Path(__file__).resolve().parent
source = escape((root / "Sandbox.client.luau").read_text(encoding="utf-8"))
source_catalog = json.loads((root / "mesh_catalog.json").read_text(encoding="utf-8"))
terrain = {"Meadow", "Steppe", "Forest ground", "Hill ground", "Snow ground", "River", "River glints"}
batches = {name: {"vertices": [], "faces": []} for name in (
    "Hex board", "Western settlements and armies", "Eastern settlements and armies", "Trees and ridges",
)}
for name, x, y, z, yaw, scale in source_catalog["placements"]:
    if name in terrain:
        batch = batches["Hex board"]
    elif name.startswith("Forest grove") or name in {"Weathered hills", "Snow ridge"}:
        batch = batches["Trees and ridges"]
    else:
        batch = batches["Western settlements and armies" if x < 0 else "Eastern settlements and armies"]
    asset = source_catalog["assets"][name]
    offset = len(batch["vertices"])
    cos, sin = math.cos(yaw), math.sin(yaw)
    for a, b, c in asset["vertices"]:
        batch["vertices"].append([round(x+scale*(a*cos+c*sin),4),round(z+scale*b,4),
                                  round(-y+scale*(-a*sin+c*cos),4)])
    batch["faces"].extend([a+offset,b+offset,c+offset,key] for a,b,c,key in asset["faces"])
payload = json.dumps({"palette":source_catalog["palette"],"assets":batches,
                      "instances":len(source_catalog["placements"])},separators=(",",":"))
catalog = escape("return [==[" + payload + "]==]")
place = f'''<roblox version="4">
<External>null</External><External>nil</External>
<Item class="Workspace" referent="world"><Properties><string name="Name">Workspace</string></Properties></Item>
<Item class="Players" referent="players"><Properties>
<string name="Name">Players</string><bool name="CharacterAutoLoads">false</bool>
</Properties></Item>
<Item class="Lighting" referent="light"><Properties>
<string name="Name">Lighting</string><token name="Technology">4</token>
</Properties></Item>
<Item class="StarterPlayer" referent="starter"><Properties><string name="Name">StarterPlayer</string></Properties>
 <Item class="StarterPlayerScripts" referent="scripts"><Properties><string name="Name">StarterPlayerScripts</string></Properties>
  <Item class="LocalScript" referent="sandbox"><Properties>
  <string name="Name">Sandbox</string><ProtectedString name="Source">{source}</ProtectedString>
  </Properties>
   <Item class="ModuleScript" referent="catalog"><Properties>
   <string name="Name">MeshCatalog</string><ProtectedString name="Source">{catalog}</ProtectedString>
   </Properties></Item>
  </Item>
 </Item>
</Item>
</roblox>
'''
(root / "HordeVisualSandbox.rbxlx").write_text(place,encoding="utf-8")
