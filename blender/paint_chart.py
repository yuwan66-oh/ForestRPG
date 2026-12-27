"""Illustrate the exact navigation grid. Run with CPython, not bpy."""
import math
import random
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

from continent import cell, CENTRES, EXTENT, ROADS

OUT = Path(__file__).resolve().parents[1] / 'assets/ui/nine/mainland.png'
# Matches cartography.gd. Leave a little bleed outside the navigable envelope.
W, H = 792, 478
rng = random.Random(905)
dice = rng.randint
ink, cream, honey = '#233636', '#fff0c3', '#f9c25d'


def xy(x, z):
    return round((x+56)*W/288), round((z+123)*H/236)


def colors(h):
    return [int(h[i:i+2], 16) for i in (0, 2, 4)]


PIGMENTS = {
    'Main': ('346653', '63914d', 'a0b95c', 'd0cd79'),
    'ForestTrail': ('13384a', '276868', '44877d', '72ab85'),
    'Windward': ('806239', 'b28838', 'd5af56', 'e9cb79'),
    'Harbor': ('8d492e', 'ac6333', 'd79447', 'f3be62'),
    'Tidevault': ('383052', '474267', '675885', '91859f'),
    'Ridge': ('445f78', '6d92a4', 'aacaD7', 'e3eccf')
}
types = ['Sea', 'Earth', 'Bed', 'Ice']
base = np.array([[types.index(cell(x, z)) for x in range(-56, 232)] for z in range(-123, 113)], dtype='uint8')
base = np.array(Image.fromarray(base).resize((W,H), Image.Resampling.NEAREST))
v, u = np.mgrid[:H,:W]
x = u*288/W-56
z = v*236/H-123
sine, cos = np.sin, np.cos
noise = np.random.default_rng(9026).uniform(-1., 1., u.shape)
s = sine(x*.18+z*.11)+sine(z*.28+cos(x*.09))+cos(.35*x+.5*z)
shading = 2 + s*.34+noise*.35+.28*cos(z*.08-x*.06)
cols, factors = [], []
for i, name in enumerate(CENTRES):
    ox, _, oz = CENTRES[name]
    w, d = EXTENT[name]
    a, b = abs(ox-x)-w, abs(oz-z)-d
    dist = np.hypot(a.clip(0),b.clip(0))+np.maximum(a,b).clip(max=0)
    factors.append(dist+2.25*sine(.21*x+i)+1.55*cos(z*.31-i)+noise*.85)
    cols.append([colors(k) for k in PIGMENTS[name]])
regions = np.argmin(factors, axis=0)
tint = np.clip(np.rint(shading), 1, 3).astype(int)
pal = np.array(cols)
pixels = pal[regions, tint]
water = base==0
coast = Image.fromarray((~water).astype('uint8')*255)
pixels[water] = np.array([colors(h) for h in ('0c2735','102d3c','12323d','173845')])[np.clip(np.floor(1.52+cos(z*.073-x*.043)*.66+noise*.47+s*.2).astype(int),0,3)][water]
pixels[base==2] = colors('246271')
pixels[base==3] = colors('75c3cf')
edge = coast.filter(ImageFilter.MinFilter(3))
pixels[(base==1) & (np.array(edge)==0)] = colors('f2d38a')
for k, color in ((25,'1c4050'),(15,'235462'),(9,'2e7575'),(5,'63aa94'),(3,'203737')):
    coast_band = np.array(coast.filter(ImageFilter.MaxFilter(k)))>0
    pixels[water & coast_band] = colors(color)
art = Image.fromarray(pixels.astype('uint8'))
pen = ImageDraw.Draw(art)
for i in range(2700):
    a,b = dice(1,W-10), dice(0,H-1)
    if base[b,a] in (0,2,3):
        tone = ('#438888','#2e5765','#417878','#264655','#235260') if base[b,a]==0 else ('#508c96','#aacabb','#6eb0a7')
        pen.line((a,b,a+dice(1,7),b),rng.choice(tone))
        if i%9==0:pen.line((a+3,b+2,a+5,b+2),tone[0])
    elif i%4==0:
        pen.point((a,b),'#ffe2a4')
        pen.point((a+2,b-1),'#dac58c')


