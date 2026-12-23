import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from parts_io import *
paint('Glen')
for a,b,h in [(-48,3,0),(3,9,-.18),(9,48,0)]:
    mesh([(-48,-b,h),(48,-b,h),(48,-a,h),(-48,-a,h)],[(0,1,2,3)],'Glen')
    uvs[-4:]=[(0,.5-b/96),(1,.5-b/96),(1,.5-a/96),(0,.5-a/96)]
for y in [-3,-9]:box('Stone',0,y,-.15,96,.18,.3)
export('glen')
for name,c in [('Rune','168679 65fff1'),('Ember','e54813 ff7224'),('Gold','f59d25 ffe270'),('Moss','384131 698337')]:
    material(name,c)
    if name!='Moss':
        p=mats[name].node_tree.nodes.get('Principled BSDF')
        mats[name].node_tree.links.new(p.inputs['Base Color'].links[0].from_socket,p.inputs['Emission Color'])
        p.inputs['Emission Strength'].default_value=2
for j in range(18):
    y=(j-8.5)*.38
    box('Wood' if j%3 else 'Door',0,y,-.074,3.22+rng.random()*.12,.368,.15)
    for x in [-1.13,1.13]:pole('Beam',x,y,0,.012,.046)
for x in [-1.48,1.48]:
    box('Beam',x,0,-.17,.27,6.94,.25)
    for j in range(-2,3):
        y=j*1.65
        pole('Door',x,y,-.37,1.48,.134)
        for z in [.72,.79,1.08]:pole('Wood',x,y,z,.045,.16)
    for z in [.41,.9]:box('Beam',x,0,z,.14,6.74,.13)
export('footbridge')
rod('Beam',(-1.65,0,.33),(1.65,0,.33),.36,.29)
rod('Wood',(-1.67,0,.33),(-1.65,0,.33),.3)
rod('Beam',(.3,0,.44),(.72,.24,1.03),.14,.08)
for j in range(8):box('Moss',rng.uniform(-1,1),0,.66,.45,.4,.13)
export('log')
pole('Stone',0,0,-.1,.77,.84,.52,7)
pole('Moss',0,0,.66,.15,.55,.4,7)
export('boulder')
for j in range(3):
    x,y,h=[(0,0,.52),(.32,.2,.3),(-.28,-.14,.24)][j]
    pole('Stone',x,y,0,h,.08,.045)
    pole('Rune',x,y,h,h*.33,h*.56,h*.25)
    pole('Rune',x,y,h*1.33,h*.09,h*.25,.02)
export('caps')
for i in range(12):
    a=i*pi/6
    pole('Stone',.84*cos(a),.84*sin(a),0,.28,.24,.18)
    if i%2==0:rod('Beam',(.65*cos(a),.65*sin(a),.1),(-.18*cos(a),-.18*sin(a),.67),.13)
export('hearth')
for i in range(10):
    a=i*2.4
    r=.36 if i<7 else .16
    rod('Ember' if i%3 else 'Gold',(r*cos(a),r*sin(a),.21),(.17*cos(a),.17*sin(a),rng.uniform(.84,1.53)),.216,.03,5)
export('flame')
for side in [-1,1]:
    x=side*2.18
    for j in range(6):
        box('Stone',x,0,.29+j*.58,1.04,1.33,.565)
        if j%2==1:box('Rune',x,-.68,.29+j*.58,.21,.04,.21,.785)
    for z in [.25,3.38]:
        box('Stone',x,0,z,1.47,1.64,.49)
        box('Moss',x,0,z+.26,1.48,1.66,.08)
    for i in range(3):
        pole('Stone',side*(3.55+i),0,0,2.9-.77*i,.66,.57,7)
for i in range(15):
    a=(i+.5)*pi/15
    box('Stone',2.18*cos(a),0,3.51+2.18*sin(a),.99,1.29,.444,-a)
    box('Moss',2.71*cos(a),0,3.51+2.71*sin(a),.11,1.38,.58,-a)
    box('Rune',2.18*cos(a),-.666,3.51+2.18*sin(a),.13,.05,.24,-a)
box('Beam',0,-.72,5.75,.95,.25,.95,.785)
box('Rune',0,-.87,5.75,.64,.12,.64,.785)
box('Stone',0,-.96,5.75,.36,.08,.36,.785)
export('relic')
material('Canvas','89422a e3a153')
for s in [-1,1]:
    box('Canvas',.68*s,0,1,2.46,2.86,.09,.975*s)
    for y in [-1.48,1.48]:
        rod('Door',(s*1.47,y,0),(-s*.17,y,2.28),.068)
    for d in range(4):
        box('Canvas',s*(1.02-.23*d),-1.39,.253+.45*d,.47,.07,.49)
rod('Beam',(0,-1.69,2.09),(0,1.69,2.09),.077)
box('Bloom',0,-.68,.032,1.56,2,.05)
box('Wood',0,.3,.15,1.12,.4,.22)
export('tent')

