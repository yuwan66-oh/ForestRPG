"""Generate the folded library, a small playable diorama in an enormous book.
Blender 5.3.1. The four silhouettes shared by the stair puzzles use the same
bounds as the runtime platform collider. No input image is modified.
"""
from pathlib import Path
from math import cos,sin,pi,tau,atan2,hypot
from random import Random
import sys
import bpy
sys.path.insert(0,str(Path(__file__).resolve().parent))
from nine import B,material
from nine_markers import prism as box, emit, mats
from ten import strut, letter, plinth
from ten_flight import stripe,ring

for color in ['Ink','Crystal','Timber','Frost','Brick','Leaf','Rime','Night','Autumn','Pine','Cherry','Ice']:
    mats[color]=material('XArc'+color,B/'seven_art'/('VII'+color+'.png'))
m=mats['Crystal'].node_tree
m.links.new(next(n for n in m.nodes if n.type=='TEX_IMAGE').outputs[0],m.nodes['Principled BSDF'].inputs['Emission Color'])
m.nodes['Principled BSDF'].inputs['Emission Strength'].default_value=.79

def bx(k,x,y,z,w,d,h):
    box(k,(x,y,z),w,d,h)

def spoke(k,x,y,z,r1,r2,a,w,d=.08):
    strut(k,x+cos(a)*r1,z+sin(a)*r1,x+cos(a)*r2,z+sin(a)*r2,y,w,d)

def wheel(k,x,y,z,r,w,d=.09,n=48):
    for i in range(n):
        a,b=tau*i/n,tau*(i+1)/n
        strut(k,x+r*cos(a),z+r*sin(a),x+r*cos(b),z+r*sin(b),y,w,d)

def bookcase():
    rng=Random(711)
    bx('Spruce',0,.19,.03,3.25,.62,6.92)
    bx('Ink',0,-.13,.06,3.13,.19,6.47)
    colors=['Pine','Cream','Sea','Brick','Red','Timber','Night','Leaf','Autumn','Rime']
    for j in range(8):
        z=.41+.76*j
        bx('Timber',0,-.19,z,3.24,.82,.12)
        bx('Gold',0,-.613,z+.077,3.17,.021,.02)
        x=-1.38
        h=.56
        while x<1.26:
            w=rng.uniform(.097,.242)
            if rng.random()<.58:h=rng.uniform(.38,.603)
            y=-.486+rng.uniform(-.045,.067)
            c=rng.choice(colors)
            bx(c,x+w/2,y+.16,z+.123,w-.009,.318,h)
            if rng.random()<.84:
                k=rng.choice(['Gold','Cream','Ink'])
                bx(k,x+w/2,y-.005,z+h-.003,w*.78,.024,.047)
                bx(k,x+w/2,y-.005,z+.195,w*.85,.024,.025)
            x+=w
    for side in [-1,1]:
        for z,h,w,k in [(0,.65,.31,'Spruce'),(.63,.12,.35,'Gold'),(.73,5.68,.22,'Timber'),(6.38,.19,.38,'Gold'),(6.57,.63,.4,'Roof')]:
            bx(k,1.513*side,-.05,z,w,1.,h)
        bx('Gold',1.513*side,-.563,.7,.049,.043,5.68)
    for k,z,h,d in [('Spruce',0,.28,1.25),('Gold',.27,.084,1.17),('Timber',6.46,.24,1.18),('Roof',6.7,.46,1.33),('Gold',7.16,.067,1.14)]:
        bx(k,0,0,z,3.28,d,h)
    emit("ten_case",23)

