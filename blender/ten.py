"""Modular scenery for the seventh letter. Blender 5.3.1, origin at floor
(or at the deck for an airborne platform). One export per marked selection.
"""
from pathlib import Path
from math import pi, cos, sin, tau, hypot
import bpy
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from nine_markers import prism, emit, lantern, B


def strut(t, x, z, a, b, y=-.02, thickness=.059, depth=.06):
    from math import atan2
    prism(t, (x,y,z), thickness, depth, hypot(a-x,b-z), tilt=atan2(a-x,b-z))


def letter(x=0., y=0., z=0., s=1.):
    prism("Cream", (x,y,z), s*.67, s*.085, s*.44)
    for sign in [-1,1]:
        strut("Gold",x+sign*.336*s,z+.4*s,x,z+.18*s,y-.055*s,s*.032,s*.032)
        strut("Gold",x+sign*.336*s,z+.02*s,x+sign*.086*s,z+.21*s,y-.055*s,s*.024,s*.02)
    prism("Red", (x-.083*s,y-.082*s,z+.137*s), .11*s,.042*s,.11*s, tilt=pi/4)
    prism("Amber",(x,y-.116*s,z+.178*s),.048*s,.024*s,.057*s)


def postbox():
    for k,z,w,h,r,n in [
        ("Schist",-.07,.89,.19,.94,8), ("Gold",.12,.74,.058,1,8),
        ("Red",.18,.61,.41,1,8), ("Gold",.58,.73,.09,1,8),
        ("Red",.67,.83,.82,1,8), ("Gold",1.48,1.03,.072,1,8),
        ("Roof",1.55,1.08,.27,.26,8), ("Amber",1.82,.18,.16,.79,8),
        ("Gold",1.98,.16,.11,.34,8)]:
        prism(k,(0,0,z),w,w,h,r,n)
    prism("Spruce",(0,-.418,1.29),.52,.08,.112)
    prism("Gold",(0,-.463,1.393),.59,.115,.037)
    letter(0,-.424,.803,.85)
    for s in [-1,1]:
        for i in range(3):
            strut("Cream",s*.33,1.23-i*.118,s*(.84-.102*i),1.56-i*.15,-.06,.116,.2)
    emit('ten_post',0)
    letter(0,0,.04,1.22)
    emit("ten_letter",2)
    for side in [-1,1]:
        for i in range(5):
            height=.18+.125*i
            strut("Cream",side*(.25-i*.05),height*.1,side*(.43+i*.116),height,.01,.088,.094)
    letter(0,-.05,-.098,.55)
    emit("ten_crane",4)


def plinth(x,y,w):
    for t,z,r,s,h in [('Schist',-.19,1,.89,.42),('Gold',.23,.94,1,.055),
                      ('Schist',.285,.88,.82,.085),('Roof',.37,.88,.94,.11)]:
        prism(t,(x,y,z),w*r,w*r,h,s,8)


def grove():
    # Bronze bells with three different profiles, a narrow clapper and a jade tassel.
    for s in [-1,1]:
        plinth(s*2.52,0,1.1)
        prism("Spruce",(s*2.52,0,.48),.39,.43,2.73,.81,8)
        for z in [.47,.86,2.29,2.62,3.03]:
            prism("Gold",(s*2.52,0,z),.49,.49,.079,.95,8)
        strut("Red",2.52*s,1.99,1.66*s,2.74,0,.17,.26)
        prism("Spruce",(s*2.52,0,3.12),.23,.23,.56,.35,8)
        prism("Amber",(s*2.52,0,3.66),.17,.17,.28,.06,8)
        for j in range(3):
            strut("Gold",s*(2.38+.18*j),2.93+.146*j,s*(3.42-.12*j),3.44+.11*j,.04,.082,.1)
    prism("Red",(0,0,2.67),6.07,.32,.31)
    prism("Roof",(0,0,2.96),6.48,.89,.17,.94)
    prism("Gold",(0,0,3.12),4.73,.4,.072)
    strut("Gold",-.51,3.18,0,3.68,-.21,.12,.09)
    strut("Gold",.51,3.18,0,3.68,-.21,.12,.09)
    for i in range(7):
        prism("Gold",(i*.64-1.92,0,2.45),.043,.043,.22)
        prism("Sea",(i*.64-1.92,0,2.32),.13,.13,.16,.44,8)
    emit("ten_grove",9)
    for t,z,w,h,r in [('Gold',.17,.32,.11,.58),('Amber',.27,.128,.42,1),
                       ('Gold',.68,.78,.12,.86),('Roof',.8,.66,.45,.83),
                       ('Gold',1.25,.58,.09,1),('Sea',1.34,.55,.16,.35),
                       ('Amber',1.5,.137,.146,.72),('Gold',1.64,.045,.32,1)]:
        prism(t,(0,0,z),w,w,h,r,10)
    for i in range(8):
        a=i*tau/8
        prism("Amber",(.307*cos(a),.307*sin(a),.912),.064,.062,.218,.74,4)
    emit("ten_bell",14)


