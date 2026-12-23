"""Build an open-front timber inn, individual furnishing modules and hinged loot.
Coordinates use Blender +Y towards the back (Godot -Z)."""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).parent))
from parts_io import *
paint("HallFloor")
for key,palette in [
    ('Brandy','643129 9a5331'),('Plaster','c98e55 f0cd90'),('Burgundy','562432 9d3540'),
    ('Ginger','ad4526 f08432'),('Bluebell','182435 364661'),('Coal','19151c 26202a'),
    ('Sage','1f3734 396558'),('GoldTrim','7a3e22 dba652'),('Porcelain','baa282 f5e3ae'),
    ('Tonka','513233 674448'),('LampOil','f28730 ffcc61'),('Ashes','3a2527 403032')]:
    material(key,palette)
bsdf=mats['LampOil'].node_tree.nodes.get('Principled BSDF')
bsdf.inputs['Emission Color'].default_value=(1,.40,.048,1)
bsdf.inputs['Emission Strength'].default_value=2.2

def candle(x,y,z,s=1):
    pole('GoldTrim',x,y,z,.04*s,.12*s,.08*s)
    pole('Porcelain',x,y,z+.04*s,.23*s,.055*s)
    pole('LampOil',x,y,z+.27*s,.11*s,.044*s,.004*s)
def bottle(x,y,z,s,col):
    pole(col,x,y,z,.28*s,.10*s,.093*s)
    pole(col,x,y,z+.28*s,.064*s,.093*s,.037*s)
    pole(col,x,y,z+.344*s,.11*s,.039*s)
    pole('GoldTrim',x,y,z+.452*s,.053*s,.044*s)
    pole('Porcelain',x,y,z+.08*s,.11*s,.103*s)
def cupboard(x,y):
    box('Ashes',x,y,1.58,2.09,.21,3.1)
    for dx in (-1,1):
        box('Door',x+dx*.98,y-.23,1.56,.12,.58,3.12)
    for j in range(5):
        z=.14+j*.741
        box('Wood',x,y-.21,z,2.12,.64,.099)
        box('GoldTrim',x,y-.533,z+.018,2.16,.027,.022)
        if j==4:break
        if j>1:
            for i in range(7):
                if rng.random()<.14:continue
                bottle(x+(i-3)*.252,y-.28,z+.06,rng.uniform(.67,1.23),rng.choice(['Sage','Burgundy','Brandy','Bluebell']))
        else:
            for i in range(2):
                box('Wood',x-.468+i*.941,y-.31,z+.36,.89,.38,.55)
                box('GoldTrim',x-.468+i*.941,y-.534,z+.42,.18,.06,.071)
def planter(x,y,z=0):
    pole('Brandy',x,y,z,.61,.26,.37)
    pole('GoldTrim',x,y,z+.57,.1,.4)
    for i in range(20):
        a=i*2.4
        v=(x+.38*cos(a),y+.38*sin(a),z+rng.uniform(.82,1.47))
        rod('Sage',(x,y,z+.62),v,.036,.024,4)
        rod('Leaf',v,(v[0]+.17*cos(a),v[1]+.18*sin(a),v[2]-.28),.14,.015,4)
        if i%4==0:box('Ginger',*v,.14,.14,.17)
def window(x):
    box('Door',x,4.77,2.23,1.98,.36,2.42)
    box('Honey',x,4.55,2.26,1.66,.07,1.94)
    for i in range(-2,3):
        box('Beam',x+.41*i,4.47,2.28,.05,.08,2.01)
    for j in range(4):
        box('Door',x,4.46,1.3+j*.64,1.73,.1,.062)
    for i in [-1,1]:
        box('Burgundy',x+i*.94,4.4,2.31,.33,.35,2.27)
        box('GoldTrim',x+i*.94,4.28,1.96,.35,.33,.13)
        for k in range(4):
            pole('Burgundy',x+i*(.96-.209*k),4.34,3.33-.178*(3-k),.21+.178*(3-k),.18)
    box('Wood',x,4.49,1.12,2.22,.65,.12)
    candle(x-.46,4.28,1.19)
    candle(x-.18,4.28,1.19,.72)

