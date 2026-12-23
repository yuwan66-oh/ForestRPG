"""Create the original stone and brass mosaic used by arena.py."""
from math import cos, sin, tau
from pathlib import Path
from random import Random

import numpy as np
from PIL import Image, ImageDraw

B = Path(__file__).resolve().parent / 'textures'
B.mkdir(exist_ok=True)
rng = Random(4021)
R = 384
image = Image.new("RGB",(2*R,2*R),'#24343f')
d = ImageDraw.Draw(image)


def polar(r,a):
    return (round(R+r*cos(a)),round(R+r*sin(a)))


def circle(r,c,w=1):
    d.ellipse((R-r,R-r,R+r,R+r),outline=c,width=w)


def tint(rgb,delta):
    return tuple(max(0,min(255,x+delta)) for x in rgb)


def ring(inner,outer,count,angle,color):
    for i in range(count):
        a = (i+angle)*tau/count
        b = a + tau/count
        steps = max(3,150//count)
        pts = [polar(inner+1,j) for j in np.linspace(a,b,steps)]
        pts += [polar(outer-1,j) for j in np.linspace(b,a,steps)]
        c = tint(color,rng.randrange(-16,15))
        d.polygon(pts,c,outline='#313f47')
        d.line([polar(inner+2,j) for j in np.linspace(a+.005,b-.005,steps)],tint(c,36))
        d.line([polar(outer-2,j) for j in np.linspace(a+.005,b-.005,steps)],tint(c,-25))
        if rng.random() < .28:
            r = rng.randint(inner+3,outer-2)
            px = polar(r,a)
            for j in range(rng.randrange(3,7)):
                a += rng.uniform(.003,.024)
                r += rng.randint(-7,7)
                end = polar(r,a)
                d.line([px,end],tint(c,-44))
                px=end


slate = (122,132,137)
for i,(a,b,n) in enumerate([(1,34,8),(34,75,12),(75,108,18),(108,150,24),(150,187,30),
                             (187,225,35),(225,262,40),(262,292,44),(292,324,48),(324,369,56),(369,384,64)]):
    ring(a,b,n,(i%2)*.5,slate if i not in [2,7,10] else (67,89,94))
for i in range(17000):
    x,y=rng.randrange(768),rng.randrange(768)
    d.line((x,y,x+rng.randrange(1,6),y),tint(image.getpixel((x,y)),rng.randint(-15,12)))
gold='#cead72'
ink='#3a4b52'
light='#b6eedb'
for radius in [32,37,72,78,105,110,258,264,289,295,365,371]:
    circle(radius,ink,4)
    circle(radius-1,gold,2)
for i in range(56):
    a = i*tau/56
    d.polygon([polar(r,a+t) for r,t in [(267,0),(277,.04),(286,0),(277,-.04)]],outline=gold,width=2)
    d.ellipse([v+k for k in [-2,2] for v in polar(277,a)],fill=light)
for i in range(16):
    a=i*tau/16
    d.line([polar(110,a),polar(259,a)],ink,3)
    d.line([polar(110,a),polar(259,a)],'#c2aa79',1)
    if i%2==0:
        for side in [-1,1]:
            d.line([polar(138,a),polar(160,a+.1*side),polar(193,a+.1*side),polar(216,a)],gold,2)
            for r in (185,213):
                d.line([polar(r,a),polar(r+13,a+side*.045)],gold,2)
        d.polygon([polar(111,a),polar(172,a+.05),polar(210,a),polar(172,a-.05)],ink,outline=gold,width=2)
    d.polygon([polar(42,a),polar(90,a+.11),polar(125,a),polar(90,a-.11)],ink,outline=gold,width=2)
    d.polygon([polar(78,a),polar(90,a+.05),polar(106,a),polar(90,a-.05)],light)
for i in range(8):
    a=i*tau/8
    d.polygon([polar(4,a),polar(19,a-.25),polar(34,a),polar(19,a+.25)],'#408982',outline=light)
# Lichen encroaches over the cracked rim, leaving the emblem legible.
for i in range(145):
    a=rng.random()*tau
    rad=rng.randint(318,379) if i%5 else rng.randint(128,362)
    x,y=polar(rad,a)
    for j in range(rng.randint(9,65)):
        xx,yy=x+round(rng.gauss(0,10)),y+round(rng.gauss(0,7))
        w=rng.randrange(1,5)
        d.rectangle((xx-w,yy-w,xx+w,yy+w),rng.choice(['#36574a','#607646','#759344','#468066','#384c43']))
        if j%6==0:d.line((xx-w,yy-w,xx+w,yy-w),'#a8bd69')
image.save(B/'Sigil.png')
