"""Build the isolated campaign from a Studio-saved GLB import donor."""
from pathlib import Path
import argparse
import copy
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parent
parser = argparse.ArgumentParser()
parser.add_argument("donor", type=Path)
parser.add_argument("--output", type=Path, default=ROOT.parent / "Horde-2.0-Alpha.rbxlx")
args = parser.parse_args()
tree = ET.parse(args.donor)
root = tree.getroot()

ASSETS = {
    "Meadow":"Scenery_Meadow_01", "Steppe":"Scenery_Steppe_01",
    "ForestGround":"Scenery_Forest_ground_01", "HillGround":"Scenery_Hill_ground_01",
    "SnowGround":"Scenery_Snow_ground_01", "River":"Scenery_River_01",
    "Grove1":"Scenery_Forest_grove_1_01", "Grove2":"Scenery_Forest_grove_2_01",
    "Grove3":"Scenery_Forest_grove_3_01", "Ridge":"Scenery_Snow_ridge_01",
    "Hills":"Scenery_Weathered_hills_01", "Glints":"Scenery_River_glints_01",
    "Grass":"Scenery_Steppe_tuft_2_01", "Reeds":"Scenery_Riverbank_reeds_01",
    "Path":"Scenery_Village_footpath_01", "Supplies":"Scenery_Village_supply_yard_01",
    "Sarai":"Building_Sarai_council_ger_01", "Ger":"Building_Felt_yurt_02",
    "RusHall":"Building_Rus_timber_settlement_01", "Hamlet":"Building_Pastoral_hamlet_01",
    "Palisade":"Building_Palisade_fortress_01", "Farm":"Building_Millet_farm_01",
    "Lumber":"Building_Timber_camp_01", "Bridge":"Building_Timber_crossing_01",
    "Ford":"Building_Stone_ford_01", "HorseArcher":"Unit_Mongol_horse_archer_01",
    "SpearGuard":"Unit_Mongol_spear_guard_01", "RusRetainer":"Unit_Rus_shield_retainer_01",
    "LightCavalry":"CP3_Light_Cavalry", "HeavyCavalry":"CP3_Heavy_Cavalry",
    "Infantry":"CP3_Mongol_Infantry", "RusSpear":"CP3_Rus_Spear_Guard",
    "ByzantineKeep":"CP3_Byzantine_Keep", "SeljukCourt":"CP3_Seljuk_Caravanserai",
    "KhwarazmCitadel":"CP3_Khwarazm_Citadel",
}


def item_name(item):
    return item.findtext("Properties/string[@name='Name']", "")


def item(parent, cls, name):
    child = ET.SubElement(parent, "Item", {"class": cls, "referent": "CP3_" + name})
    props = ET.SubElement(child,"Properties")
    ET.SubElement(props,"string",{"name":"Name"}).text=name
    return child


models = {item_name(model):model for model in root.findall(".//Item[@class='Model']")}
storage = root.find("Item[@class='ServerStorage']")
if storage is None:
    storage = item(root,"ServerStorage","ServerStorage")
kit = item(storage,"Folder","FrontierMeshes")
replicated = root.find("Item[@class='ReplicatedStorage']")
if replicated is None:
    replicated = item(root,"ReplicatedStorage","ReplicatedStorage")
details = item(replicated,"Folder","FrontierDetails")
portraits = item(replicated,"Folder","FrontierPortraits")
stage = item(replicated,"Folder","FrontierStage")
local_details = {"Grass","Glints","Reeds"}
stage_assets = {"Meadow","Steppe","HillGround","River","Grove1","Grove2","Hills","Bridge","Glints"}
portrait_assets = {
    "Sarai", "Ger", "RusHall", "Hamlet", "Palisade", "Farm", "Lumber", "Supplies",
    "HorseArcher", "LightCavalry", "HeavyCavalry", "SpearGuard", "Infantry",
    "RusRetainer", "RusSpear", "ByzantineKeep", "SeljukCourt", "KhwarazmCitadel",
}
for name, key in ASSETS.items():
    source = models[key].find(".//Item[@class='MeshPart']")
    assert source is not None and source.findtext("Properties/Content[@name='MeshContent']/uri"), key
    part = copy.deepcopy(source)
    part.set("referent","CP3_Mesh_"+name)
    props = part.find("Properties")
    props.find("string[@name='Name']").text = name
    fidelity = props.find("token[@name='RenderFidelity']")
    if fidelity is not None:
        fidelity.text = "0"
    for ref in props.findall("Ref"):
        ref.text = "null"
    for frame_name in ("CFrame","PivotOffset"):
        frame = props.find(f"CoordinateFrame[@name='{frame_name}']")
        if frame is not None:
            for value in frame:
                value.text = "1" if value.tag in {"R00","R11","R22"} else "0"
    (details if name in local_details else kit).append(part)
    if name in portrait_assets or name in stage_assets:
        thumbnail = copy.deepcopy(part)
        for index, clone in enumerate(thumbnail.iter("Item")):
            clone.set("referent", f"CP3_Portrait_{name}_{index}")
            properties = clone.find("Properties")
            for identity in properties.findall("UniqueId"):
                properties.remove(identity)
        (portraits if name in portrait_assets else stage).append(thumbnail)

lighting = root.find("Item[@class='Lighting']/Properties")
for name, value in {"Brightness":"2.13", "ExposureCompensation":"0.18",
                    "ShadowSoftness":"0.88", "TimeOfDay":"16:02:00"}.items():
    next(prop for prop in lighting if prop.get("name")==name).text=value
for name, rgb in {"Ambient":(.66,.64,.60), "OutdoorAmbient":(.73,.70,.65),
                  "ColorShift_Top":(.17,.11,.055)}.items():
    color = lighting.find(f"Color3[@name='{name}']")
    for component,value in zip(color,rgb):
        component.text=str(value)

workspace = root.find("Item[@class='Workspace']")
for node in workspace.findall("Item[@class='Model']"):
    if item_name(node) in {"Eastern Frontier","Scene"}:
        workspace.remove(node)

services = {"ReplicatedStorage":"Folder","ServerScriptService":"Folder","StarterPlayer":"Folder"}
for service_name in services:
    service = root.find(f"Item[@class='{service_name}']")
    if service is None:
        service = item(root,service_name,service_name)
    if service_name=="StarterPlayer":
        old = service.find("Item[@class='StarterPlayerScripts']")
        if old is not None:
            service.remove(old)
    folder = ROOT/"src"/service_name
    nodes = {folder:service}
    for path in sorted(folder.rglob("*.luau")):
        parts = path.parent.relative_to(folder).parts
        for depth, relative in enumerate(parts,1):
            parent_path = folder.joinpath(*parts[:depth])
            if parent_path not in nodes:
                cls = "StarterPlayerScripts" if relative=="StarterPlayerScripts" else "Folder"
                nodes[parent_path] = item(nodes[parent_path.parent],cls,relative)
        segments = path.name.split(".")
        cls = "LocalScript" if "client" in segments else "Script" if "server" in segments else "ModuleScript"
        script = item(nodes[path.parent],cls,segments[0])
        ET.SubElement(script.find("Properties"),"ProtectedString",{"name":"Source"}).text=path.read_text(encoding="utf-8")
shared = root.find(".//Item[@referent='CP3_HordeShared']")
remotes = item(shared,"Folder","Remotes")
item(remotes,"RemoteFunction","Command")
item(remotes,"RemoteEvent","CombatCue")
tree.write(args.output,encoding="utf-8",xml_declaration=True)
print(f"{args.output.name}: {len(ASSETS)} Studio-imported mesh templates")
