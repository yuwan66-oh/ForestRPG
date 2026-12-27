"""Six hand-layered pixel woodcuts for the route book. Pillow only."""
from pathlib import Path
from math import sin, cos, pi
import random
from PIL import Image, ImageDraw

OUT = Path(__file__).resolve().parents[1] / "assets/ui"
ART = [
    # high sky, horizon, far ridge, forest, ink, highlight, roof
    "528f9d efd297 809978 436750 1d3432 fff0ac ae4b3b",
    "202555 95629f 6c5a94 25416a 121b3e ffefb3 54e9d6",
    "2886b8 fed994 879bb8 656751 41353d fffbcf cd7231",
    "162245 576b96 415688 273057 11152b a4ffed ab88eb",
    "b14556 ffa469 bf5a52 813949 341f36 ffed99 db803b",
    "263862 b8c2eb 6470a7 374578 172440 fff9ce c0e3fc",
]
W,H=180,52

def cut(idx,colors):
    a,b,c,d,e,f,g=[tuple(bytes.fromhex(z)) for z in colors.split()]
    rng=random.Random(10+idx)
    choose=rng.choice
    num=rng.randint
    im=Image.new('RGB',(W,H),b)
    pen=ImageDraw.Draw(im)
    def mix(u,v,r):
        return tuple(round(x+(y-x)*r) for x,y in zip(u,v))
    def box(x,y,w,h,t):
        pen.rectangle((x,y,x+w-1,y+h-1),fill=t)
    def disk(x,y,r,t):
        pen.ellipse((x-r,y-r,x+r,y+r),fill=t)
    def poly(t,*p):
        pen.polygon(p,fill=t)
    def line(t,*p):
        pen.line(p,fill=t)
    def trig(x,y,r,h,t):
        poly(t,(x,y-h),(x-r,y),(x+r,y))
    for y in range(34):
        box(0,y,W,1,mix(a,b,round(8*y/34)/8))
    x0=[65,117,113,57,103,71][idx]
    for ring in range(14,5,-1):
        for x in range(x0-ring,x0+ring+1):
            for y in range(17-ring,18+ring):
                if (x-x0)**2+(y-17)**2<ring*ring:
                    im.putpixel((x,y),mix(im.getpixel((x,y)),f,.048))
    disk(x0,17,7,f)
    if idx in (1,3):disk(x0-3,14,6,mix(a,b,.46))
    for _ in range(33):
        x,y=num(1,178),num(3,25)
        if idx in (1,3,5):
            box(x,y,1,1,mix(f,b,choose([.35,.55])))
            if num(0,9)==1:line(f,(x-1,y),(x+1,y));box(x,y-1,1,3,f)
        else:box(x,y,num(4,24),1,mix(f,b,.54))
    for layer in range(2):
        amp=11-layer*6
        col=c if layer==0 else mix(d,c,.44)
        for x in range(W):
            y=round(27+layer*6+(sin(x*.066+idx+layer)*.57+sin(x*.125+idx)*.28)*amp)+num(-1,1)
            box(x,y,1,H,col)
    def spruce(x,y,h,t):
        box(x,y-h,1,h,t)
        for j in [1,2,3,4]:
            r=round(h*(.073+j*.027))
            trig(x,y-h+round(h*(.20+j*.17)),r,round(h*.37),t)
            if idx==5:line(g,(x-r,y-h+round(h*(.20+j*.17))),(x,y-h+round(h*.17*j-.07*h)))
    if idx in [1,3,5]:
        for x in range(-5,195,4):
            spruce(x,38,num(4,16),mix(c,d,.7))
    if idx in [0,2,4]:
        for _ in range(45):
            x=num(-5,185)
            disk(x,num(33,38),num(3,6),d)
    def hut(x,y,h):
        box(x-h,y-h,h*2+1,h,mix(d,e,.35))
        box(x-h+1,y-h+1,h,h-1,mix(b,g,.5))
        box(x+2,y-h*2+1,2,h,d)
        poly(g,(x-h-2,y-h),(x-3,y-h*2),(x+h-4,y-h*2),(x+h+2,y-h))
        trig(x-h//2,y-h,h//2+2,h,e)
        box(x-h+2,y-h+2,2,3,f)
        box(x+1,y-h+2,2,2,f)
        if idx==5:box(x-3,y-h*2,h,2,g)
    def tower(x,y,w,h):
        poly(mix(b,f,.3),(x-w,y),(x-w+2,y-h),(x+w-2,y-h),(x+w,y))
        box(x+1,y-h,w-1,h,d)
        box(x-w,y-h-1,w*2+1,2,e)
        box(x-w+1,y-h-5,w*2-1,4,f)
        box(x,y-h-5,1,4,g)
        trig(x,y-h-6,w+1,w+1,g)
        box(x,y-h-12,1,3,e)
        for j in range(y-h+3,y-2,5):box(x-2,j,1,2,e)
    if idx==0:
        for x,y in [(42,40),(90,39),(105,40),(139,37),(151,41),(125,42),(116,43),(71,44)]:hut(x,y,num(4,8))
        tower(98,37,4,20)
        for x in range(180):box(x,42+num(-1,1),1,13,mix(c,d,.6))
    if idx==2:
        for x in range(180):box(x,33+round(3*sin(x*.07)),1,20,g)
        for x,y,r in [(60,37,14),(133,36,9),(79,34,7)]:
            trig(x,y,r//3,r*2,b)
            trig(x+1,y,r//4,r*2,d)
            disk(x,y-r-2,3,e)
            for j in range(4):
                angle=j*pi/2-.58
                dx,dy=cos(angle),sin(angle)
                at=y-r-2
                line(e,(x,at),(x+r*dx,at+r*dy))
                poly(f,(x+3*dx,at+3*dy),(x+r*dx,at+r*dy),(x+r*dx+dy*3,at+r*dy-dx*3))
        for _ in range(130):box(num(0,179),num(37,48),num(1,4),1,choose([b,d,f]))
    if idx in [1,3,4]:
        box(0,33,W,19,mix(d,b,.39))
        for _ in range(149):
            x,y=num(0,179),num(34,50)
            w=num(1,9)
            box(x,y,w,1,choose([b,d,c,f] if abs(x-x0)<14 else [c,d]))
        if idx==4:
            tower(135,35,4,20)
            hut(145,37,5)
            for x,y in [(39,39),(83,36),(118,40)]:
                trig(x,y,4,2,e)
                poly(f,(x-1,y-2),(x-1,y-12),(x-8,y-3))
                box(x,y-12,1,11,e)
                poly(e,(x-10,y),(x+8,y),(x+4,y+3),(x-6,y+3))
        elif idx==1:
            for x in range(28,126):
                y=28+round(8*sin((x-28)/98*pi))
                box(x,y,1,3,e)
                if x%12==0:box(x,y-6,1,11,e);box(x-1,y-7,3,3,f)
                box(x,y-4,1,1,d)
        else:
            for x,h in [(123,27),(103,18),(95,10),(136,13),(35,12),(86,9)]:
                poly(d,(x-6,36),(x-3,36-h*.6),(x+3,36-h),(x+6,35))
                poly(g,(x-3,36-h*.6),(x+3,36-h),(x,35))
                line(f,(x-4,36-h*.6),(x+3,36-h))
    if idx==5:
        for x,y in [(40,8),(120,4),(85,20)]:
            trig(x,34,24,34-y,c)
            trig(x,y+9,8,9,g)
            poly(d,(x,y),(x+22,34),(x+8,34))
        box(0,35,180,17,g)
        tower(95,38,5,21)
        hut(81,40,6)
        hut(120,41,6)
    if idx==1:
        for x,r in [(119,9),(126,5),(43,6),(61,3),(91,2)]:
            box(x-1,46-r,3,r+1,mix(g,e,.3))
            disk(x,45-r,r,mix(g,e,.45))
            box(x-r,45-r,2*r+1,r+1,d)
            line(g,(x-r,45-r-1),(x+r,45-r-1))
            disk(x-1,43-r,1,f)
    for x in range(180):
        k=round(12*abs(x-89)**2/8100+sin(x*.08)*2)
        box(x,49-k+num(-1,1),1,25,e)
    for side in [0,1]:
        for _ in range(8):
            x=num(0,26)
            if side:x=179-x
            spruce(x,45,num(10,48-int(min(x,179-x)*1.2)),e)
    if idx in [1,3,5]:
        for _ in range(42):
            x,y=num(0,179),num(10,49)
            if num(0,3)==0:disk(x,y,1,d)
            box(x,y,1,1,choose([f,g]))
    else:
        for x,y in [(98,8),(85,6),(89,12)]:
            if x!=x0:line(d,(x-2,y),(x,y+1),(x+2,y-1))
    return im

def main():
    OUT.mkdir(parents=True,exist_ok=True)
    cards=Image.new("RGB",(W,H*6))
    for idx,row in enumerate(ART):
        cards.paste(cut(idx,row),(0,H*idx))
    cards.save(OUT/"ten_cards.png")
    print(cards.size)
if __name__=="__main__":
    main()
