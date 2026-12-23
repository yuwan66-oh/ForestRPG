"""Blender 5.3 background build. +Y points towards the tree (-Z in Godot)."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from parts_io import *

paint('Sigil')
material('Basalt','222c39 48565f 607077 78877d')
# Keep the shared masonry pattern and GLB material ID, but save the two
# palettes separately in the source textures directory after packing.
town_stone = bpy.data.images['Stone']
material('Stone','263342 55606e 697381 96a399')
arena_stone = next(n.image for n in mats['Stone'].node_tree.nodes if n.type == 'TEX_IMAGE')
material('Gilt','825731 d8ad66')
material('Mint','218977 6beace')
material('Lichen','3a583d 80b74c')
material('Root','271d25 46312d')
for name,energy in [('Mint',1.65),('Lichen',.4)]:
    n=mats[name].node_tree
    p=n.nodes.get('Principled BSDF')
    n.links.new(p.inputs['Base Color'].links[0].from_socket,p.inputs['Emission Color'])
    p.inputs['Emission Strength'].default_value=energy

# Stepped stone base and 96 individual faces forming the mosaic surface.
pole('Stone',0,0,-1.1,.42,10.4,10.4,64)
pole('Basalt',0,0,-.68,.27,10.04,9.97,64)
pole('Stone',0,0,-.41,.4,9.62,9.55,96)
for j in range(96):
    pts=[(0,0,0)]+[(9.55*cos(a*pi/48),9.55*sin(a*pi/48),0) for a in (j,j+1)]
    mesh(pts,[(0,1,2)],'Sigil')
    uvs[-3:]=[(.5+x/19.1,.5+y/19.1) for x,y,z in pts]
for j in range(64):
    a=j*pi/32
    x,y=9.58*cos(a),9.58*sin(a)
    rod('Gilt',(x-.66*sin(a),y+.66*cos(a),-.09),(x+.66*sin(a),y-.66*cos(a),-.09),.041,None,5)
    for i in range(rng.randint(2,9)):
        box('Lichen',x+rng.uniform(-.48,.48),y+rng.uniform(-.48,.48),.025,.24,.18,.06)
export('sanctum')

# Carved tapering stela, brass diamond cage and a hovering shard.
for z,scale,h in [(.19,1.63,.4),(.56,1.32,.34),(.81,1.15,.12),(3.48,1.04,.23),(3.71,1.23,.18)]:
    box('Stone',0,0,z,scale,scale,h)
    box('Gilt',0,0,z+h*.5,scale+.04,scale+.04,.044)
for j in range(4):box('Stone',0,0,1.18+.63*j,1.02,1.02,.62)
for side in [-1,1]:
    box('Gilt',side*.405,-.526,2.1,.03,.045,2.38)
    box('Mint',side*.32,-.528,2.1,.022,.042,1.83)
    for j in range(4):
        box('Lichen',side*.52,rng.uniform(-.5,.5),3.68,.18,.21,.3)
for z,s in [(1.47,.21),(2.14,.45),(2.81,.21)]:
    box('Gilt',0,-.556,z,s,.1,s,pi/4)
    box('Basalt',0,-.619,z,s*.82,.05,s*.82,pi/4)
    box('Mint',0,-.655,z,s*.44,.04,s*.44,pi/4)
pole('Gilt',0,0,3.82,.35,.58,.25,4)
pole('Mint',0,0,4.22,.45,.026,.37,5)
pole('Mint',0,0,4.67,.64,.37,.018,5)
export('stele')

for j in range(4):pole('Stone',0,0,.57*j,.55,.79,.8,9)
pole('Gilt',0,0,.1,.08,.84,None,9)
for i in range(11):
    a=i*pi/5.5
    h=rng.uniform(.24,.87)
    pole('Basalt',.47*cos(a),.47*sin(a),2.23,h,.27,.15,5)
    box('Lichen',.52*cos(a),.52*sin(a),2.23+h,.25,.23,.09)
export('broken_pillar')

# Ancient tree: twisted buttress roots, coarse fluted trunk, hanging vines.
pole('Root',0,0,-1,10,2.55,1.88,13)
def chain(points,radii,mat):
    for i in range(len(points)-1):rod(mat,points[i],points[i+1],radii[i],radii[i+1],8)
for i in range(19):
    a=i*pi*2/19
    rd=rng.uniform(4.6,7)
    path=[(r*cos(a+d),r*sin(a+d),z) for r,d,z in
          [(rd,.18,-.07),(rd*.78,.12,.61),(3.28,0,1.08),(2.21,-.1,3.02),
           (2.04,.36,5.85),(2.34,.66,8.55),(5.13,.74,10.84)]]
    chain(path,[.05,.4,.7,.88,.73,.68,.24],'Beam' if i%2 else 'Root')
    if i%2==0:
        vein=[(x*1.053,y*1.053,z+.07) for x,y,z in path]
        chain(vein,[.02,.05,.07,.059,.043,.025,.014],'Mint')
    for j in range(7):
        x,y=rd*.8*cos(a+.12),rd*.8*sin(a+.12)
        box('Lichen',x+rng.uniform(-.22,.22),y+rng.uniform(-.22,.22),.84,.14,.12,.10)
for side in [-1,1]:
    chain([(0,0,3.2),(side*2.9,0,5.66),(side*6,.2,6.5),(side*9,0,9)],
          [1.14,1,.65,.19],'Root')
    for i in range(16):
        x=side*rng.uniform(3.7,7.3)
        z=6.14+max(0,abs(x)-5.9)*.74
        length=rng.uniform(1,4.5)
        rod('Leaf',(x,-.16,z),(x,-.16,z-length),.04,.016)
        for j in range(int(length*4)):
            box('Lichen' if j%4==2 else 'Leaf',x+(-1)**j*.07,-.18,z-j*.25,.16,.09,.25,(-1)**j*.66)
        pole('Mint',x,-.16,z-length,.18,.064,.01)
box('Gilt',0,-3.04,3.92,1.45,.18,1.45,pi/4)
box('Basalt',0,-3.16,3.92,1.22,.16,1.22,pi/4)
box('Mint',0,-3.32,3.92,.76,.18,.76,pi/4)
box('Root',0,-3.44,3.92,.39,.1,.39,pi/4)
export('elderheart')
pole('Basalt',0,0,-1.6,.54,46,46,48)
export('underwood')
pole('Stone',0,0,0,.29,.55,.48)
pole('Gilt',0,0,.29,.08,.45,.39)
pole('Basalt',0,0,.37,.71,.31,.24)
pole('Gilt',0,0,1.08,.17,.29,.54)
pole('Stone',0,0,1.25,.26,.54,.73)
pole('Honey',0,0,1.51,.22,.52,.35)
for i in range(8):
    a=i*pi/4
    rod('Honey',(.38*cos(a),.38*sin(a),1.55),(.18*cos(a),.18*sin(a),rng.uniform(1.94,2.52)),.19,.018,5)
export('votive')

arena_stone.filepath_raw=str(B/'textures'/'ArenaStone.png')
arena_stone.save()
town_stone.save()
