"""Generate the original town ground texture and foliage cutouts."""
from pathlib import Path
from PIL import Image, ImageDraw
import random, math
import numpy as np
B=Path(__file__).resolve().parent/'textures'
rng=random.Random(842)
N=1536
def tint(c,d):
    return tuple(max(0,min(255,v+d)) for v in c)
def pos(x,z):
    return (int(N/2+x*16),int(N/2+z*16))
im=Image.new('RGB',(N,N),(83,129,67))
d=ImageDraw.Draw(im)
for i in range(24000):
    x,z=rng.randrange(N),rng.randrange(N)
    w=rng.randint(3,26)
    d.ellipse((x-w,z-w//2,x+w,z+w//2),rng.choice([(92,139,67),(110,150,70),(69,119,65),(77,127,61)]))
for i in range(105000):
    x,z=rng.randrange(N),rng.randrange(N)
    c=rng.choice([(137,164,75),(65,112,52),(166,181,83),(48,94,58)])
    d.line((x,z,x+2,z),c)
    if i%4==0:
        d.line((x+1,z,x+1,z-2),c)
        d.point((x+3,z-1),c)
# winding lanes meet the thresholds, plus the north trail
routes=[[(0,-26),(1,-15),(0,-10),(1,-6),(0,0)],[(0,0),(-4,0),(-6,-1),(-8,-2),(-9,-5)],[(0,0),(4,-1),(6,-2),(8,-3),(8,-6)],[(0,0),(-3,4),(-5,7),(-9,8),(-10,5)],[(0,0),(1,5),(0,10),(0,15)],[(0,0),(6,1),(10,3),(16,3)]]
for path in routes:
    for p,q in zip(path,path[1:]):
        for f in np.linspace(0,1,80):
            x,y=pos(*(np.array(p)*(1-f)+np.array(q)*f))
            r=rng.randint(13,17)
            d.ellipse((x-r,y-r,x+r,y+r),(184,139,85))
            for j in range(6):
                u,v=x+rng.randint(-22,22),y+rng.randint(-22,22)
                d.rectangle((u,v,u+2,v+1),rng.choice([(172,130,81),(219,178,118),(145,114,76)]))
for i in range(25000):
    x,y=rng.randrange(460,1080),rng.randrange(385,1024)
    if im.getpixel((x,y))==(184,139,85):
        d.rounded_rectangle((x,y,x+rng.randint(1,6),y+rng.randint(1,3)),1,rng.choice([(201,157,95),(166,121,78),(218,183,129),(173,137,91)]))
# cobbles with sandstone inlaid rings
c=N//2
d.ellipse((c-66,c-66,c+66,c+66),(96,80,66))
for j in range(-11,11):
    for i in range(-8,9):
        x,y=10*i+5*(j%2),7*j
        if math.hypot(x+5,y+3)>66:continue
        col=tint((169,152,129),rng.randint(-23,20))
        d.rounded_rectangle((c+x,c+y,c+x+9,c+y+6),2,col)
        d.line((c+x+2,c+y,c+x+7,c+y),tint(col,24))
for radius in (32,66):
    for j in range(radius//2):
        def pt(r,t):
            a=4*math.pi*(j+t)/radius
            return round(c+r*math.cos(a)),round(c+r*math.sin(a))
        d.polygon([pt(r,t) for r,t in [(radius-3,0),(radius+3,0),(radius+3,1),(radius-3,1)]],tint((207,179,126),rng.randrange(-15,16)),outline=(108,90,69))
im.save(B/'Meadow.png')
for k,palette in enumerate([['193934','23533c','357044','568b44','80a44c'],['244334','396436','548539','7fa63d','b0c958'],['284632','427342','659339','9bb93e','d4cf5b']]):
    im=Image.new('RGBA',(48,48))
    d=ImageDraw.Draw(im)
    for i in range(178):
        a=rng.random()*6.283
        r=20*math.sqrt(rng.random())
        x,y=int(24+r*math.cos(a)),int(24+r*math.sin(a))
        idx=min(3,max(0,int(3-r/12+rng.uniform(-1,1.6))))
        w=rng.randrange(1,4)
        d.rectangle((x-w,y-1,x+w,y+1),'#'+palette[idx])
        d.rectangle((x-1,y-2,x+2,y+2),'#'+palette[idx])
        d.line((x-1,y-2,x+1,y-2),'#'+palette[idx+1])
    im.save(B/f'Canopy{k}.png')
