"""Build the original diorama kit, its Blender scene, and Roblox mesh payload.

Run with Blender in background mode. Coordinates are authored in studs, Z up.
"""
import bpy
import json
import math
import random
from pathlib import Path
from mathutils import Vector

OUT = Path(__file__).resolve().parent
RNG = random.Random(1260)
PALETTE = {
    "felt":"EEE1C4", "linen":"C8B68F", "ink":"273348", "gold":"DFAB50",
    "ochre":"AD6D31", "umber":"604437", "wood":"956441", "endgrain":"C99057",
    "red":"9C4745", "steel":"91A9AE", "skin":"B67F56", "horse":"885137",
    "mane":"372E30", "roof":"506779", "snow":"DAE5DE", "stone":"818C89",
    "shade":"566760", "meadow":"9EAD6F", "grass":"889D60", "bank":"718452",
    "cut":"645744", "deep":"463F3A", "pine":"375B46", "needle":"567952",
    "birch":"D1C8A8", "leaf":"A4B65D", "water":"4B858D", "foam":"89BDC0",
    "furrow":"745941", "crop":"B5B85F", "mongol":"D6A54F", "rus":"DCE8E1",
    "dry":"C9B883", "rush":"657A50", "pebble":"9A9B82", "shallows":"649C99",
    "current":"43767F", "silt":"9C8962", "warmgrass":"A4AF72",
}
MATERIALS = {}
KIT = {}
PLACEMENTS = []
PARTS = []


def linear(byte):
    v = byte / 255
    return v / 12.92 if v < .04045 else ((v + .055) / 1.055) ** 2.4


def material(key):
    if key not in MATERIALS:
        rgb = bytes.fromhex(PALETTE[key])
        mat = bpy.data.materials.new(key)
        mat.diffuse_color = (*[linear(v) for v in rgb], 1)
        mat.use_nodes = True
        shader = mat.node_tree.nodes.get("Principled BSDF")
        shader.inputs["Base Color"].default_value = mat.diffuse_color
        shader.inputs["Roughness"].default_value = .87
        MATERIALS[key] = mat
    return MATERIALS[key]


def mesh(name, vertices, faces, colors):
    data = bpy.data.meshes.new(name + " geometry")
    data.from_pydata(vertices, [], faces)
    data.update()
    for key in dict.fromkeys(colors):
        data.materials.append(material(key))
    for poly, key in zip(data.polygons, colors):
        poly.material_index = data.materials.find(key)
    obj = bpy.data.objects.new(name, data)
    bpy.context.collection.objects.link(obj)
    return obj


def component(color):
    obj = bpy.context.object
    obj.data.materials.append(material(color))
    PARTS.append(obj)
    return obj


def box(pos, scale, color, angle=0):
    bpy.ops.mesh.primitive_cube_add(size=1, location=pos, rotation=(0,0,angle))
    obj = component(color)
    obj.scale = scale
    return obj


def gem(pos, scale, color, detail=1):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=detail, radius=1, location=pos)
    obj = component(color)
    obj.scale = scale
    return obj


def beam(a, b, radius, color, sides=6, tip=None):
    start, end = Vector(a), Vector(b)
    direction = end-start
    bpy.ops.mesh.primitive_cone_add(vertices=sides, radius1=radius,
        radius2=radius if tip is None else tip, depth=direction.length,
        location=(start+end)/2)
    obj = component(color)
    obj.rotation_euler = direction.to_track_quat("Z","Y").to_euler()
    return obj


def rings(x, y, levels, sides=10, angle=0):
    vertices = [(x+radius*math.cos(angle+i*math.tau/sides),
                 y+radius*math.sin(angle+i*math.tau/sides), z)
                for radius,z,_ in levels for i in range(sides)]
    faces = [tuple(reversed(range(sides)))]
    bottom = levels[0][2]
    colors = [bottom[0] if isinstance(bottom,tuple) else bottom]
    for row in range(len(levels)-1):
        for i in range(sides):
            a, b = row*sides+i, row*sides+(i+1)%sides
            faces.append((a,b,b+sides,a+sides))
            color = levels[row][2]
            colors.append(color[i%len(color)] if isinstance(color,tuple) else color)
    faces.append(tuple(range(len(vertices)-sides,len(vertices))))
    colors.append(levels[-1][2])
    PARTS.append(mesh("Faceted profile",vertices,faces,colors))