def skiff():
    # The gangway face is flat; the gunwales sit below foot height.
    for key,z,w,d,h,r in [("Gold",-.70,1.11,.76,.085,1.16),
                          ("Spruce",-.62,1.33,.88,.42,1.51),("Red",-.23,2.01,1.36,.11,1.06),
                          ("Gold",-.13,2.19,1.55,.06,1),("Spruce",-.07,2.09,1.46,.07,1)]:
        prism(key,(0,0,z),w,d,h,r)
    for i in range(7):
        prism("Cream",(i*.297-.891,0,-.059),.269,1.38,.063)
    for s in [-1,1]:
        for j in range(4):
            strut("Gold" if j==0 else "Cream",s*.86,-.37,s*(1.76-j*.125),.08-j*.14,-.03,.078,.42-j*.046)
        prism("Amber",(s*.82,-.78,-.25),.14,.082,.21)
    for j in range(3):
        prism("Amber",(j*.23-.23,-.775,-.237),.095,.053,.13)
    emit("ten_sled",16)
    plinth(0,0,1.38)
    prism("Red",(0,0,.47),.46,.46,.66,.82,8)
    prism("Gold",(0,0,1.12),.56,.56,.063,1,8)
    lantern(0,1.18,.82)
    for side in [-1,1]:
        for j in range(4):
            strut("Gold" if j==0 else "Cream",side*.16,.65+.11*j,side*(.64+.105*j),.89+.197*j,-.02,.101,.1)
    emit("ten_moor",19)
    for j in range(-6,7):
        h=.71-abs(j)*.095
        prism("Sea" if abs(j) in (5,6) else ("Amber" if abs(j)==3 else "Red"),
              (j*.067,0,.11-h),.069,.05,h*1.73)
    for s in [-1,1]:
        strut("Gold",0,-.52,s*.08,-.87,-.01,.026,.032)
        strut("Red",s*.08,-.87,s*.13,-1.04,-.04,.074,.061)
    prism("Gold",(0,-.025,-.58),.027,.059,1.19)
    prism("Gold",(0,-.023,.086),.91,.051,.033)
    emit("ten_kite",21)


def moon():
    # Concentric optical instrument over a shallow stone basin.
    plinth(0,0,2.26)
    prism('Sea',(0,0,.479),1.76,1.76,.036,1,12)
    for ring,r in enumerate([1.01,1.26]):
        n=24
        for j in range(n):
            a,b=j*tau/n,(j+1)*tau/n
            if ring==1 and (j%3==2 or j in [15,18,19]):continue
            strut('Gold' if ring==0 else 'Sea',cos(a)*r,1.71+sin(a)*r,cos(b)*r,1.71+sin(b)*r,
                  0,.10,.15 if ring==0 else .10)
    for j in range(8):
        x=cos(j*pi/4)
        z=sin(j*pi/4)
        strut("Amber",x*.82,1.71+z*.82,x*1.14,1.71+z*1.14,-.11,.064,.11)
    prism("Gold",(0,0,.5),.65,.62,.48,.5,8)
    prism("Sea",(0,0,.98),.21,.18,.69,2.29,8)
    prism("Amber",(0,0,1.67),.50,.44,.72,.078,8)
    emit("ten_mirror",24)
    plinth(0,0,1.12)
    for name,z,w,h,r in [("Schist",.48,.81,.71,.60),("Gold",1.18,.57,.11,.90),
                         ("Sea",1.29,.49,1.22,.55),("Gold",2.51,.43,.1,.91),("Amber",2.61,.36,.64,.05)]:
        prism(name,(0,0,z),w,w,h,r,6)
    for k in range(3):
        prism("Amber",(0,-.381+k*.033,.61+.171*k),.056,.095,.14)
    emit("ten_spire",27)
    plinth(0,0,1.72)
    prism("Spruce",(0,0,.48),.77,.77,.31,.83,8)
    lantern(0,.78,1.7)
    for side in [-1,1]:
        for i in range(6):
            x=side*(.37+.17*i)
            z=.57+i*.085
            strut("Sea",x,z,x*1.6,z+1.30+.109*i,.04,.165,.13)
            strut("Gold",x*1.59,z+1.25+.109*i,x*1.67,z+1.52+.109*i,.04,.12,.14)
    emit("ten_beacon",30)


if __name__=="__main__":
    postbox()
    grove()
    skiff()
    moon()
    bpy.ops.wm.save_as_mainfile(filepath=str(B/"ten.blend"),compress=True,relative_remap=True)
