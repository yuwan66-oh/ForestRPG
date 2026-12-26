"""Lantern Lake. Hand-pixelled sprite sheets, a specimen book and enamel pins."""
from pathlib import Path
from math import sin, cos, tau
from PIL import Image, ImageDraw
import draw_folk as f
from draw_folk import (p, b, o, l, dot, oval, gem, body, sleeve, boot, face, fringe, ink, cream,
                       silver, night, teal, plum, scarlet, oak, brass, ice, skin, blue, leaf, auburn)

ROOT=Path(__file__).resolve().parents[1]
UI=ROOT/'assets/ui/seven'
FOLK=ROOT/'assets/characters/folk'
UI.mkdir(exist_ok=True)
azure='1e2b46 295176 4688ad 83c8d2 b9f5ed'.split()
berry='3d1f43 652456 b64260 e96669 f7a67b'.split()
ochre='543337 9e5a36 c07e3d f8b954 ffe8ae'.split()
frost='263052 484686 7470b0 b5addd f3ebf8'.split()


def start(w,h,x,y):
    im=Image.new('RGBA',(w,h))
    f.d=ImageDraw.Draw(im)
    f.ox=x
    f.oy=y
    return im


def character(trader):
    sheet=Image.new('RGBA',(432,72))
    for frame in range(6):
        im=start(72,72,36,0)
        for q in [-5,5]:boot(q)
        b(night[1],-8,43,9,55)
        b(night[2],-7,44,-2,54)
        b(night[2],4,47,7,55)
        b(ink,-1,51,1,55)
        f.oy=[0,0,-1,-1,0,0][frame]
        if trader:
            # Indigo coat, red scarf, packs, brass goggles and a swinging balance.
            b(ink,-18,21,11,52)
            b(oak[2],-17,22,10,50)
            b(oak[1],-17,32,9,36)
            b(cream[3],-18,23,10,26)
            for x in [-16,-7,6]:b(oak[1],x,21,x+1,49)
            oval(-16,27,4,4,teal)
            body(blue,brass,True,True)
            sleeve(-11,36,blue)
            sleeve(11,38,blue,-1)
            for i in range(4):
                dot(brass[4],-4+2*i,46+i)
                dot(brass[3],4+2*i,49-i)
            h=frame%3-1
            l(brass[1],14,51,14,32,22,32+h,w=2)
            l(brass[4],13,50,13,31,22,31+h)
            l(oak[1],21,32+h,17,42+h,25,42+h,21,32+h)
            p(brass[3],16,42+h,26,42+h,23,45+h,19,45+h)
            gem(21,40+h,3,ice)
            oval(0,19,12,12,auburn)
            for j in range(4):oval(-10-j,23+j*4,3,4,auburn)
            face(0,22,auburn,frame==4)
            fringe(auburn,14)
            p(berry[1],-11,29,-6,31,5,33,12,27,10,34,4,37,-3,37,-12,33)
            l(berry[3],-10,31,4,35,10,31,w=2)
            p(blue[1],-13,17,-12,8,-7,4,6,4,12,7,10,14,5,12,-4,15)
            l(blue[3],-11,12,-8,8,-3,6,4,6,w=2)
            l(brass[3],-14,17,11,11,w=2)
            for x in [-5,4]:
                oval(x,13,5,4,brass)
                oval(x,13,3,3,azure)
                l(ice[4],x-2,13,x,11)
            for x in [-9,10]:gem(x,27,2,brass)
            gem(6,35,3,ice)
        else:
            body(azure,cream,True,False)
            for x in (-10,11):sleeve(x,37,azure,-1 if x>0 else 1)
            b(oak[2],-10,41,11,44)
            gem(1,43,3,brass)
            oval(0,20,12,11,silver)
            face(0,23,silver,frame==5,True)
            for s in [-1,1]:
                oval(10*s,22,2,6,silver)
                l(cream[2],s*9,46,s*10,51)
            p(silver[1],-9,26,-3,29,4,29,9,26,8,34,0,38,-8,34)
            p(silver[3],-9,27,-3,31,3,31,8,27,6,34,1,37,-5,34)
            p(silver[4],0,27,-4,27,-9,31,-4,31,1,29,5,31,9,30,4,27)
            l(silver[4],-4,31,-1,35,2,34)
            l(ink,-1,31,2,31)
            # Woven reed brim and cap, loop of line and a lacquered cork.
            p(oak[1],-21,17,-9,11,-3,5,5,6,13,13,21,17,16,20,-16,20)
            p(ochre[3],-20,17,-7,10,-3,6,4,7,10,12,18,17,13,18)
            l(ochre[4],-17,16,-10,13,-2,7,1,7)
            for x in range(-16,17,4):l(ochre[2],x,17,x//2,13-abs(x)//7)
            l(scarlet[2],-11,12,-4,14,9,14,11,12,w=2)
            gem(7,13,2,teal)
            oval(-13,48,5,6,ochre)
            for y in [45,48,51]:l(oak[1],-17,y,-10,y)
            l(oak[0],12,54,17,27,23,8,28,6,w=2)
            l(ochre[4],11,52,16,26,22,8,28,6)
            l(cream[1],28,6,28,40+frame%3)
            oval(28,41+frame%3,2,3,scarlet)
            b(cream[4],27,40+frame%3,29,40+frame%3)
            b(oak[3],14,34,16,35)
            oval(13,42,3,3,oak)
            gem(13,41,2,brass)
        sheet.alpha_composite(f.outline(im),(frame*72,0))
    sheet.save(FOLK/('seven_trader.png' if trader else 'seven_fisher.png'))


def specimen(n):
    a=start(64,40,32,20)
    if n==9:
        oval(0,-15,4,4,brass)
        o(ink,0,-15,2)
        oval(0,1,16,16,ochre)
        o(azure[0],0,1,13)
        for i in range(16):
            x,y=round(11*cos(tau*i/16)),round(11*sin(tau*i/16))
            if i%2==0:gem(x,y+1,2,ice if i%4==0 else brass)
            else:dot(cream[4],x,y+1)
        for i in range(4):
            x,y=round(cos(tau*i/4)),round(sin(tau*i/4))
            p(ochre[3],0,1,x*8-y*2,1+y*8+x*2,x*10,1+y*10)
            p(ochre[2],0,1,x*8+y*2,1+y*8-x*2,x*10,1+y*10)
        l(cream[4],-5,9,6,-10,w=2)
        gem(0,1,4,ice)
        return f.outline(a)
    ramp,fin=[(azure,ice),(cream,scarlet),(ochre,auburn),(blue,frost),(frost,berry),
              (plum,ochre),(azure,brass),(ice,frost),(scarlet,ochre)][n]
    h=[6,9,10,8,9,12,5,7,10][n]
    g=[10,12,10,8,10,11,5,8,13][n]
    # Curved centre line, forked caudal fin, spines, pelvic fins.
    def mid(x):return round(2*sin((x+8)*.13)) if n!=6 else round(7*sin((x+3)*.15))
    yt=mid(16)
    p(fin[1],13,yt-1,24,yt-g,29,yt-g-1,24,yt-1,29,yt+g-1,23,yt+g,14,yt+1)
    for s in [-1,1]:
        p(fin[2],15,yt,27,yt+s*g,23,yt+s*2,24,yt+s*(g-2))
        l(fin[4],16,yt,25,yt+s*g,28,yt+s*g)
        l(fin[3],17,yt,23,yt+s*3)
    for j in range(-9,11,2):
        y=mid(j)-h+round(abs(j)*.3)
        x=j+5+int(n==8)*4
        p(fin[2],j,y+3,x,y-4-(j+10)%3,x+1,y-1,j+5,y+3)
        l(fin[4],j,y,x,y-4-(j+10)%3)
    for x in [0,9]:
        p(fin[2],x,2,x+7,h+5,x+2,h+4,x-6,3)
        l(fin[4],x-1,4,x+5,h+4)
    for x in range(-26,20):
        u=(x+26)/45
        rx=max(2,round((sin(u*3.1415)**.69*(1.32-.74*u))*h))
        y0=mid(x)
        for y in range(-rx,rx+1):
            t=y/rx
            c=0 if abs(y)==rx else (1 if t<-.52 else 2 if t<-.1 else 3 if t<.56 else 4)
            r=ramp
            if x>-15 and abs(t)<.79:
                if n==1 and (x+2*(y//3))%15 in range(3,10) and t<.5:r=fin
                if n in (2,8) and (x+y//2)%6<2 and t<.24:c=max(0,c-1)
                if n in (3,4,7) and (x-y//3)%6 in (0,1) and (y+2)%5<2:r,c=fin,3 if n!=7 else 4
                if n==0 and abs(y)==1:c=4
                if n in (2,8,5) and (x+2*(y//2))%5<2 and y%2==0:c=min(4,c+1)
            dot(r[c],x,y0+y)
    if n==5:
        o(brass[4],-4,1,6)
        o(plum[2],-2,-1,5)
        gem(3,0,2,brass)
    if n==8:
        for x in [-9,-1,7]:
            gem(x,-1,4,brass)
            gem(x,-1,2,scarlet)
        l(brass[3],-23,0,-30,2,-28,5)
        l(brass[4],-23,1,-27,7,-31,6)
    if n in (6,7):
        for j in range(-10,21,6):
            gem(j,mid(j)-1,3 if n==6 else 2,fin)
        if n==6:
            l(ice[4],-21,mid(-21),-26,-9,-29,-9)
            oval(-29,-9,2,2,brass)
    a0=mid(-16)
    l(ramp[1],-15,a0-3,-14,a0,-15,a0+3,-17,a0+4)
    p(fin[1],-14,a0+1,-8,a0+2,-4,a0+7,-11,a0+6)
    l(fin[3],-13,a0+2,-8,a0+3,-5,a0+6)
    l(ink,-26,mid(-26)+1,-23,mid(-26)+1)
    oval(-20,a0-1,3,3,brass if n!=7 else frost)
    o(ink,-20,a0-1,2)
    dot('ffffff',-21,a0-2)
    return f.outline(a)


def pin(n):
    im=start(40,40,20,20)
    if n==0:
        p(oak[2],-8,-11,7,-11,4,4,13,7,15,13,-8,13,-10,9,-7,-1)
        b(ochre[3],-10,-13,8,-9)
        l(cream[4],-7,-12,7,-12)
        l(night[1],-9,12,14,12,w=3)
        for y in [-6,-2,2]:l(ochre[4],-1,y,5,y-2)
        for i in range(3):
            x=-16+2*i
            p(ice[3],x,-8+i*7,x+8,-4+i*5,0,3,x+4,2+i*4)
            l(cream[4],x,-8+i*7,-4,2+i*2)
        gem(-4,4,4,brass)
    if n in [1,2,7]:
        for s in [-1,1]:
            for i in range(6):oval(s*(14-2*i),-15+2*i,2,2,brass)
        if n==1:
            oval(0,4,11,11,azure)
            o(cream[4],-1,4,8)
            o(azure[1],2,2,7)
            gem(5,2,3,brass)
        elif n==2:
            gem(0,4,13,brass)
            gem(0,4,10,auburn)
            gem(0,3,6,ochre)
            gem(0,4,3,cream)
        else:
            p(frost[1],-12,-3,0,-8,12,-3,10,7,0,16,-10,7)
            p(frost[2],-10,-2,0,-6,9,-2,0,14,-7,5)
            p(ice[3],0,-5,-9,-2,-1,12)
            p(frost[4],1,-5,9,-2,4,5,0,13)
            l(cream[4],-8,-2,9,-2)
            gem(0,1,4,cream)
    if n in (3,9):
        if n==3:
            oval(0,-12,5,5,brass)
            o(ink,0,-12,2)
        oval(0,2,14,14,brass)
        o(azure[0] if n==3 else oak[2],0,2,11)
        for i in range(12):
            dot(cream[4],round(9*cos(i*tau/12)),2+round(9*sin(i*tau/12)))
        if n==3:
            l(cream[4],0,-6,0,2,6,5,w=2)
            gem(0,2,2,brass)
        else:gem(0,2,8,brass)
    if n==4:
        for j in range(-4,5):
            x=round(15*sin(j*.37))
            y=round(-14*cos(j*.37))
            oval(x,y,3,4,berry)
            p(berry[3],x-2,y,x+3,y,4,11,-4,11)
            l(cream[4],x-1,y,-1,10)
        oval(0,10,6,6,ice)
    if n==5:
        oval(0,5,11,11,brass)
        o(ink,0,5,8)
        o(azure[0],0,6,6)
        p(scarlet[2],0,4,-9,-3,-8,-12,-4,-8,0,-17,4,-7,8,-11,9,-3)
        p(brass[3],0,4,-5,-3,-2,-10,2,-5,5,-6,5,-3)
        gem(0,0,3,cream)
    if n==6:
        for j in range(3):
            x,y=[(-12,-4),(13,-14),(15,6)][j]
            p(leaf[2],-5,9,x-3,y+4,x,y,x+3,y+8,2,8)
            l(leaf[4],x,y,-8,15,w=2)
        gem(-3,7,5,ice)
    if n==8:
        oval(0,5,17,9,cream)
        o(ochre[1],0,3,14,6)
        p(ochre[2],-14,2,-8,-5,5,-6,10,-1,16,-6,14,0,16,5,7,2,1,6,-8,6)
        for j in [-5,0,5]:l(cream[4],j,-4,j-3,2,w=2)
        oval(-10,-1,2,2,brass)
        dot(ink,-11,-1)
        for j in [-1,0,1]:l(cream[3],j*6,-9,j*6+2,-12,j*6,-15)
    if n==10:
        for j in [-1,1]:gem(10*j,-8*j,5,brass)
        gem(0,0,13,azure)
        gem(0,0,9,ice)
        gem(0,0,5,cream)
    return f.outline(im)


def book():
    for t in [True,False]:character(t)
    sheet=Image.new('RGBA',(320,80))
    for i in range(10):sheet.alpha_composite(specimen(i),(i%5*64,i//5*40))
    sheet.save(UI/'specimens.png')
    sheet=Image.new('RGBA',(440,40))
    for i in range(11):sheet.alpha_composite(pin(i),(40*i,0))
    sheet.save(UI/'pins.png')


if __name__=='__main__':book()