def finish(name):
    bpy.context.view_layer.update()
    verts, faces, colors = [], [], []
    for obj in PARTS:
        start = len(verts)
        verts.extend(tuple(obj.matrix_world @ v.co) for v in obj.data.vertices)
        obj.data.calc_loop_triangles()
        for tri in obj.data.loop_triangles:
            faces.append(tuple(start+i for i in tri.vertices))
            colors.append(obj.data.materials[tri.material_index].name)
    for obj in PARTS:
        bpy.data.objects.remove(obj, do_unlink=True)
    PARTS.clear()
    KIT[name] = (verts, faces, colors)


def place(name, x, y, z=0, yaw=0, scale=1):
    PLACEMENTS.append([name,round(x,4),round(y,4),z,yaw,scale])


def flag(x,y,z,tint):
    beam((x,y,.08),(x,y,z+.14),.049,"umber")
    cloth = [(x,y,z),(x+.72,y+.06,z-.08),(x+.52,y+.13,z-.30),
             (x+.74,y+.06,z-.51),(x,y,z-.47)]
    for vertices in (cloth,list(reversed([(a,b+.007,c) for a,b,c in cloth]))):
        PARTS.append(mesh("Swallowtail standard",vertices,[tuple(range(5))],[tint]))
    gem((x,y,z+.16),(.083,.083,.10),"gold")


def ger(x=0,y=0,s=1,royal=False):
    def profile(levels):
        rings(x,y,[(r*s,z*s,c) for r,z,c in levels],12,math.pi/12)
    profile([(1.42,0,"stone"),(1.48,.12,"shade"),(1.38,.22,"stone"),(1.38,.24,"stone")])
    profile([(1.34,.21,"felt"),(1.34,.82,"linen"),(1.39,.96,"ochre"),
             (1.45,1.02,"felt"),(1.38,1.12,"felt"),(.45,1.65,"linen"),
             (.34,1.78,"umber"),(.27,1.83,"ink")])
    for i in range(12):
        a=i*math.tau/12
        beam((x+1.34*s*math.cos(a),y+1.34*s*math.sin(a),.43*s),
             (x+.44*s*math.cos(a),y+.44*s*math.sin(a),1.66*s),.023*s,"linen",4)
    for dx in (-.30,.30):
        box((x+dx*s,y-1.30*s,.58*s),(.10*s,.18*s,.74*s),"wood")
    box((x,y-1.32*s,.54*s),(.51*s,.12*s,.62*s),"ink")
    box((x,y-1.37*s,.91*s),(.73*s,.18*s,.13*s),"gold" if royal else "umber")
    box((x,y-1.55*s,.15*s),(.66*s,.36*s,.16*s),"stone")


def hall(x,y,s):
    box((x,y,.15*s),(2.5*s,1.85*s,.30*s),"stone")
    for i in range(5):
        z=(.34+i*.18)*s
        for side in (-1,1):
            beam((x-1.21*s,y+side*.79*s,z),(x+1.21*s,y+side*.79*s,z),.106*s,"wood",5)
            beam((x+side*1.13*s,y-.88*s,z),(x+side*1.13*s,y+.88*s,z),.10*s,"umber",5)
    box((x,y,.78*s),(2.20*s,1.55*s,1.0*s),"wood")
    v=[(x+i*s,y+j*s,z*s) for i,j,z in
       [(-1.46,-1.05,1.18),(1.46,-1.05,1.18),(1.46,0,2.0),(-1.46,0,2.0),
        (-1.46,1.05,1.18),(1.46,1.05,1.18)]]
    PARTS.append(mesh("Split shingle gable",v,[(0,1,2,3),(3,2,5,4),(4,0,3),(1,5,2),(4,5,1,0)],
                      ["roof","ink","umber","wood","ink"]))
    for i in range(-4,5):
        beam((x+i*.30*s,y-1.03*s,1.20*s),(x+i*.30*s,y,2.026*s),.022*s,"steel",4)
    box((x-.38*s,y-.84*s,.62*s),(.46*s,.16*s,.65*s),"ink")
    box((x+.46*s,y-.86*s,.79*s),(.30*s,.09*s,.26*s),"gold")