# Cutaway shell. Edge caps and a dark base keep the diorama legible.
box('Coal',0,0,-.52,15.35,10.95,.93)
box('GoldTrim',0,0,-.19,15.44,11.05,.074)
box('Beam',0,0,-.09,15.4,10.99,.154)
mesh([(-7.26,-5,.0),(7.26,-5,.0),(7.26,5,0),(-7.26,5,0)],[(0,1,2,3)],'HallFloor')
uvs[-4:]=[(0,0),(1,0),(1,1),(0,1)]
for side in [-1,1]:
    for i in range(10):
        y=4.53-i
        h=4.14 if i<4 else (3.88 if i<6 else 2.66 if i<8 else 1.72)
        box('Plaster',side*7.36,y,h*.5,.28,1.03,h)
        for j in range(5):
            box('Door',side*7.19,y,.13+.254*j,.12,.98,.233)
        box('Beam',side*7.38,y,h,.67,1.05,.18)
        box('Wood',side*7.17,y,1.24,.16,1.03,.08)
        if i%2==1:
            box('Beam',side*7.32,y-.48,h*.5,.57,.27,h+.18)
    box('Door',side*4.28,-5.08,.14,5.83,.25,.29)
    for j in range(3):
        box('GoldTrim',side*(1.42+.12*j),-5.18,.24,.028,.13,.17)
    for x in (1.39,6.94):
        pole('Beam',side*x,-5.05,0,.72,.17,.16,6)
        pole('GoldTrim',side*x,-5.05,.66,.091,.19,.15,6)
    planter(side*6.49,-4.19)
    planter(side*6.56,3.67)
    candle(side*1.39,-5.05,.76,.94)
box('Plaster',0,5,2.14,14.85,.36,4.28)
for i in range(6):box('Beam',0,4.79,.11+i*.21,14.67,.14,.2)
for i in range(-3,4):box('Beam',i*2.33,4.76,2.19,.21,.47,4.38)
for z in (1.28,3.72,4.27):box('Beam',0,4.72,z,14.77,.54,.25)
for x in (-5.81,1.14,5.81):window(x)
for x in (-3.46,-1.17):cupboard(x,4.48)
for x in (-4.68,0.,2.33):
    box('GoldTrim',x,4.36,3.33,.15,.81,.18)
    pole('GoldTrim',x,4.05,2.76,.13,.25,.26,5)
    pole('LampOil',x,4.05,2.89,.46,.18,.16,5)
    pole('Beam',x,4.05,3.35,.15,.26,.065,5)
for x in [-6.38,-5.58]:
    pole('Door',x,2.37,0,1.07,.43,.41,10)
    for h in [.17,.85,1.07]:pole('GoldTrim',x,2.37,h,.058,.453,None,10)
    pole('Brandy',x,2.37,1.14,.04,.412)
export('hall')

# The hearth, pass-through counter and shared tables are placeable separately.
for k in range(6):
    box('Stone',0,.38,1.86+k*.395,2.76-.14*k,.95,.376)
box('Coal',0,.58,.95,1.85,.18,1.63)
box('Ashes',0,0,.13,2.78,1.96,.26)
for side in (-1,1):
    for i in range(4):
        box('Stone',side*1.1,0,.42+i*.385,.54,1.25,.37)
    box('GoldTrim',side*1.09,-.643,1.37,.33,.05,.33,.785)
    box('Coal',side*.53,-.61,.445,.12,.1,.55)
    candle(side*1.06,-.26,2.245,1.44)
    candle(side*.83,-.31,2.245,.98)
for j in range(5):
    box('Stone',(j-2)*.568,0,1.906,.548,1.39,.35)
box('Door',0,0,2.14,3.12,1.67,.18)
box('GoldTrim',0,0,2.226,3.09,1.65,.039)
for j in range(4):
    rod('Door',(-.67,-.44+.18*j,.34),(.65,-.52+.19*j,.47),.112)
for j in range(2):
    box('GoldTrim',0,-.7,.37+.22*j,1.25,.055,.047)
box('Beam',0,-.189,3.04,1.25,.15,1.24,.785)
box('GoldTrim',0,-.275,3.04,1.12,.035,1.12,.785)
box('Burgundy',0,-.3,3.04,.96,.035,.96,.785)
for a in range(8):
    box('GoldTrim',.29*cos(a*pi/4),-.34,3.04+.29*sin(a*pi/4),.105,.07,.104,.785)
