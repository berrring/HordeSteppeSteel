"""Create the additional campaign miniatures as a mesh-only GLB."""
import math
import sys
from pathlib import Path
import bpy

ROOT = Path(__file__).resolve().parent
sys.path.insert(0,str(ROOT.parent / "visual-sandbox"))
import build_assets as art

bpy.ops.wm.read_factory_settings(use_empty=True)

art.horse()
art.foot(rider=True)
art.beam((.52,-.27,1.9),(.56,-2.02,2.32),.049,"ochre",5)
art.beam((.56,-2.02,2.32),(.57,-2.28,2.38),.09,"steel",4,tip=.012)
art.army("Light Cavalry","mongol")

art.horse()
art.foot(rider=True)
for side in (-1,1):
    for i in range(3):
        art.box((side*.34,.18+i*.21,1.28),(.34,.23,.13),"steel",side*.24)
    art.beam((side*.39,.02,1.11),(side*.41,.58,1.01),.16,"ink",5)
art.gem((-.53,-.29,2.11),(.30,.16,.41),"red",2)
art.beam((.54,-.30,1.93),(.67,-2.0,2.07),.054,"wood",6)
art.beam((.67,-2.0,2.07),(.7,-2.43,2.12),.095,"steel",4,tip=.008)
art.army("Heavy Cavalry","mongol")

art.foot()
art.beam((-.52,-.37,.86),(-.52,-.54,.86),.37,"ochre",9)
art.gem((-.52,-.59,.86),(.094,.061,.095),"gold",2)
art.beam((.51,-.33,.96),(.67,-.48,1.80),.09,"steel",4,tip=.01)
art.box((.53,-.38,1.05),(.30,.09,.075),"umber")
art.army("Mongol Infantry","mongol")

art.foot(rus=True)
art.beam((.50,-.35,.05),(.58,-.41,2.14),.052,"wood",5)
art.beam((.58,-.41,2.14),(.59,-.42,2.54),.104,"steel",4,tip=.008)
art.beam((-.49,-.36,.80),(-.49,-.54,.80),.38,"roof",9)
art.gem((-.49,-.57,.80),(.12,.08,.12),"steel")
art.army("Rus Spear Guard","rus")

art.PALETTE.update({"brick":"A67C59","limestone":"D9C6A3","glaze":"4A8A83","clay":"A96046"})
for name,tint,towers in [("Byzantine Keep","clay",2),("Seljuk Caravanserai","glaze",1),
                         ("Khwarazm Citadel","roof",2)]:
    art.box((0,0,.16),(3.42,2.75,.32),"shade")
    art.box((0,0,.87),(2.94,2.25,1.35),"limestone")
    art.box((0,-1.15,.65),(.63,.12,.78),"ink")
    art.rings(0,.05,[(1.11,1.45,"brick"),(1.18,1.64,tint),(.94,2.01,tint),(.38,2.28,"steel"),(.08,2.36,"gold")],10)
    for side in [1,-1][:towers]:
        x=side*1.23
        art.rings(x,.66,[(.41,.22,"brick"),(.40,1.98,"limestone"),(.50,2.11,tint),
                        (.30,2.32,tint),(.065,2.62,"gold")],8)
    for x in [-1,1]:
        art.box((x,-1.17,1.08),(.24,.09,.21),tint)
    art.finish(name)

export_mat=bpy.data.materials.new("Campaign vertex palette")
export_mat.diffuse_color=(1,1,1,1)
for index,(name,data) in enumerate(art.KIT.items()):
    obj=art.mesh("CP3_"+name.replace(" ","_"),*data)
    obj.location.x=(index%4)*5
    obj.location.y=(index//4)*5
    mesh=obj.data
    colors=mesh.color_attributes.new(name="FrontierColor",type="FLOAT_COLOR",domain="CORNER")
    for poly in mesh.polygons:
        rgba=mesh.materials[poly.material_index].diffuse_color
        for loop in poly.loop_indices:
            colors.data[loop].color=rgba
    mesh.color_attributes.active_color=colors
    mesh.materials.clear()
    mesh.materials.append(export_mat)
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(ROOT/"CampaignExtensions.blend"))
bpy.ops.export_scene.gltf(filepath=str(ROOT/"CampaignExtensions.glb"),export_format="GLB",
                         export_vertex_color="ACTIVE")