def pine(x,y,z,s):
    beam((x,y,z),(x,y,z+1.48*s),.12*s,"umber",5,tip=.04*s)
    for tier,(rad,base,peak) in enumerate([(.64,.40,1.57),(.51,.86,2.00),(.36,1.34,2.36)]):
        rings(x+.04*tier*s,y,[(rad*s,z+base*s,("pine","needle")),
              ((rad*.89)*s,z+(base+.22)*s,"pine"),(.035*s,z+peak*s,"needle")],7,.19*tier)


def birch(x,y,z,s):
    beam((x,y,z),(x+.12*s,y,z+1.65*s),.088*s,"birch",5,tip=.046*s)
    for i in range(3):
        box((x+.02*s,y-.078*s,z+(.42+i*.29)*s),(.12*s,.04*s,.05*s),"shade",i*.14)
    gem((x+.05*s,y,z+1.69*s),(.64*s,.50*s,.69*s),"leaf",2)
    gem((x+.34*s,y+.06*s,z+1.56*s),(.47*s,.39*s,.49*s),"needle")


def rock(x,y,h,w,snow=False):
    sides=6
    levels=[]
    for z,r,dx,dy in [(0,w,0,0),(h*.48,w*.83,-w*.16,0),(h*.77,w*.53,-w*.29,w*.06),(h,w*.13,-w*.34,w*.10)]:
        levels.append([(x+dx+r*math.cos(i*math.tau/sides)*RNG.uniform(.82,1.12),
                        y+dy+r*math.sin(i*math.tau/sides)*RNG.uniform(.85,1.08),z+RNG.uniform(-.09,.08)*h)
                       for i in range(sides)])
    faces,colors=[(5,4,3,2,1,0)],["shade"]
    for tier in range(3):
        for i in range(sides):
            a,b=tier*sides+i,tier*sides+(i+1)%sides
            faces.extend([(a,b,a+sides),(b,b+sides,a+sides)])
            colors.extend([("snow" if snow and tier>=1 else ("stone","shade")[i%2]),
                           ("snow" if snow and tier>=2 else "stone")])
    faces.append(tuple(range(18,24)));colors.append("snow" if snow else "stone")
    PARTS.append(mesh("Broken ridge",sum(levels,[]),faces,colors))


def foot(skin="skin",rider=False,rus=False):
    tint="roof" if rus else "mongol"
    z=1.22 if rider else 0
    for side in (-1,1):
        if rider:
            beam((side*.30,-.02,z+.46),(side*.45,-.29,z+.09),.13,"ink",5)
            box((side*.46,-.38,z+.05),(.23,.34,.18),"mane")
        else:
            box((side*.15,-.09,.12),(.24,.40,.23),"mane")
            beam((side*.15,0,.20),(side*.15,.025,.62),.135,"ink",5)
    rings(0,0,[(.36,z+.52,tint),(.32,z+.69,"umber"),(.39,z+1.03,tint),
               (.32,z+1.19,"felt")],8,.14)
    beam((-.42,0,z+1.07),(.40,0,z+1.07),.16,tint)
    gem((0,-.035,z+1.36),(.26,.235,.27),skin,2)
    for x in (-.10,.10):
        box((x,-.238,z+1.39),(.055,.026,.043),"ink")
    if rus:
        rings(0,0,[(.282,z+1.43,"steel"),(.27,z+1.53,"roof"),
                   (.12,z+1.74,"steel"),(.025,z+1.88,"steel")],8)
        box((0,-.25,z+1.40),(.063,.09,.20),"steel")
    else:
        rings(0,0,[(.31,z+1.45,"mane"),(.33,z+1.54,"ochre"),
                   (.24,z+1.68,"gold"),(.09,z+1.78,"umber")],8)
        beam((0,.015,z+1.76),(0,.15,z+1.94),.055,"red",5,tip=.02)
    beam((-.37,0,z+1.06),(-.53,-.28,z+.9),.13,tint)
    beam((.37,0,z+1.06),(.49,-.30,z+.98),.13,tint)


