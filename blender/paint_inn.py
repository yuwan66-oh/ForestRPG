"""Paint floorboards and a woven star runner in the same local space as the inn."""
from pathlib import Path
from PIL import Image,ImageDraw
from math import sin,cos,pi
from random import Random
rng=Random(920)
root=Path(__file__).resolve().parent/'textures'
root.mkdir(exist_ok=True)
im=Image.new('RGB',(464,320),'#492d2c')
d=ImageDraw.Draw(im)
for y in range(0,320,12):
    x=-rng.randrange(90)
    while x<464:
        w=rng.randrange(65,113)
        c=rng.choice(['#83482f','#9c5a39','#ae6945','#8e5039','#965436','#864930'])
        d.rectangle((x+1,y+1,x+w-1,y+11),fill=c)
        d.line((x+2,y+1,x+w-1,y+1),'#c07645')
        for i in range(19):
            u=x+rng.randrange(w-6)
            v=y+rng.randrange(2,11)
            d.line((u,v,min(x+w-1,u+rng.randrange(3,23)),v),rng.choice(['#77432d','#875037','#c17242']))
        for u in (x+3,x+w-4):
            d.rectangle((u,y+5,u+1,y+6),'#522d27')
        x+=w
def carpet(cx,cy,w,h,bg,rim):
    for j,c in enumerate(['#412429',rim,bg,bg,'#e4b572',bg,rim,bg]):
        d.rectangle((cx-w+j,cy-h+j,cx+w-j,cy+h-j),fill=c)
    for a in [-1,1]:
        for x in range(cx-w+3,cx+w-2,3):
            y=cy+a*h
            d.line((x,y,x,y+a*rng.randint(2,4)),'#d49b58')
        for y in range(cy-h+12,cy+h-7,9):
            x=cx+(w-11)*a
            d.polygon([(x-2,y),(x,y-3),(x+2,y),(x,y+3)],fill=rim)
    for i in range(8):
        a=i*pi/4
        d.polygon([(cx+r*cos(a+t),cy+r*sin(a+t)) for r,t in [(2,0),(15,.35),(min(w,h)-14,0),(15,-.35)]],rim,outline='#efc082')
    d.ellipse((cx-6,cy-6,cx+6,cy+6),fill=bg,outline='#efc082')
    d.ellipse((cx-2,cy-2,cx+2,cy+2),fill='#dfb478')
    for i in range(w*h//2):
        x,y=rng.randrange(cx-w,cx+w),rng.randrange(cy-h,cy+h)
        d.point((x,y),tuple(int(v*.8) for v in im.getpixel((x,y))))
carpet(232,206,56,89,'#7b2934','#cc7841')
carpet(389,187,54,47,'#30524a','#c59146')
carpet(232,72,58,36,'#613040','#cd7b40')
im.save(root/'HallFloor.png')