def path(points, rim, middle, r):
    points = [xy(*pair) for pair in points]
    pen.line(points,rim,r+2,joint='curve')
    pen.line(points,middle,r,joint='curve')


lanes = [
    [(0,43),(1,51),(0,58),(0,67),(-18,67),(-18,89),(-6,92),(18,94),(35,94)],
    [(-41,-4),(-33,-3),(-22,1),(-5,3),(1,3),(11,2),(21,4),(34,3)],
    [(0,-13),(1,-6),(0,-2),(2,1),(0,6),(0,21)],
    [(-28,-50),(-16,-51),(0,-49),(14,-51),(28,-51)],
    [(0,-49),(0,-66),(2,-73),(0,-82)],
    [(0,-72),(11,-73),(29,-75)],
    [(55,4),(71,4),(90,2),(105,4),(116,3),(128,4)],
    [(73,3),(73,-18)],[(61,-22),(67,-19),(73,-18),(84,-19),(98,-28)],
    [(149,5),(165,7),(177,3),(190,5),(204,10),(213,3)],
    [(88,-48),(88,-62),(86,-83),(88,-98)],
    [(58,-83),(77,-85),(88,-91),(105,-85),(114,-83)],
    [(99,-54),(90,-56),(78,-56)],
    [(0,58),(-19,55)], [(0,67),(21,63),(30,68)]
]
for line in ROADS+lanes:
    path(line,'#805336','#f8d68d',3)
for a,b,c in [(0,14,20),(-26,14,20),(0,-63,-57),(34,-63,-57),
              (73,-12,-6),(-18,74,88),(180,-12,-4)]:
    left,top = xy(a,b)
    bottom = xy(a,c)[1]
    pen.rectangle((left-4,top-1,left+4,bottom+1),'#af6130',ink)
    for t in range(top,bottom+1,3):pen.line((left-3,t,left+3,t),cream)
for a,b in [(156,-8),(20,-60),(26,81),(197,-8)]:
    for x0 in range(-1,2):
        m,n=xy(a,b+x0*2.6)
        pen.rectangle((m-2,n-1,m+1,n+1),cream,ink)

# Valleys and sketched mountain spines
def peak(a,b,n,wintry=False):
    outline = '#37435d' if wintry else '#36354c'
    light, rock, snow = ('#9ebed4','#5c738f','#faf2d8') if wintry else ('#837295','#59547a','#dac8bc')
    p,q = a+int(n*.19),b-n
    pen.polygon([(a-n,b),(p-4,q+4),(p,q),(p+4,q+7),(a+n,b),(a,b-2)],light,outline)
    pen.polygon([(p,q+1),(p+3,q+7),(a+n-2,b-1),(p+4,b-3),(p+1,b-7),(p-4,b-5)],rock)
    pen.polygon([(p,q+1),(p+6,q+11),(p,q+8),(p-3,q+11),(p-3,q+7),(p-9,q+10)],snow)
    pen.line((p-8,q+13,a-n+6,b-1),snow)
    pen.line((p+4,q+12,a+n-6,b-3),outline)


for xa,xb,z0,icy in [(45,81,-94,1),(96,135,-95,1),(107,136,-64,1),(146,174,-21,0),(198,216,-18,0),(165,206,18,0),(49,68,-23,0)]:
    for q in range(xa,xb,5):
        a,b=xy(q,z0+dice(-4,4))
        peak(a,b,dice(14,25),icy)