def horse():
    gem((0,.10,1.02),(.46,1.00,.45),"horse",2)
    gem((0,.70,.99),(.44,.49,.47),"horse",2)
    beam((0,-.49,1.00),(0,-.90,1.62),.37,"horse",7,tip=.23)
    gem((0,-1.02,1.65),(.28,.43,.27),"horse",2)
    gem((0,-1.34,1.49),(.245,.31,.22),"mane")
    for side in (-1,1):
        beam((side*.12,-.98,1.81),(side*.19,-.91,2.06),.105,"horse",4,tip=.02)
        gem((side*.244,-1.13,1.69),(.039,.052,.047),"ink")
        for fore in (-1,1):
            root=(side*.28,fore*.59,1.0)
            joint=(side*.32,fore*.66+(side*.12),.52)
            hoof=(side*.34,fore*.67-(side*.08),.14)
            beam(root,joint,.182,"horse",5,tip=.115)
            beam(joint,hoof,.115,"horse",5,tip=.098)
            box((hoof[0],hoof[1]-.04,.09),(.24,.30,.16),"mane")
    beam((0,-.61,1.29),(0,-.81,1.89),.17,"mane",5,tip=.13)
    beam((0,.98,1.12),(.13,1.29,.78),.155,"mane",6,tip=.10)
    beam((.13,1.29,.78),(.24,1.39,.37),.11,"mane",5,tip=.035)
    box((0,.18,1.17),(.98,.98,.20),"red")
    box((0,.17,1.24),(.76,.68,.18),"umber")
    for side in (-1,1):
        beam((side*.19,-1.31,1.56),(side*.44,-.22,1.95),.025,"linen",4)


def army(name,tint):
    rings(0,0,[(.18,-.08,"deep"),(.88,-.08,"ink"),(.96,.01,tint),(.87,.075,"shade")],10)
    for obj in PARTS[:-1]:
        obj.location.z+=.075
    finish(name)


def unit_kit():
    horse()
    foot(rider=True)
    bow=[(-.62,-.42,1.86),(-.78,-.47,2.04),(-.71,-.51,2.25),
         (-.54,-.51,2.47),(-.57,-.42,2.65)]
    for a,b in zip(bow,bow[1:]):
        beam(a,b,.048,"gold",5)
    beam(bow[0],bow[-1],.013,"felt",4)
    beam((.43,.19,1.77),(.60,.31,2.59),.12,"umber",6)
    for i in range(3):
        beam((.55+i*.055,.31,2.30),(.61+i*.055,.34,2.73),.018,"wood",4)
        gem((.61+i*.055,.34,2.70),(.04,.034,.08),"felt")
    army("Mongol horse archer","mongol")
    foot()
    beam((.50,-.33,.05),(.55,-.47,2.38),.047,"ochre",5)
    beam((.55,-.47,2.26),(.57,-.48,2.60),.10,"steel",4,tip=.008)
    gem((-.41,-.35,.85),(.33,.11,.38),"red",2)
    army("Mongol spear guard","mongol")
    foot(rus=True)
    beam((-.49,-.37,.80),(-.49,-.53,.80),.43,"red",9)
    beam((-.49,-.50,.80),(-.49,-.56,.80),.355,"roof",9)
    gem((-.49,-.57,.80),(.109,.075,.11),"steel",2)
    beam((.50,-.33,.64),(.61,-.51,1.84),.068,"umber",5)
    box((.74,-.52,1.71),(.38,.17,.27),"steel",.1)
    army("Rus shield retainer","rus")


