"""Six looping poses per field creature. Paint at source resolution with PIL."""
from pathlib import Path
from math import sin,cos,tau
from PIL import Image
from paint_fishing import start,azure,ochre,berry,frost
from draw_folk import p,o,l,b,oval,gem,dot,outline,ice,cream,brass,teal,plum,leaf,scarlet,blue,night,ink,oak,auburn
import draw_folk as f

ROOT=Path(__file__).resolve().parents[1]
ART=ROOT/'assets/characters/folk'


def acorn(i):
    # A forager's tiny bronze harness and a notched leaf-lance.
    rise=[0,1,3,2,1,0][i]
    for s in [-1,1]:
        step=3 if (i<3)==(s<0) else 0
        oval(s*8,78-step,7,5,oak)
        oval(s*8,80-step,7,3,brass)
    f.oy-=rise
    p(leaf[0],0,40,-22,47,-40,65,-30,62,-33,68,-21,67,-9,71,4,64)
    p(leaf[2],-8,50,-21,49,-38,64,-27,60,-31,66,-21,64,-8,68)
    l(leaf[4],-27,60,-17,54,-6,54,w=2)
    oval(-1,60,18,16,teal)
    for y in [55,60,66]:
        p(blue[1],-16,y,-1,y+3,15,y-2,12,y+3,0,y+8,-14,y+5)
        l(brass[3],-15,y,0,y+4,14,y-1,w=2)
    oval(0,42,20,19,ochre)
    oval(4,46,17,13,oak)
    o(night[0],5,46,15,11)
    for x in [-1,13]:
        if i==4:l(ice[3],x-3,46,x+3,46,w=2)
        else:
            o(ice[2],x,45,3,5)
            b(ice[4],x,42,x+2,46)
    p(ochre[3],3,50,8,49,5,53)
    for y in [33,29,25]:
        oval(0,y,21-(33-y)//2,8,oak)
        for x in range(-15,17,7):
            l(oak[0],x-2,y,x,y+3,x+4,y)
            l(ochre[3],x-2,y-1,x,y+1,x+3,y-1)
    b(ochre[3],-22,33,21,36)
    b(brass[4],-18,34,10,34)
    p(oak[2],-4,22,-6,11,-2,12,2,19,6,22)
    for x,y in [(-29,9+i%3),(12,6+i%3)]:
        p(leaf[1],-2,17,x//2,8,x,y,x+1,16,-16 if x<0 else 5,19)
        p(leaf[3],-3,15,x//2,9,x,y+1,x//2,13)
        l(leaf[4],x+1,y+1,-2,16)
    gem(4,35,5,brass)
    gem(4,35,3,ice)
    oval(-17,60,13,14,brass)
    oval(-17,60,10,11,teal)
    gem(-17,60,7,brass)
    gem(-17,60,3,ice)
    x=33-rise
    l(oak[0],24,76,x,35,w=5)
    l(ochre[3],24,76,x,35,w=2)
    p(leaf[1],x,40,x-5,26,x+5,10,x+7,25)
    p(leaf[3],x,37,x-4,26,x+4,11)
    l(leaf[4],x,36,x+4,13)
    l(brass[4],x-6,36,x+6,38,w=2)
    oval(24,59,5,6,oak)
    oval(25,57,5,4,brass)


def bee(i):
    f.oy+=round(3*sin(i*tau/6))
    v=[0,5,14,22,18,6][i]
    for side in [-1,1]:
        x=-4+side*17
        y=13+v
        h=13 if side==-1 else 6
        oval(x,y+h,11,14 if v<18 else 9,frost)
        p(cream[4],-8,44,x-8,y+h,x+5,y+2,x+8,y+h)
        l(berry[3],x-8,y+h,x+3,y+6,-8,42)
        l(azure[2],-8,43,x+7,y+h,x-3,y+h//2)
    p(ink,-42,59,-17,39,-6,58)
    p(cream[4],-42,59,-16,44,-13,51)
    oval(-14,47,20,14,brass)
    for x in [-25,-15,-5]:
        l(night[0],x+1,36,x-2,45,x+1,55,w=5)
        l(plum[2],x,38,x,42)
    for dx in [0,9,18]:
        l(ink,dx-8,52,dx-13,62,dx-7,69,w=4)
        oval(dx-8,69,3,4,brass)
    for s in [-1,1]:
        dx=14+12*s
        l(ink,13,40,dx,22,dx+4*s,21,w=3)
        gem(dx+4*s,20,4,berry)
    oval(13,43,17,15,auburn)
    p(brass[3],2,34,14,28,26,32,29,43,9,51)
    oval(21,47,13,11,ochre)
    for x in [13,28]:
        oval(x,43,6,9,night)
        o(ice[1],x+1,43,4,6)
        b(ice[3],x,39,x+2,43)
        b(ice[4],x-1,39,x+1,40)
    p(ink,17,51,20,57,24,50)
    p(berry[2],-2,49,-13,57,-6,58,-11,66,1,61,11,55)
    gem(5,55,5,berry)
    for j in range(4):
        h=(j*23+i*6)%39
        gem(-38+j*6,39+h,1+j%2,brass)


def crab(i):
    for s in [-1,1]:
        for j in range(3):
            x=s*(31-5*j)
            step=4 if (j+i+int(s>0))%2 else 0
            l(ink,s*7,65,x,61,x+5*s,80-step,w=6)
            l(berry[3],s*7,65,x,60,x+5*s,80-step,w=3)
            oval(x,61,3,4,scarlet)
            gem(x+s*5,79-step,3,ochre)
    f.oy+=[1,0,-1,-2,-1,0][i]
    # Ocean shell in bands of blue enamel and copper, spiral with pearl.
    oval(-6,41,26,27,azure)
    p(ice[2],-29,36,-21,20,-7,14,14,25,19,45,6,52,-26,41)
    p(azure[1],-31,48,-23,25,0,17,18,31,7,49,-13,53)
    last=(0,0)
    for j in range(78):
        a=j*tau/43
        r=23-.273*j
        q=(round(-7+cos(a)*r),round(38+sin(a)*r))
        if j:l(ice[3] if j%6 else teal[3],*last,*q,w=5)
        if j:l(cream[4],last[0],last[1]-2,q[0],q[1]-2)
        last=q
    oval(-7,38,5,5,cream)
    gem(12,19,7,brass)
    gem(12,19,4,berry)
    l(plum[2],-19,20,-21,10,-27,9,-27,6,w=4)
    l(berry[3],-20,15,-15,11,-16,7,w=3)
    oval(5,63,21,12,scarlet)
    for x in [-1,15]:
        b(scarlet[2],x-2,49,x+2,61)
        oval(x,48,6,7,cream)
        o(night[0],x+2,48,4,6)
        b(ice[4],x+2,44,x+4,47)
    l(ink,3,62,6,64,13,62,w=2)
    for s in [-1,1]:
        x,y=32*s,55-5*int(s>0)+round(4*sin(i*tau/6+s))
        oval(x,y,11,9,berry)
        p(berry[2],x-9,y,x-11,y-19,x-7,y-16,x,y-4,x+6,y-15,x+10,y-17,x+9,y)
        l(berry[4],x-10,y-17,x-7,y-10,x-4,y-4,x,y-3,w=2)
        l(ochre[3],x+9,y-16,x+5,y-10,x,y-4)
        gem(x,y+2,3,ochre)


def fox(i):
    a=round(4*sin(tau*i/6))
    # Three brush tails pulse out of time with the gait.
    for j in range(3):
        x=-41+j*8
        y=26-j*6+(a if j!=1 else -a)
        p(blue[1],-10,69,x,55,x-2,y+7,x+2,y-4,x+5,y+8,x+10,y+5,-3,49)
        p(frost[2],-11,66,x+2,54,x,y+8,x+9,y+13,x+9,y+8,-7,52)
        p(azure[3],x+5,51,x,y+11,x+1,y-2,x+5,y+11,x+9,y+7,x+11,y+21)
        p(ice[4],x+2,y+12,x+2,y+1,x+6,y+13,x+9,y+9,x+8,y+18)
        l(cream[4],x+2,y+21,x+11,y+29,x+5,y+15)
        gem(x+7,y+27,3,ice)
    for x in [-12,-3,8,17]:
        y=80-(4 if int(x in [-12,8])==(i//3) else 0)
        b(blue[1],x-4,60,x+3,y)
        b(azure[2],x-2,62,x+3,y-3)
        oval(x+2,y,6,4,frost)
        l(ice[4],x+2,y-2,x+6,y-1)
    f.oy+=a//3
    oval(-1,59,21,13,frost)
    oval(14,53,13,18,azure)
    for x,s in [(2,-1),(28,1)]:
        p(night[0],x-10,40,x+s*6,13,x+s*9,10,x+10,34)
        p(azure[3],x-8,38,x+s*8,12,x+8,36)
        p(frost[1],x-6,34,x+s*6,20,x+5,36)
        gem(x+s*7,16,3,cream)
    oval(16,40,18,16,frost)
    p(azure[3],0,46,-8,40,-2,48,-6,52,13,54,20,61,38,45)
    p(ice[4],1,43,9,47,14,44,25,47,35,43,40,43,34,49,16,56,2,49)
    for x in [11,28]:
        if i==2:l(blue[0],x-2,40,x+3,41,w=2)
        else:
            oval(x,40,4,6,blue)
            o(azure[0],x+1,40,3,5)
            b(ice[3],x+1,39,x+3,43)
            dot(cream[4],x,38)
    p(blue[0],20,47,26,47,22,50)
    l(azure[1],20,51,22,50,24,51)
    gem(19,31,6,blue)
    gem(19,31,4,ice)
    l(cream[4],3,52,15,64,23,57)
    gem(15,64,6,brass)
    gem(15,64,4,ice)
    for x,z in [(-6,10),(39,24),(-34,13)]:gem(x,z+a,2,ice)


def render():
    for fn in [acorn,bee,crab,fox]:
        sheet=Image.new('RGBA',(576,96))
        for i in range(6):
            im=start(96,96,48,0)
            fn(i)
            art=outline(im)
            assert all(q in range(1,96) for q in art.getbbox()),(fn.__name__,art.getbbox())
            sheet.alpha_composite(art,(i*96,0))
        sheet.save(ART/f'seven_{fn.__name__}.png')


if __name__=='__main__':render()