def tree(a,b,name):
    shadow, mid, hi = {
        'Main':('#27513f','#427943','#94af52'),
        'Harbor':('#783b29','#b65427','#ffae38'),
        'ForestTrail':('#163846','#22565a','#4b9579'),
        'Tidevault':('#303149','#474465','#8683be'),
        'Windward':('#515732','#7b8037','#d4ad41'),
        'Ridge':('#344f68','#64899b','#eae9d9')
    }[name]
    pen.line((a-3,b,a+3,b),shadow)
    pen.line((a,b-5,a,b),ink)
    if name in ('Ridge','ForestTrail','Tidevault'):
        for j in (2,6,9):
            w=6-(j//3)
            pen.polygon([(a-w,b-j),(a,b-9-j),(a+w,b-j),(a,b-1-j)],mid,shadow)
            pen.line((a-w+1,b-j-1,a,b-j-8),hi,2)
    else:
        for dx,dy in [(0,0),(3,-3),(-2,-4),(1,-7)]:
            pen.ellipse((a-4+dx,b-8+dy,a+3+dx,b-2+dy),mid,shadow)
        pen.arc((a-3,b-15,a+4,b-9),170,315,hi,2)
        pen.line((a-5,b-9,a-3,b-11),hi,2)


for i in range(262):
    a,b=dice(8,W-8),dice(16,H-5)
    for _ in range(dice(3,14)):
        m,n=a+dice(-15,15),b+dice(-8,9)
        if not (4<m<W-5 and 14<n<H-1) or base[n,m]!=1:continue
        kind=regions[n,m]
        if art.getpixel((m,n)) in [tuple(q) for q in pal[kind]]:
            tree(m,n,list(CENTRES)[kind])


def symbol(x0,z0,rows,palette,step=2):
    x1,y1=xy(x0,z0)
    left=x1-len(rows[0])*step//2
    top=y1-step*len(rows)
    pigments=dict(zip('oXWYBAHR', [ink]+palette))
    for j,row in enumerate(rows):
        for i,ch in enumerate(row):
            if ch==' ':continue
            px,py=left+i*step,top+j*step
            pen.rectangle((px,py,px+step-1,py+step-1),pigments[ch])


tile=['#883d2c',cream,honey,'#402d38','#ab6a42','#ed7543','#52a9ac']
snow=['#426086',cream,honey,'#333b5e','#8894aa','#a8cee0','#4d988f']
house=[
'  oo    oo   ',
'  oAo  oXYo  ',
'  oAoooXYYYoo',
'  ooHHXYYYYXo',
' oHHHXYWWWWYo',
'oHHHXYWYoYWWo',
'ooooooWWoWWWo',
' oAAAWWWWWWo ',
' oYYoYWoBoWo ',
' oAAAWWoBoWo ',
' ooooooooooo ']
for a,b,skin in [(-9,-5,tile),(1,2,tile),(10,-5,tile),(-19,55,tile),(1,64,tile),(81,-60,snow),(14,63,tile),(3,60,tile),(-22,-74,snow)]:
    symbol(a,b,house,skin,2 if b!=-75 else 1)
symbol(0,-82,[
'     o    o     ',
'    oYo  oYo    ',
'  o  o oo o  o  ',
' oBooooWWooooBo ',
' oAWWWWWWWWWHAo ',
'  ooAAARRAAAoo  ',
'  oWAooooooAWo  ',
'  oWAo    oAWo  ',
'  oAAo    oWWo  ',
' ooWAoo  ooAAoo ',
' oAAAAo  oAAAWo ',
' oooooo  oooooo '],snow)
for a,b in [(25,-15),(63,-3),(57,-23),(123,12),(18,94),(88,-98)]:
    light=a==18
    clock=a==88
    symbol(a,b,[
'      oY       ',
'     oYo       ',
'     oXoo      ',
'    oHYoXo     ',
'   oHYHHXXo    ',
'  oHHHHHXXXo   ',
'  oooooooooo   ',
'   oYWWYYBo    ',
'   oYWWYYBo    ',
'  ooAAAAAAoo   ',
'  oooooooooo   ',
'   oWWWWWAo    ',
'   oWWWYWAo    ',
'   oHHHHXXo    ',
'   oHHHHXXo    ',
'  oWWWWWWAAo   ',
'  oWWWWWWAAo   ',
'  oWWoooWWAo   ',
'  oWWoBoWWAo   ',
' ooooAAoooooo  '],snow if clock else tile)
    m,n=xy(a,b)
    if clock:
        pen.ellipse((m-11,n-26,m+9,n-6),honey,ink,2)
        pen.line((m-1,n-23,m-1,n-16,m+4,n-13),ink,2)
    if not light and not clock:
        for side in range(4):
            t=side*math.pi/2+.52
            p,q=m-1+20*math.cos(t),n-21+20*math.sin(t)
            pen.line((m-1,n-21,p,q),ink,4)
            c,d=p-6*math.sin(t),q+6*math.cos(t)
            pen.polygon([(p,q),(c,d),(c-11*math.cos(t),d-11*math.sin(t)),(p-13*math.cos(t),q-13*math.sin(t))],cream,ink)
        pen.ellipse((m-4,n-24,m+2,n-18),honey,ink)
for a,b,step in [(165,-16,1),(186,-24,2),(198,5,1),(177,-24,1),(185,15,1),(207,-14,1)]:
    symbol(a,b,[
'       o       ',
'      oWo      ',
'     oWRBo  o  ',
'     oRRBo oRo ',
'  o  oRRBooRRo ',
' oRo oRRBoWRBo ',
' oWRooRABoWRBo ',
'  oWRoRABoRBo  ',
'   oRoAABoABo  ',
'    oABBBAAo   ',
'    ooooooo    '],['#286787',cream,honey,'#3b467e','#5e82c1','#ed7543','#65dcdd'],step)
for a,b,d in [(131,76,2),(199,47,1),(-10,82,1),(218,-69,1)]:
    symbol(a,b,[
'       oHHH   ',
'       oo     ',
'      oWo     ',
'     oWWoo    ',
'    oWWWoYo   ',
'   oWWWWoYYo  ',
'  oWWWWWoYYYo ',
'  oooooooYYYYo',
'       o oooo ',
' ooooooo     o',
' oAAHHHooooooA',
'  oAAAAAAAXXo ',
'   oooooooo   '],tile,d)
# Soundings, gulls and a navigators' compass.
for x0,z0 in [(163,63),(85,88),(170,-68),(196,-55),(107,74)]:
    m,n=xy(x0,z0)
    for q in range(3):
        a,b=m+q*14,n+(-1)**q*dice(4,11)
        pen.line((a-5,b-1,a,b+2,a+5,b-2),'#e3dbc0')
a,b=680,70
for r in (48,42,35,18):
    pen.ellipse((a-r,b-r,a+r,b+r),outline='#b19560' if r!=42 else '#725739')
for i in range(32):
    t=math.pi*i/16
    h=40 if i%4 else 33
    pen.line((a+math.cos(t)*46,b+math.sin(t)*46,a+math.cos(t)*h,b+math.sin(t)*h),'#b19560')
for i in [1,3,5,7,0,2,4,6]:
    t=math.pi*i/4
    h=32 if i%2 else 55
    tip=(a+h*math.cos(t),b+h*math.sin(t))
    for side in [-1,1]:
        pen.polygon([(a,b),tip,(a+8*math.cos(t+side*1.38),b+8*math.sin(t+side*1.38))],
                    '#dfbb76' if side<0 else '#ed8256' if i==6 else '#745735',ink)
pen.ellipse((a-6,b-6,a+6,b+6),honey,ink,2)
pen.ellipse((a-2,b-2,a+2,b+2),cream)
OUT.parent.mkdir(exist_ok=True, parents=True)
art.save(OUT,optimize=True)
print('Map',OUT,art.size)