def settlement_kit():
    rings(0,0,[(1.85,0,"deep"),(1.95,.14,"shade"),(1.75,.29,"stone")],9)
    ger(0,0,1.15,True)
    flag(-1.02,.68,2.75,"mongol")
    for x in (-.79,.79):
        box((x,-1.53,.26),(.30,.28,.28),"wood")
    finish("Sarai council ger")
    ger()
    finish("Felt yurt")
    for x,y in [(-.88,-.64),(.79,.69)]:
        ger(x,y,.78)
    flag(-1.46,.45,2.36,"gold")
    finish("Pastoral hamlet")
    hall(0,0,1.02)
    hall(-1.28,.73,.58)
    flag(1.27,.52,2.76,"red")
    finish("Rus timber settlement")
    ger(0,.2,.71)
    for i in range(-7,8):
        for y in (-1.29,1.29):
            if y<0 and abs(i)<2:
                continue
            x=i*.235
            beam((x,y,0),(x,y,1.02+abs(i%3)*.073),.129,"wood" if i%2 else "umber",5,tip=.086)
    for side in (-1,1):
        for i in range(-5,6):
            beam((side*1.64,i*.235,0),(side*1.64,i*.235,1.14),.132,"wood",5,tip=.09)
        x=side*1.22
        box((x,.88,.72),(.85,.85,1.42),"umber")
        rings(x,.88,[(.67,1.33,"wood"),(.70,1.44,"roof"),(.16,2.03,"ink")],4,math.pi/4)
        beam((x,.88,1.5),(x,.88,2.38),.068,"wood",5)
    box((0,-1.29,1.00),(1.05,.23,.26),"wood")
    flag(1.30,.88,2.64,"gold")
    finish("Palisade fortress")
    box((0,0,.075),(2.53,1.60,.16),"furrow")
    for i in range(-2,3):
        box((i*.45,0,.15),(.28,1.42,.10),"ochre")
        for j in range(-2,3):
            gem((i*.45,j*.25,.24),(.105,.13,.21),"crop" if (i+j)%2 else "leaf")
    finish("Millet farm")
    box((0,0,.08),(2.18,1.43,.18),"cut")
    for z,cols in [(.29,[-.42,-.12,.18]),(.53,[-.27,.03])]:
        for y in cols:
            beam((-.78,y,z),(.87,y,z),.146,"umber",7)
            beam((.87,y,z),(.895,y,z),.112,"endgrain",7)
    for x in (-.82,.83):
        beam((x,.61,.03),(x,.61,1.12),.065,"wood",5)
    box((0,.64,1.03),(1.93,.43,.12),"linen")
    finish("Timber camp")