def floor():
    # Layered page edge on the outside. Top surface is exactly zero.
    for z,k,w,d,h in [(-1.23,'Roof',20.2,15.68,.17),(-1.06,'Timber',20.12,15.61,.21),
                     (-.85,'Cream',19.8,15.18,.55),(-.3,'Gold',20.04,15.46,.075),(-.225,'Timber',20.15,15.6,.183)]:
        bx(k,0,0,z,w,d,h)
    for j in range(4):bx('Gold',0,-7.59,-.76+.13*j,19.84,.04,.022)
    bx('Ink',0,0,-.05,19.93,15.29,.031)
    for i in range(25):
        y=7.2-i*.6
        for j in range(7):
            x=-9.42+j*3.12+(-1.44 if i%2 else .12)
            l=max(-9.74,x-1.54); r=min(9.74,x+1.54)
            bx('Timber' if (j+i)%3 else 'Spruce',(l+r)/2,y,-.021,r-l,.57,.009)
    for w,z,k in [(4.48,-.014,'Ink'),(4.26,-.012,'Gold'),(4.09,-.01,'Red'),(3.91,-.008,'Brick')]:
        bx(k,0,0,z,w,14.73,.0065)
    for s in [-1,1]:
        bx('Gold',s*1.74,0,-.004,.036,14.63,.003)
        for j in range(34):
            y=-7.14+j*.436
            box('Gold',(s*1.87,y,-.004),.109,.109,.004,turn=pi*.25)
        for x in [3.7,7.7]:
            bx('Gold',s*x,0,-.014,.043,14.5,.006)
        for y in [-6.7,-3.,2.9,6.7]:
            bx('Gold',s*5.5,y,-.016,6.5,.069,.008)
            for x in [3.7,7.7]:box("Gold",(s*x,y,-.012),.3,.3,.005,turn=pi*.25)
        for k,y,h,w in [('Roof',-7.23,.24,.61),('Gold',-7.19,.083,.69)]:
            bx(k,s*5.86,y,-.02,7.42,w,h)
        for j in range(9):
            x=s*(2.28+.897*j)
            box('Spruce',(x,-7.23,.24),.16,.16,.59)
            box('Gold',(x,-7.23,.82),.231,.231,.091)
        bx("Timber",s*5.87,-7.23,.77,7.29,.18,.109)
        box("Amber",(2.28*s,-7.23,.92),.143,.143,.278,.23,8)
    bx('Gold',0,-7.26,-.01,4.3,.13,.021)
    for j in range(6):
        y=-7.03+j*.091
        bx("Amber",0,y,-.004,.26+j*.147,.072,.006)
    for rad,w,k,z in [(2.81,.10,'Gold',-.002),(2.65,.036,'Amber',-.002),(2.13,.161,'Gold',-.003),(1.91,.036,'Gold',-.003)]:
        ring(k,rad,w,z)
    box('Ink',(0,0,-.001),4.13,4.13,.009,n=32)
    for i in range(12):
        a=i*tau/12
        for sign in [-1,1]:
            b=a+sign*.25
            stripe('Gold',(.47*cos(b),.47*sin(b)),(1.82*cos(a),1.82*sin(a)),.067,.009)
        box('Amber',(2.4*cos(a),2.4*sin(a),.0),.14,.14,.01,turn=a+pi/4)
    ring('Gold',1.16,.064,.009,24)
    box("Crystal",(0,0,.007),.67,.67,.009,n=8)
    emit("ten_folio",0)

def rosette():
    bx('Ink',0,.28,.05,6.63,.43,9.58)
    bx('Night',0,-.02,.16,6.31,.18,8.57)
    z=4.92
    for x in [-3.11,3.11]:
        for k,y,w,d in [('Spruce',-.07,.51,.84),('Gold',-.46,.21,.1),('Amber',-.51,.054,.12)]:
            bx(k,x,y,.06,w,d,8.21)
        for v in [.59,1.4,4.92,8.21]:
            bx('Gold',x,-.04,v,.65,1.05,.14)
    wheel("Gold",0,-.15,z,3.,.24,.17)
    wheel("Spruce",0,-.32,z,2.51,.31,.19)
    wheel("Crystal",0,-.27,z,2.71,.092,.1,64)
    wheel("Amber",0,-.16,z,1.17,.045,.069)
    for i in range(24):
        a=tau*i/24
        spoke('Gold',0,-.27,z,2.39,3.,a,.12 if not i%2 else .072)
        spoke('Crystal' if i%2 else 'Sea',0,-.16,z,.26,2.56,a,.134)
        for s in [-1,1]:
            b=a+tau/48*s
            for h1,h2 in [(1.2,1.98),(2.44,1.98)]:
                strut('Ice' if i%2 else 'Gold',h1*cos(a),z+h1*sin(a),h2*cos(b),z+h2*sin(b),-.206,.054,.068)
        for r,k in [(.71,'Amber'),(2.77,'Gold')]:
            spoke(k,0,-.35,z,r-.071,r+.071,a,.12)
    for s in [-1,1]:
        for i in range(5):
            x=s*(2.79-i*.495)
            h=2.3-i*.22
            bx("Roof",x,-.19,0,.46,.462,h)
            bx("Gold",x,-.21,h,.46,.58,.055)
            bx("Amber",x,-.47,h-.52,.071,.06,.42)
        bx("Timber",s*1.67,-.23,8.32,3.31,.42,.18)
        for i in range(5):
            x=s*(.351+i*.597)
            bx("Roof",x,-.19,8.51,.593,.45,1.-.136*i)
    emit('ten_rose',28)
    for i in range(18):
        a=tau*i/18
        spoke('Gold',0,0,0,1.30,1.56,a,.12)
        if i%3==0:
            spoke('Gold',0,-.02,0,.16,1.36,a,.095)
            wheel('Gold',.87*cos(a),-.06,.87*sin(a),.294,.061,.079,16)
            spoke("Amber",0,-.074,0,.819,.937,a,.15)
    for r,w,k in [(1.36,.139,'Timber'),(1.29,.071,'Gold'),(1.197,.027,'Amber'),(.43,.127,'Gold')]:
        wheel(k,0,0,0,r,w,.119)
    for i in range(8):
        a=tau*i/8
        spoke('Amber',0,-.13,0,.0,.331 if i%2 else .577,a,.086)
    emit('ten_iris',32)

