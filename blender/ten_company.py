"""Folding bandstand, sheet-music rest and the note caught in the lantern.
All geometry uses the original matte pixel swatches. Blender 5.3.1.
"""
from pathlib import Path
from math import pi, sin, cos, tau
import sys
import bpy

sys.path.insert(0,str(Path(__file__).resolve().parent))
from nine import B
from nine_markers import prism, emit, lantern
from ten import strut
from ten_archive import bx, wheel


def score():
    for name,z,w,h,ratio in [('Schist',-.014,.84,.19,.88),('Gold',.176,.73,.058,.9),
                             ('Spruce',.234,.53,.18,.56),('Timber',.414,.23,.69,.93),
                             ('Gold',1.104,.27,.065,1),('Timber',1.169,.24,.108,2.1)]:
        prism(name,(0,0,z),w,w,h,ratio,8)
    bx('Timber',0,0,1.24,1.46,.22,.84)
    bx('Gold',0,-.103,1.22,1.54,.18,.073)
    for side in [-1,1]:
        x=side*.344
        bx('Cream',x,-.14,1.31,.652,.083,.704)
        for k in range(5):
            bx('Timber',x,-.194,1.55+k*.063,.49,.026,.012)
            a=x+side*(k-2)*.098
            z=1.55+(abs(2-k)+k%2)*.067
            bx('Ink',a,-.198,z,.065,.043,.053)
            bx('Ink',a+.024,-.2,z,.018,.037,.129)
        bx("Red",x+.158,-.211,1.278,.094,.06,.163)
    bx("Gold",0,-.201,1.32,.039,.052,.69)
    emit('ten_score',-3)
    # Stems and a pair of illuminated eighth notes
    for x,z in [(-.19,-.14),(.19,-.09)]:
        prism("Amber",(x,0,z),.25,.14,.18,1.,8)
        bx("Gold",x+.092,0,z+.068,.059,.082,.4)
    strut("Amber",-.1,.314,.31,.368,0,.111,.079)
    emit('ten_note',0)


def stage():
    # A deployable deck over the grass, only present during the concert.
    for j in range(14):
        z=.079 if j%2==0 else .083
        bx('Timber',0,(j-6.5)*.32,0,9.39-abs(j-6.5)*.16,.311,z)
    bx('Sea',0,0,.086,8.31,3.89,.019)
    for side in [-1,1]:
        bx("Gold",0,side*1.91,.106,8.31,.071,.016)
        bx('Amber',0,side*1.79,.106,8.25,.028,.018)
        bx('Gold',side*4.12,0,.106,.06,3.88,.015)
        for i in range(12):
            x=side*(.17+i*.343)
            bx('Red' if i%2 else 'Roof',x,-2.139,.089,.19,.26,.044)
        for j in range(3):
            x=side*(4.48-.38*j)
            y=1.9-.31*j
            h=3.86-.37*j
            prism("Timber",(x,y,.0),.135,.143,h,n=6)
            prism("Gold",(x,y,h),.232,.239,.136,.77,6)
            prism("Amber",(x,y,h+.136),.209,.214,.38,.43,6)
            bx('Gold',x,y,h-.6,.184,.192,.133)
            for k in range(3):
                bx('Cherry' if j==1 else 'Red',x+side*(.192+.14*k),y,h-1.112+k*.08,.23,.079,.84-.14*k)
        lantern(side*4.14,.102,1.03)
        for j in range(2):
            x=side*(4.1-.39*j)
            bx("Timber",x,-1.65,.099,.17,.19,.64-.18*j)
            prism("Amber",(x,-1.65,.739-.18*j),.23,.22,.29,1,6)
            prism("Roof",(x,-1.65,1.03-.18*j),.34,.34,.16,.24,8)
    # Two scalloped strings with alternating paper lanterns and folded pennants.
    for j in range(16):
        x=(j-8)*.551
        z=4.0-.84*abs(sin(j*pi/8))
        top=4.0-.84*abs(sin((j+1)*pi/8))
        strut('Gold',x,z,x+.551,top,1.94,.035,.034)
        if j%2:
            bx('Gold',x,1.94,z-.202,.044,.041,.2)
            prism('Amber',(x,1.94,z-.54),.242,.248,.36,.94,8)
            for y in (z-.566,z-.22):prism('Cherry',(x,1.94,y),.27,.272,.074,.91,8)
            bx('Cherry',x,1.94,z-.746,.06,.055,.204)
        elif j not in [0,8]:
            prism('Red' if j%4 else 'Ice',(x,1.935,z-.51),.032,.005,.45,8.)
    wheel('Gold',0,1.97,3.42,.62,.079)
    wheel('Amber',0,1.95,3.42,.529,.037)
    for i in range(8):
        a=tau*i/8
        strut('Amber',.37*cos(a),3.42+.37*sin(a),.15*cos(a),3.42+.15*sin(a),1.92,.085,.057)
    bx('Crystal',0,1.9,3.32,.235,.083,.235)
    emit('ten_bandstand',6.1)


if __name__=='__main__':
    score()
    stage()
    bpy.ops.wm.save_as_mainfile(filepath=str(B/"ten_company.blend"),compress=True,relative_remap=True)