def terrain_kit():
    heights = {"Meadow":.22,"Steppe":.33,"Forest ground":.44,"Hill ground":.59,
               "Snow ground":.46,"River":-.29}
    for name, color, height in [("Meadow","meadow",.13),("Steppe","grass",.20),
          ("Forest ground","bank",.26),("Hill ground","meadow",.36),
          ("Snow ground","snow",.25),("River","water",-.22)]:
        height = heights[name]
        bank = ("shallows","water") if name=="River" else ("silt","bank","bank")
        rings(0,0,[(4.10,-1.48,"deep"),(4.30,-1.25,"cut"),(4.41,-.73,("cut","deep")),
                   (4.45,height-.22,bank),(4.36,height-.033,color),(4.11,height,color)],6,math.pi/6)
        if name=="River":
            points=[(-1.65,-3.46,height+.003),(.75,-3.68,height+.003),(1.90,-1.25,height+.003),
                    (1.29,1.22,height+.003),(.65,3.55,height+.003),(-1.93,3.62,height+.003),
                    (-.92,1.36,height+.003),(-.49,-1.08,height+.003)]
            PARTS.append(mesh("Deep current",points,[tuple(range(len(points)))],["current"]))
        finish(name)
    for i in range(3):
        pine(-.94,.46,0,.96+i*.10)
        pine(.71,.95,0,.69)
        pine(.28,-.43,0,.64)
        pine(-1.4,-.60,0,.54+i*.04)
        pine(1.39,.49,0,.64)
        pine(.64,1.50,0,.53)
        if i!=0:
            birch(-.86,-.40,0,.71)
        rock(1.12,-.38,.26,.37)
        finish(f"Forest grove {i+1}")
    rock(0,.36,3.44,1.92,True)
    rock(1.30,.31,2.12,1.14,True)
    rock(-1.36,-.48,1.14,.86)
    finish("Snow ridge")
    rings(-.22,.18,[(1.86,0,"bank"),(1.63,.31,("meadow","grass","bank")),
                    (1.02,.68,("grass","meadow")),(.43,.85,"meadow")],7,.19)
    rock(-.59,.55,.76,.86)
    rock(.86,-.17,.34,.48)
    finish("Weathered hills")
    for variant in range(3):
        for index in range(4+variant):
            x,y=RNG.uniform(-.48,.48),RNG.uniform(-.42,.42)
            for bend in (-1,0,1):
                z=RNG.uniform(.11,.33)
                PARTS.append(mesh("Wind bent grass",
                    [(x-.055,y,0),(x+.055,y,0),(x+bend*.12,y-.08,z)],
                    [(0,1,2),(2,1,0)],["dry" if index%3==0 else "rush"]*2))
        gem((.58,.25,.07),(.20,.15,.10),"pebble")
        finish(f"Steppe tuft {variant+1}")
    for i in range(5):
        x,y=i*.30-.58,RNG.uniform(-.18,.18)
        for bend in (-1,0,1):
            beam((x,y,0),(x+bend*.12,y+.07,.26+RNG.random()*.24),.024,"rush",4,tip=.010)
        gem((x+.06,y-.15,.035),(.10,.09,.056),"silt")
    finish("Riverbank reeds")
    for i in range(-4,5):
        box((i*.74,0,.19),(.714,2.05,.16),"wood" if i%3 else "endgrain",i*.013)
    for y in (-.93,.93):
        beam((-3.31,y,.60),(3.31,y,.60),.082,"umber",4)
        for x in (-3.31,-1.66,0,1.66,3.31):
            beam((x,y,-.15),(x,y,.73),.105,"wood",5)
    finish("Timber crossing")
    for i in range(-3,4):
        rings(i*.93,math.sin(i*1.1)*.24,[(.48,-.22,"shade"),(.50,-.03,"stone"),
               (.42,.07,"linen")],6,i*.24)
    finish("Stone ford")
    for i in range(3):
        x,y=RNG.uniform(-1.8,.75),-1.7+i*1.52
        verts=[(x,y,.012),(x+1.38,y+.12,.013),(x+.97,y+.19,.012),(x+.21,y+.075,.012)]
        PARTS.append(mesh("Water glint",verts,[(0,1,2,3)],["foam"]))
    finish("River glints")


def village_details():
    for i in range(5):
        x,y=-.87+i*.40, math.sin(i*.65)*.13
        rings(x,y,[(.25,0,"silt"),(.24,.045,"dry"),(.18,.055,"linen")],6,i*.34)
    finish("Village footpath")
    for x,y in [(-.27,-.11),(.23,-.14),(.00,.17)]:
        rings(x,y,[(.17,0,"shade"),(.19,.06,"shade"),(.17,.22,"wood"),(.13,.25,"ochre")],7)
    beam((.40,.24,.04),(.70,.30,.04),.056,"wood",5)
    finish("Village supply yard")
    for index in range(5):
        x=index*.40-.80
        beam((x,0,0),(x,0,.48),.065,"umber",5,tip=.046)
    for z in (.21,.36):
        beam((-.81,0,z),(.81,0,z),.045,"wood",5)
    finish("Pasture fence")