def tome():
    # Height is relative to the top of the cover for exact jump landings.
    for k,z,w,d,h in [('Ink',-.52,2.15,1.84,.11),('Cream',-.412,2.042,1.73,.294),
                       ('Red',-.127,2.16,1.84,.11),('Gold',-.02,2.05,1.72,.006),
                       ('Brick',-.015,1.96,1.6,.009)]:
        bx(k,0,0,z,w,d,h)
    bx("Red",0,-.88,-.476,2.14,.14,.43)
    for x in [-.87,-.71,.71,.87]:bx("Gold",x,-.922,-.51,.073,.085,.49)
    bx('Gold',0,-.935,-.343,.61,.045,.17)
    bx('Ink',0,-.961,-.323,.51,.021,.124)
    for s in [-1,1]:
        for k in [-1,1]:
            bx("Gold",s*.942,k*.731,-.021,.22,.286,.027)
    for w,k,z in [(.88,'Gold',-.005),(.7,'Ink',-.003),(.36,'Amber',-.001)]:
        box(k,(0,0,z),w,w,.002,turn=pi/4)
    emit('ten_tome',37)

def open_book():
    for sign in [-1,1]:
        for k,h,w,d in [('Roof',.008,.839,1.091),('Cream',.063,.785,1.016),('Gold',.092,.775,1.)]:
            box(k,(sign*.409,0,h+.14),w,d,.054,tilt=-sign*.306)
        box("Cream",(sign*.394,0,.249),.739,.97,.062,tilt=-sign*.306)
        for i in range(5):
            # Tilt ink along the parallel plane of the page without skewing UVs.
            # Each stroke is carried by an independent narrow prism.
            box("Brick",(.39*sign,.222-i*.12,.291),.471 if i!=4 else .235,.032,.017,tilt=-sign*.306)
    bx("Red",0,-.098,.174,.084,1.194,.038)
    box("Amber",(0,0,.37),.145,.145,.164,.12,6)
    emit('ten_leaf',40)

def passage():
    plinth(0,0,1.87)
    for k,x,z,w,d,h in [('Timber',0,.48,1.13,1.,.386),('Gold',0,.87,1.29,1.12,.057),
                        ('Spruce',0,.92,1.86,1.23,.14),('Gold',0,1.05,1.93,1.27,.046)]:
        bx(k,x,0,z,w,d,h)
    letter(0,-.539,.49,.78)
    for side in [-1,1]:
        x=.86*side
        for k,z,w,h in [('Gold',1.1,.141,1.42),('Roof',2.54,.253,.22),('Amber',2.73,.15,.36)]:
            box(k,(x,.415,z),w,w,h,.83,8)
        strut('Gold',x,2.47,.0,3.19,.42,.123,.139)
        strut('Sea',x,2.32,.0,3.04,.42,.097,.114)
        for j in range(4):
            strut('Gold',x,1.16+j*.19,x+side*(.263+j*.117),1.71+j*.19,.477,.134,.1)
    wheel('Gold',0,.44,2.011,.699,.077)
    wheel('Amber',0,.42,2.011,.62,.041)
    for n in range(8):spoke("Gold",0,.416,2.011,.59,.764,n*pi/4,.061)
    box("Crystal",(0,.42,2.93),.167,.167,.561,.12,6)
    emit("ten_doorway",44)

if __name__=='__main__':
    floor()
    bookcase()
    rosette()
    tome()
    open_book()
    passage()
    bpy.ops.wm.save_as_mainfile(filepath=str(B/'ten_archive.blend'),compress=True,relative_remap=True)
