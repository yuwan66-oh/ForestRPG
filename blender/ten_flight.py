"""A brass sky compass inlaid in a midnight cedar deck, authored in metres."""
from pathlib import Path
from math import cos,sin,pi,tau,atan2,hypot
import bpy
import sys

sys.path.insert(0,str(Path(__file__).resolve().parent))
from nine import B, material
from nine_markers import mats, prism, emit

def stripe(name,a,b,r,h):
    x,y=a; dx,dy=b[0]-x,b[1]-y
    prism(name,(x+dx*.5,y+dy*.5,h),hypot(dx,dy),r,.004,turn=atan2(dy,dx))

def ring(name,r,width,z,n=64):
    for i in range(n):
        a,b=tau*i/n,tau*(i+1)/n
        stripe(name,(r*cos(a),r*sin(a)),(r*cos(b),r*sin(b)),width,z)

def deck():
    for k in ["Ink","Slate","Night","Timber","Crystal"]:
        mats[k]=material("X"+k,B/"seven_art"/("VII"+k+".png"))
    for tint,z,radius,height,ratio in [
        ("Ink",-2.59,6.69,1.9,1.28),("Gold",-.695,8.62,.118,1.02),
        ("Spruce",-.58,8.75,.44,1.02),("Gold",-.14,8.92,.072,1.),
        ("Slate",-.071,8.85,.049,1.),("Ink",-.022,7.54,.017,1.)]:
        prism(tint,(0,0,z),radius*2,radius*2,height,ratio,48)
    for i,r in enumerate([1.34,3.76,6.14,7.44,8.59]):
        ring("Gold",r,.092 if i%2==0 else .043,-.003 if i<4 else -.021)
        ring("Sea" if i%2==0 else "Gold",r-.21,.043,-.002 if i<4 else -.02)
    for i in range(64):
        a=tau*i/64
        x,y=6.9*cos(a),6.9*sin(a)
        k="Gold" if i%4 else "Amber"
        prism(k,(x,y,-.004),.55 if i%4==0 else .29,.077,.009,turn=a)
        if i%4==0:
            prism("Gold",(7.97*cos(a),7.97*sin(a),-.019),.38,.38,.009,turn=a+pi/4)
        if i%8==0:
            end=5.4 if i%16==0 else 3.16
            for side in [-1,1]:
                b=a+side*.31
                stripe("Gold",(1.38*cos(b),1.38*sin(b)),(end*cos(a),end*sin(a)),.074,.003)
            prism("Sea",(end*cos(a),end*sin(a),.008),.19,.19,.004,turn=a+pi*.25)
    prism("Sea",(0,0,0),1.71,1.71,.005,n=8)
    prism("Gold",(0,0,.006),1.18,1.18,.005,n=4,turn=pi/4)
    prism("Ink",(0,0,.012),.96,.96,.005,n=4,turn=pi/4)
    emit("ten_compass",0)
    bpy.ops.wm.save_as_mainfile(filepath=str(B/"ten_compass.blend"),compress=True,relative_remap=True)

if __name__=="__main__":
    deck()