def layout():
    rows=[
        ["Forest ground","Hill ground","River","Snow ground","Snow ground"],
        ["Steppe","Meadow","River","Hill ground","Forest ground"],
        ["Meadow","Steppe","River","Meadow","Forest ground"],
        ["Forest ground","Meadow","River","Meadow","Hill ground"],
        ["Hill ground","Steppe","Meadow","River","Forest ground"],
    ]
    features={
        (0,0):[("Forest grove 1",0,.40,.85)],(0,1):[("Weathered hills",0,.59,.93)],
        (0,3):[("Snow ridge",0,.38,.95)],(0,4):[("Snow ridge",.13,.38,.72)],
        (1,0):[("Millet farm",-.65,.45,1.15)],
        (1,1):[("Sarai council ger",-.90,.55,1.14),("Mongol horse archer",1.62,-1.26,1.13)],
        (1,3):[("Weathered hills",.10,.52,.83)],(1,4):[("Forest grove 2",0,.48,1.08)],
        (2,0):[("Pastoral hamlet",-.15,.44,1.11)],
        (2,1):[("Mongol spear guard",.36,-.32,1.26)],
        (2,3):[("Rus timber settlement",.16,.54,1.11),("Rus shield retainer",-.88,-1.51,1.17)],
        (2,4):[("Forest grove 3",-.30,.53,.93)],
        (3,0):[("Forest grove 2",-.05,.67,1.03)],(3,1):[("Felt yurt",-.08,.24,1.03),("Timber camp",1.62,-1.37,.84)],
        (3,3):[("Palisade fortress",.25,.46,1.25)],(3,4):[("Weathered hills",-.15,.47,1.02)],
        (4,0):[("Weathered hills",0,.37,.86)],(4,2):[("Mongol horse archer",0,-.10,1.09)],
        (4,4):[("Forest grove 1",0,.51,.94)],
    }
    levels={"Forest ground":.44,"Hill ground":.59,"Snow ground":.46,
            "Meadow":.22,"Steppe":.33,"River":-.29}
    for r,row in enumerate(rows):
        for q,name in enumerate(row):
            x=(q-2+(r%2)*.5)*math.sqrt(3)*4.48
            y=(2-r)*6.72
            place(name,x,y)
            if name=="River":
                place("River glints",x,y,-.291,0 if r%2 else .4)
                if r in (1,3,4):
                    place("Riverbank reeds",x-2.55,y+.25,levels[name],.42,.93)
                    place("Riverbank reeds",x+2.65,y-.52,levels[name],-.36,.86)
            if (r,q)==(2,2):
                place("Timber crossing",x,y,.05,0,1.13)
            if (r,q)==(0,2):
                place("Stone ford",x,y,-.015,-.22)
            for asset,dx,dy,scale in features.get((r,q),[]):
                yaw=math.pi*.12 if asset.startswith("Mongol") else -math.pi*.30 if asset.startswith("Rus shield") else 0
                place(asset,x+dx,y+dy,levels[name],yaw,scale)
            if name not in {"Snow ground","River"}:
                for i,(dx,dy) in enumerate([(-2.04,-1.42),(2.08,.94)]):
                    place(f"Steppe tuft {(q+r+i)%3+1}",x+dx,y+dy,levels[name],(q+i)*.43,.63)
            if (r,q) in {(1,1),(2,0),(2,3),(3,1)}:
                place("Village footpath",x-.36,y-1.89,levels[name],.13,1.04)
                place("Village supply yard",x+1.65,y+1.22,levels[name],-.12,.86)
                if (r,q) in {(1,1),(2,3)}:
                    place("Felt yurt" if q==1 else "Rus timber settlement",x-2.27,y+1.57,
                          levels[name],.07,.46)
                else:
                    place("Pasture fence",x+.03,y+2.18,levels[name],.22,.92)


