"""Run paint.py first. Blender -Y becomes Godot +Z."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from parts_io import *
for name,c in [('Ivory','ddcd99 ffe4a8'),('Red','912d25 b33c23'),('Brass','925523 e6a945'),('Pond','226a81 499f9b'),('Foam','79dadd b5f5e8')]:material(name,c)
paint('Meadow')
mesh([(-48,-48,0),(48,-48,0),(48,48,0),(-48,48,0)],[(0,1,2,3)],'Meadow')
uvs[:]=[(0,0),(1,0),(1,1),(0,1)]
export('town_ground')
for k in range(3):paint('Canopy'+str(k),True)
pole('Beam',0,0,0,4.8,.44,.14)
for i in range(8):
    a=i*pi/4
    rod('Beam',(.8*cos(a),.8*sin(a),.04),(0,0,.82),.1,.23,5)
    rod('Door',(0,0,1.8+i*.15),(1.48*cos(a),1.48*sin(a),3.5+i*.14),.19,.055,6)
# Layered dished patches. Each card has 16 quads and a transparent broken margin.
def patch(x,y,z,r,a,tilt,tier):
    start=len(verts)
    for j in range(5):
        for i in range(5):
            u,v=i/2-1,j/2-1
            verts.append((x+r*(u*cos(a)-v*sin(a)),y+r*(v*cos(a)+u*sin(a)),z+r*(.16*(u*u+v*v)-u*tilt)))
    for j in range(4):
        for i in range(4):
            t=start+5*j+i
            faces.append((t,t+1,t+6,t+5))
            ids.append(list(mats).index('Canopy'+str(tier)))
            uvs.extend([(s/4,t/4) for s,t in ((i,j),(i+1,j),(i+1,j+1),(i,j+1))])
for ring,(num,rad,z,size,tier) in enumerate([(12,1.48,3.03,1.04,0),(15,1.74,3.68,1,0),(12,1.5,4.26,1.12,1),(9,1.13,4.88,1.12,1),(6,.74,5.35,1.03,2),(3,.3,5.77,.94,2)]):
    for i in range(num):
        a=i*2*pi/num+ring*1.62
        r=rad+rng.uniform(-.18,.18)
        patch(r*cos(a),r*sin(a),z+rng.uniform(-.23,.23),size*rng.uniform(.84,1.22),a,rng.uniform(.24,.57) if ring<4 else rng.uniform(.07,.25),tier)
for i in range(104):
    a=i*2.4
    z=rng.uniform(3.02,5.83)
    r=(2.3-.24*(z-3)**2)*rng.uniform(.62,1.06)
    patch(r*cos(a),r*sin(a),z,rng.uniform(.42,.78),a,rng.uniform(.26,.76),min(2,int(z-3)))
# Smaller outer tufts break the silhouette of the wider supporting cards.
for i in range(130):
    a=i*2.39996
    z=rng.uniform(3.12,5.91)
    r=(2.67-.225*(z-3)**2)*rng.uniform(.87,1.07)
    patch(r*cos(a),r*sin(a),z,rng.uniform(.26,.52),a,rng.uniform(.44,1.28),min(2,int(z-3)))
export('oak')
for i in range(7):
    a=i*2.4
    patch(.29*cos(a),.29*sin(a),.32+i*.046,.54,a,.55,i//3)
export('shrub')
for i in range(12):
    x,y=rng.uniform(-.42,.42),rng.uniform(-.3,.3)
    h=rng.uniform(.15,.42)
    box('Leaf',x,y,h/2,.042,.042,h)
    box(['Ivory','Bloom','Brass'][i%3],x,y,h,.13,.12,.11)
export('wildflowers')
for z,h,r,rr in [(0,.16,1.48,1.48),(.16,.32,1.34,1.39),(.48,.11,1.49,1.49)]:
    pole('Stone',0,0,z,h,r,rr,16)
pole('Pond',0,0,.59,.035,1.29,None,16)
for i in range(16):
    a=i*pi/8
    rod('Stone',(1.39*cos(a),1.39*sin(a),.64),(1.39*cos(a+pi/8),1.39*sin(a+pi/8),.64),.13,None,6)
pole('Stone',0,0,.61,.83,.39,.2)
pole('Stone',0,0,1.36,.27,.24,.8,12)
pole('Pond',0,0,1.63,.04,.75,None,12)
pole('Brass',0,0,1.67,.46,.18,.06)
pole('Foam',0,0,2.12,.17,.07,.14)
for i in range(8):
    a=i*pi/4
    for j in range(9):
        r=.67+j*.047
        z=1.69-.016*j*j
        rod('Foam' if j in (0,7) else 'Pond',(cos(a)*r,sin(a)*r,z),(cos(a)*(r+.047),sin(a)*(r+.047),1.69-.016*(j+1)**2),.033)
    box('Foam',1.14*cos(a),1.14*sin(a),.64,.21,.14,.07)
export('fountain')
pole('Stone',0,0,0,.42,.26,.2)
pole('Beam',0,0,.38,2,.11,.082)
for z in (.48,2.18,2.92):pole('Brass',0,0,z,.08,.16)
pole('Beam',0,0,2.24,.15,.18,.39,6)
pole('Honey',0,0,2.39,.52,.31,.31,6)
for i in range(6):pole('Beam',.31*cos(i*pi/3),.31*sin(i*pi/3),2.39,.55,.033)
pole('Beam',0,0,2.91,.34,.47,.08,6)
pole('Brass',0,0,3.24,.15,.08,.025)
export('lantern')
for x in (-1,1):
    box('Beam',x,0,.56,.18,.18,1.12)
    box('Wood',x,0,1.14,.23,.23,.11)
for z in (.38,.84):box('Wood',0,0,z,2,.14,.19)
export('rail')
for x in (-.72,.72):box('Beam',x,0,1,.14,.18,2)
box('Door',0,0,1.38,1.66,.18,1.08)
box('Tile',0,0,2,1.98,.66,.2)
for x,z in [(-.45,1.38),(.36,1.47),(0,1.22)]:
    box('Ivory',x,-.11,z,.36,.04,.46)
    box('Red',x,-.15,z+.18,.07,.06,.06)
    for h in [-.1,0,.08]:box('Door',x,-.135,z+h,.23,.02,.025)
export('notice')
material('Tile','351e2b 65283d 84384a b35245')
material('Wood','886042 d4af7c e0c48c ffe1aa')
cottage()
box('Stone',0,0,1.49,5.39,4.04,1.78)
box('Beam',0,-2.55,3,5.7,1.21,.18)
for x in [-2.48,2.48]:
    box('Beam',x,-2.92,1.5,.18,.19,3)
    box('Stone',x,-2.92,.35,.41,.38,.7)
for i in range(-10,11):box('Beam',.26*i,-3.08,3.4,.078,.1,.72)
box('Wood',0,-3.08,3.78,5.5,.18,.13)
for x in [-1.49,1.49]:
    box('Red',x,-3.19,3.27,.68,.08,.94)
    box('Brass',x,-3.25,3.3,.32,.05,.32,.785)
export('inn',1.23)
material('Tile','602e23 b44825 ce612a ff9951')
material('Wood','a3582c e3b165 f0c985 ffe1aa')
cottage()
for j in range(17):
    x=.31*(j-8)
    mat='Red' if j%2 else 'Ivory'
    rod(mat,(x,-2.08,2.91),(x,-3.25,2.46),.22,None,8)
    box(mat,x,-3.25,2.38,.31,.14,.24)
for x in (-2.46,2.46):box('Beam',x,-3.17,1.18,.105,.105,2.36)
box('Door',1.94,-3.02,.44,1.56,.81,.88)
box('Wood',1.94,-3.02,.94,1.68,.9,.15)
for i in range(4):
    x=1.39+.36*i
    rod('Brass',(x,-3.33,1.13),(x,-2.71,1.13),.15)
    for j in range(3):box('Ivory',x,-3.2+.17*j,1.27,.16,.054,.04)
export('bakery')