box('LampOil',0,-.369,3.04,.22,.06,.22,.785)
export('fireside')

box('Beam',0,0,.49,5.05,.89,.98)
for i in range(16):
    box('Wood',(i-7.5)*.302,-.465,.47,.287,.083,.82)
for j in [0,1]:
    box('Door',0,0,.1+.77*j,5.21,1.08,.14)
    box('GoldTrim',0,-.554,.12+.78*j,5.16,.034,.03)
box('Wood',0,0,1.02,5.35,1.25,.141)
box('Door',0,0,1.105,5.44,1.29,.052)
for x in [-1.94,-.92,.92,1.94]:
    box('GoldTrim',x,-.54,.48,.29,.047,.29,.785)
    box('Burgundy',x,-.57,.48,.194,.047,.194,.785)
for i in range(4):
    bottle(-2.22+.26*i,.15,1.13,.83,['Burgundy','Sage','GoldTrim','Brandy'][i])
candle(-1.03,-.21,1.13,1.22)
candle(2.14,.015,1.13,.91)
for x in (1.24,1.68):
    box('Burgundy',x,0,1.169,.49,.72,.07)
    box('Porcelain',x,0,1.22,.42,.66,.055)
    for j in range(5):box('Brandy',x-.015,.19-j*.079,1.251,.32-.021*j,.02,.009)
pole('GoldTrim',.84,-.166,1.13,.138,.14,.064)
export('counter')

pole('Door',0,0,0,.83,.25,.14)
pole('GoldTrim',0,0,.75,.08,.81,None,12)
pole('Wood',0,0,.83,.101,.88,None,12)
for i in range(3):
    a=2.1*i
    x,y=1.18*cos(a),1.18*sin(a)
    for k in range(3):
        pole('Beam',x+.197*cos(k*2.1),y+.197*sin(k*2.1),0,.44,.06)
    pole('Wood',x,y,.44,.11,.32,None,8)
    pole('Porcelain',x*.49,y*.49,.936,.036,.204,None,10)
    pole('GoldTrim',x*.49,y*.49,.971,.069,.119,None,8)
candle(0,0,.94,1.24)
bottle(.26,.03,.94,1.08,'Sage')
export('oak_table')

for j in range(12):
    a=j*2.4
    x,y=.48*cos(a),.36*sin(a)
    rod('Ginger' if j%2 else 'LampOil',(x,y,.09),(x*.41,y*.5,rng.uniform(.54,1.18)),.155,.021,5)
export('wick')

# Coffer. The lid origin sits at the rear hinge to allow a real 3D pivot.
box('Door',0,0,.09,1.22,.79,.18)
for i in (-1,1):
    box('Burgundy',0,.345*i,.32,1.18,.073,.43)
    box('Brandy',.55*i,0,.32,.098,.63,.43)
    for j in (-1,1):
        box('GoldTrim',.505*i,.385*j,.33,.102,.047,.47)
        for k in (.15,.45):
            box('Porcelain',.505*i,.417*j,k,.048,.035,.049)
for z in (.104,.523):box('GoldTrim',0,0,z,1.23,.8,.07)
box('Coal',0,0,.564,1.058,.634,.033)
for i in range(13):
    pole('GoldTrim',rng.uniform(-.47,.47),rng.uniform(-.26,.26),.58,.031,.092,None,7)
box('Beam',0,-.415,.402,.22,.08,.23,.785)
box('GoldTrim',0,-.472,.405,.17,.052,.17,.785)
box('LampOil',0,-.511,.408,.092,.019,.092,.785)
export('coffer')
for j in range(5):
    a=.31+j*.63
    y=-.4+.39*cos(a)
    z=.35*sin(a)
    box('Burgundy',0,y,z,1.21,.255,.144)
    for s in [-1,1]:
        box('GoldTrim',.51*s,y,z+.022,.121,.252,.162)
        box('Door',.55*s,y,z*.47,.081,.243,z+.052)
box('GoldTrim',0,-.39,.016,1.247,.827,.053)
box('Burgundy',0,-.39,.061,1.10,.66,.062)
box('GoldTrim',0,-.80,.12,.18,.074,.23)
export('chest_lid')