def export():
    catalog={}
    shared={}
    for name,(verts,faces,colors) in KIT.items():
        catalog[name]={"vertices":[[round(x,4),round(z,4),round(-y,4)] for x,y,z in verts],
                       "faces":[[a+1,b+1,c+1,color] for (a,b,c),color in zip(faces,colors)]}
    scene_objects=[]
    independent={"Mongol horse archer","Mongol spear guard","Rus shield retainer",
                 "Sarai council ger","Felt yurt","Pastoral hamlet","Rus timber settlement",
                 "Palisade fortress","Millet farm","Timber camp","Timber crossing","Stone ford"}
    counts={}
    for name,x,y,z,yaw,scale in PLACEMENTS:
        counts[name]=counts.get(name,0)+1
        identity=("Unit" if name in {"Mongol horse archer","Mongol spear guard","Rus shield retainer"}
                  else "Building") if name in independent else "Scenery"
        label=f"{identity}_{name.replace(' ','_')}_{counts[name]:02}"
        if name in shared:
            obj=bpy.data.objects.new(label,shared[name])
            bpy.context.collection.objects.link(obj)
        else:
            obj=mesh(name,*KIT[name])
            obj.name=label
            shared[name]=obj.data
        obj.location=(x,y,z)
        obj.rotation_euler.z=yaw
        obj.scale=(scale,scale,scale)
        scene_objects.append(obj)
    bpy.ops.object.select_all(action="DESELECT")
    for obj in scene_objects:
        obj.select_set(True)
    # One material primitive per object, with the original face palette baked
    # to corner colors. This preserves independence without a MeshPart per color.
    export_mat=bpy.data.materials.new("Frontier vertex palette")
    export_mat.diffuse_color=(1,1,1,1)
    for data in shared.values():
        colors=data.color_attributes.new(name="FrontierColor",type="FLOAT_COLOR",domain="CORNER")
        materials=list(data.materials)
        for poly in data.polygons:
            rgba=materials[poly.material_index].diffuse_color
            for ix in poly.loop_indices:
                colors.data[ix].color=rgba
        data.color_attributes.active_color=colors
        data.materials.clear()
        data.materials.append(export_mat)
    bpy.ops.export_scene.gltf(filepath=str(OUT/"HordeVisualSandbox.glb"),export_format="GLB",
                             use_selection=True,export_vertex_color="ACTIVE")
    for name,data in shared.items():
        shades=KIT[name][2]
        data.materials.clear()
        keys=list(dict.fromkeys(shades))
        for key in keys:
            data.materials.append(material(key))
        for poly,key in zip(data.polygons,shades):
            poly.material_index=keys.index(key)
    bpy.ops.object.camera_add(location=(37,-60,57))
    camera=bpy.context.object
    camera.rotation_euler=(Vector((1,0,0))-camera.location).to_track_quat("-Z","Y").to_euler()
    camera.data.type="ORTHO"
    camera.data.ortho_scale=62
    bpy.context.scene.camera=camera
    bpy.context.scene.render.engine="BLENDER_EEVEE"
    for name,xyz,power,s in [("Warm key",(-18,-24,37),3400,24),("Cool fill",(26,14,25),1400,30)]:
        bpy.ops.object.light_add(type="AREA",location=xyz)
        light=bpy.context.object;light.name=name;light.data.energy=power;light.data.shape="DISK";light.data.size=s
        light.rotation_euler=(-light.location).to_track_quat("-Z","Y").to_euler()
    bpy.context.scene.render.resolution_x=1440
    bpy.context.scene.render.resolution_y=1000
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.wm.save_as_mainfile(filepath=str(OUT/"HordeVisualSandbox.blend"))
    (OUT/"mesh_catalog.json").write_text(json.dumps({"palette":PALETTE,"assets":catalog,"placements":PLACEMENTS},
        separators=(",",":")),encoding="utf-8")
    print("KIT",len(KIT),"MESH INSTANCES",len(PLACEMENTS),"SCENE TRIANGLES",
          sum(len(KIT[p[0]][1]) for p in PLACEMENTS),"LARGEST MESH",max(len(d[1]) for d in KIT.values()))


if __name__ == "__main__":
    bpy.ops.wm.read_factory_settings(use_empty=True)
    terrain_kit()
    settlement_kit()
    village_details()
    unit_kit()
    layout()
    export()
