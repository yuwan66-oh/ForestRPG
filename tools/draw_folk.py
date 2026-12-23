"""Original hand-authored pixel characters, animated in 6 poses.
No imported artwork is opened by this script. All coordinates are in texels.
"""
from pathlib import Path
from PIL import Image,ImageDraw
from random import Random
from math import sin,cos,pi

BASE=Path(__file__).resolve().parents[1]
F=BASE/'assets/characters/folk'
U=BASE/'assets/ui'
F.mkdir(parents=True,exist_ok=True)
U.mkdir(exist_ok=True)
dark='2c222d'
ink='38242e'
sepia='563034'
skin=['834536','b96848','da9564','f7c58d','ffe3ad']
brass=['5d3632','965131','ce853b','f2bd59','ffea99']
cream=['604441','997060','c99b78','ebcc9f','fff4d0']
silver=['664656','946c68','b89383','e5ceaa','fff0cd']
teal=['1b3031','234341','306152','4c9475','83bf89']
plum=['382331','56314c','814068','ba6373','e69480']
scarlet=['482134','812637','b53a36','e26b36','fcac53']
blue=['232338','353456','554e75','7371a3','b9a1be']
oak=['442230','683634','975634','c68344','f4b85f']
auburn=['4a232a','7c3631','ac4c30','d27536','faa94d']
night=['211e2e','36283a','583649','82504a','b47b63']
leaf=['1e3331','2b6148','4a8d51','83bf50','c7e177']
ice=['123248','1b5a67','29a08d','75ead1','e0ffdb']

def col(c):return '#'+c
def coords(v):return [(x+ox,y+oy) for x,y in zip(v[::2],v[1::2])]
def p(c,*v):d.polygon(coords(v),col(c))
def b(c,x,y,u,v):d.rectangle((ox+x,oy+y,ox+u,oy+v),col(c))
def l(c,*v,w=1):d.line(coords(v),fill=col(c),width=w)
def dot(c,x,y):d.point((ox+x,oy+y),col(c))
def o(c,x,y,rx,ry=None):
    ry=rx if ry is None else ry
    d.ellipse((ox+x-rx,oy+y-ry,ox+x+rx,oy+y+ry),col(c))
def oval(x,y,rx,ry,ramp):
    o(ramp[0],x,y,rx,ry)
    if rx>1 and ry>1:o(ramp[2],x,y-1,rx-1,ry-1)
    if rx>=3 and ry>=3:o(ramp[3],x-1,y-1,rx-2,ry-2)
    if rx>=4 and ry>=4:l(ramp[4],x-rx+2,y-2,x-1,y-ry+1,x+1,y-ry+1)
def gem(x,y,r,ramp):
    p(ramp[0],x-r,y,x,y-r,x+r,y,x,y+r)
    if r>1:p(ramp[2],x-r+1,y,x,y-r+1,x+r-1,y,x,y+r-1)
    l(ramp[4],x-r+1,y,x,y-r+1)
    dot(ramp[3],x,y+1)

def flecks(a,colors,m=37):
    # Broken color clusters only in flat interior swatches.
    rng=Random(185)
    for y in range(a.height):
        for x in range(a.width):
            t=a.getpixel((x,y))
            if t[3]==0 or t[:3] not in colors or rng.randrange(m):continue
            off=rng.choice([-10,9,15])
            a.putpixel((x,y),tuple(max(0,min(c+off,255)) for c in t[:3])+(255,))
    return a

def outline(a):
    back=Image.new("RGBA",a.size)
    for y in range(1,a.height-1):
        for x in range(1,a.width-1):
            if a.getpixel((x,y))[-1]:
                for dx,dy in ((0,1),(0,-1),(-1,0),(1,0)):
                    back.putpixel((x+dx,y+dy),(41,31,41,255))
    back.alpha_composite(a)
    return back

def boot(x):
    p(ink,x-4,50,x+3,50,x+3,57,x+5,59,x+5,62,x-4,62)
    b(oak[2],x-3,53,x+2,60)
    l(oak[1],x-3,56,x+2,56,x+3,59)
    l(oak[3],x-2,59,x+3,59)
    b(oak[4],x,58,x+2,58)
    l(sepia,x-4,61,x+5,61)
    dot(brass[3],x+2,55)

def face(x,y,hair,blink,old=False):
    # Faces angled slightly toward the centre of the body.
    oval(x,y,10,10,skin)
    for q in (-1,1):
        oval(x+q*10,y+1,2,3,skin)
        dot(skin[1],x+q*10,y+1)
    b(skin[2],x-6,y-7,x+8,y-3)
    l(skin[1],x-8,y-5,x-4,y-3,x-2,y-4,x+2,y-2,x+6,y-5)
    for dx in (-3,5):
        a=x+dx
        b(hair[0],a-2,y-3,a+1,y-3)
        if not blink:
            b(dark,a-1,y-1,a,y+2)
            dot('462932',a,y+3)
            dot(cream[-1],a-1,y)
            dot(hair[2],a,y+2)
        else:l(ink,a-1,y+1,a+1,y+1)
        if old:
            l(silver[3],a-2,y-4,a+1,y-4)
            dot(skin[1],a+1,y+3)
        else:b('e4926b',a-2,y+3,a+1,y+3)
    l(skin[1],x+1,y+2,x+2,y+3)
    l('99523c',x,y+5,x+2,y+5)
    dot('fff2c6',x+1,y+6)
    l(hair[1],x-10,y-6,x-9,y+1,x-8,y-5)

def fringe(hair,t):
    # Swept fringe with individually lit tips.
    p(hair[1],-11,t,-5,t-6,6,t-6,11,t-2,11,t+7,8,t+3,8,t+1,4,t+4,0,t+5,1,t+2,-5,t+6,-4,t+3,-9,t+8)
    p(hair[2],-11,t,-6,t-5,6,t-5,10,t-2,8,t+1,5,t-1,2,t+3,1,t,-6,t+4,-4,t+1,-9,t+5)
    l(hair[3],-10,t,-6,t-3,-1,t-4,3,t-3)
    l(hair[4],-8,t,-6,t-1,-4,t-1)
    l(hair[3],0,t+1,4,t-2,7,t-2)

def body(cloth,trim,legs,robe):
    h=55 if robe else 48
    p(cloth[0],-8,30,7,30,14,34,14,41,10,44,13,h-3,8,h,0,h+1,-13,h-1,-11,42,-15,40,-12,34)
    p(cloth[2],-8,31,5,31,12,35,12,41,8,44,11,h-3,6,h-1,-10,h-2,-8,40,-12,37)
    for j in (-7,-4,5,9):
        l(cloth[1],j,43,j-1,h-3)
    p(cloth[3],-8,34,-2,37,-4,h-3,-7,h-4,-6,42,-10,38)
    l(trim[3],-11,h-4,0,h-2,10,h-4)
    for j in (-7,-2,4,9):dot(trim[4],j,h-3)
    b(oak[0],-10,41,10,44)
    b(oak[2],-9,42,9,43)
    gem(1,43,3,brass)
    l(trim[2],-9,31,-6,35,2,38,10,33)
    l(trim[3],-10,31,-5,34,1,36,8,33)
    p(trim[1],-7,31,9,31,1,35)
    gem(1,36,2,brass)

def sleeve(x,y,cloth,direction=1):
    oval(x,y,4,5,cloth)
    l(cloth[3],x-3,y+1,x+2,y+2)
    l(cream[2],x-3,y+2,x+2,y+3)
    oval(x+direction,y+5,3,3,skin)

def elder(frame):
    global oy
    for x in [-5,5]:boot(x)
    p(teal[0],-10,36,8,39,14,54,9,57,-14,56)
    oy=[0,0,-1,-1,0,0][frame]
    body(teal,brass,True,True)
    sleeve(-11,39,teal)
    l(oak[0],-15,58,-14,41,-17,38,-16,24,w=3)
    l(oak[3],-15,57,-14,41,-17,38,-16,24)
    l(oak[4],-16,25,-15,31)
    oval(-16,20,4,5,oak)
    gem(-16,20,3,ice)
    p(leaf[3],-16,18,-21,16,-22,12,-18,13)
    l(leaf[1],-21,13,-16,18)
    p(leaf[2],-16,18,-14,13,-10,12,-12,16)
    b(brass[3],-17,26,-15,27)
    b(skin[3],-16,42,-12,43)
    sleeve(10,38,teal,-1)
    for j in range(3):
        l(brass[2],4+j,37,6+j,41)
        dot(brass[4],4+j,38)
    oval(-1,20,12,12,silver)
    face(0,23,silver,frame==5,True)
    for x in (-10,10):
        oval(x,19,3,7,silver)
        oval(x,25,2,5,silver)
    fringe(silver,15)
    p(silver[2],-6,10,-3,6,3,5,9,9,6,8,11,13,-8,13)
    l(silver[4],-5,10,-2,8,3,8,7,10)
    # Layered white beard with a curled moustache.
    p(silver[0],-9,26,-3,29,3,29,9,25,8,35,4,39,-1,42,-8,37)
    p(silver[2],-8,27,0,31,8,27,7,34,1,40,-4,38,-7,34)
    p(silver[3],-6,30,1,32,6,30,4,35,1,39,-3,36)
    l(silver[4],-4,32,-3,35,0,37)
    p(silver[4],0,27,-3,27,-8,31,-4,31,0,29,5,31,8,30,3,27)
    l(oak[0],0,31,2,31)
    for x in (-3,5):
        d.arc((ox+x-3,oy+20,ox+x+3,oy+26),0,359,col(brass[2]))
        dot('fff1af',x-2,21)
    dot(oak[1],1,23)

def loaf(x,y):
    oval(x,y,4,9,brass)
    l(oak[2],x+2,y-5,x+3,y+4,x,y+7)
    for v in [-5,-1,3]:
        l(oak[2],x-2,y+v+1,x+1,y+v-1)
        l(cream[4],x-2,y+v,x+1,y+v-2)

def baker(frame):
    global oy
    for x in [-5,5]:boot(x)
    b(scarlet[1],-11,51,11,56)
    oy=[0,-1,-1,0,0,0][frame]
    for side in [-1,1]:
        for y in (22,27,32):
            oval(side*(12+(y-22)//4),y,4,4,auburn)
        gem(side*14,31,2,teal)
    body(scarlet,cream,False,True)
    p(cream[1],-7,34,7,34,5,43,9,53,-8,53,-6,41)
    p(cream[3],-6,34,6,34,4,43,7,51,-7,52,-4,43)
    p(cream[4],-6,35,-3,35,-3,50,-6,50,-4,40)
    l(cream[2],-4,45,4,45,3,50,-4,50,-4,46)
    gem(0,47,2,scarlet)
    sleeve(-11,38,cream)
    sleeve(11,38,cream,-1)
    oval(0,20,12,11,auburn)
    face(0,23,auburn,frame==4)
    fringe(auburn,17)
    for x,y in [(-8,10),(-2,8),(5,8),(10,11)]:oval(x,y,6,5,cream)
    p(cream[3],-13,11,4,6,13,10,10,16,-10,16)
    p(cream[4],-9,7,1,6,9,10,7,12,-7,13)
    l(cream[2],-10,12,-8,16,-2,16,-4,11)
    b(scarlet[1],-11,14,11,17)
    l(scarlet[3],-10,15,9,15)
    gem(8,15,3,brass)
    loaf(11,38+(1 if frame==3 else 0))
    b(cream[2],8,42,14,45)
    l(cream[4],8,42,13,42)
    oval(8,43,3,2,skin)

def host(frame):
    global oy
    for x in [-5,5]:boot(x)
    p(plum[0],-10,43,9,43,13,58,-13,58)
    b(plum[2],-10,52,10,57)
    oy=[0,0,0,-1,-1,0][frame]
    body(plum,brass,False,True)
    p(cream[2],-7,39,7,39,6,44,10,56,-8,56,-5,43)
    p(cream[3],-5,40,6,40,4,43,7,54,-7,54,-3,43)
    l(cream[1],-7,46,4,45,6,50)
    p(scarlet[1],-8,29,9,28,7,37,-6,34)
    l(scarlet[3],-7,31,4,34,8,32)
    sleeve(-11,37,plum)
    sleeve(11,39,plum,-1)
    oval(0,21,12,12,night)
    oval(-3,10,8,6,night)
    face(0,23,night,frame==2)
    fringe(night,14)
    for x in [-10,10]:
        oval(x,19,3,6,night)
        gem(x,27,2,brass)
    l(brass[3],-14,13,-7,9)
    gem(-13,14,3,scarlet)
    gem(-9,11,2,cream)
    oval(-2,39,7,3,oak)
    b(oak[2],-11,40,13,42)
    b(brass[4],-11,39,13,39)
    b(oak[1],-10,43,13,43)
    for q in (-5,6):
        b(teal[1],q-2,34,q+2,38)
        b(teal[3],q-1,34,q,37)
        l(cream[3],q-2,34,q+2,34)
        if q>0:l(cream[4],q,32,q+frame%3-1,30,q,29)
    gem(9,49,3,brass)
    l(brass[3],9,49,11,54,10,55)
def bard(frame):
    global oy
    for x in [-6,5]:boot(x)
    b(blue[0],-9,42,8,54)
    b(blue[2],-8,47,-4,53)
    b(blue[2],3,46,7,52)
    oy=[0,-1,-1,0,0,1][frame]
    p(blue[0],-9,31,4,32,13,46,16,50,3,53,-16,50)
    p(plum[3],-8,35,-10,48,-15,49,-11,42)
    body(blue,brass,True,False)
    sleeve(-12,38,blue)
    sleeve(10,34,blue)
    oval(-2,21,12,12,oak)
    face(0,23,oak,frame==3)
    fringe(oak,16)
    p(blue[1],-14,12,-1,6,9,9,12,15,16,18,-13,18)
    p(blue[2],-13,12,-5,9,1,8,8,10,8,14,-14,14)
    l(blue[4],-13,12,-4,9,0,9)
    p(teal[0],-16,16,9,13,15,16,12,19,-15,20)
    l(teal[3],-15,17,7,14,12,16,w=2)
    l(brass[3],-14,20,11,17)
    p(scarlet[3],-9,15,-19,10,-20,5,-16,6,-10,9)
    l(brass[4],-18,7,-11,12,-9,15)
    gem(-10,17,3,brass)
    # Gold lute, strings, bridge and moving strumming hand.
    oval(-4,43,8,7,oak)
    o(brass[3],-4,42,6,5)
    l(oak[0],-2,42,16,28,w=4)
    l(oak[3],-3,41,15,27,w=2)
    for i in (0,1):
        l(brass[4],-7,44+i,16,27+i)
    o(oak[0],-2,41,2)
    l(oak[0],-8,43,-5,47)
    gem(16,27,3,oak)
    dot(brass[4],16,25)
    oval(-8,39+[0,2,3,1,0,2][frame],3,2,skin)
    oval(11,34,2,3,skin)

def spirit(frame):
    global oy
    oy=[3,1,-1,-1,1,3][frame]
    wing=[0,3,6,3,0,-3][frame]
    for s in (-1,1):
        p(ice[1],s*10,39,s*16,31,s*30,25+wing,s*27,37+wing,s*19,40+wing,s*25,43+wing,s*17,48,s*9,44)
        p(ice[3],s*11,38,s*18,33,s*28,28+wing,s*24,36+wing,s*16,40,s*22,44+wing,s*17,46,s*11,42)
        l(ice[4],s*12,41,s*19,37,s*25,32+wing)
        gem(s*22,42+wing,3,brass)
        oval(s*6,53,4,4,ice)
    oval(0,41,13,13,ice)
    oval(0,38,11,10,night)
    for s in (-1,1):
        oval(s*5,39,2,4,brass)
        b('ffffc4',s*5-1,37,s*5+1,40)
        oval(s*11,47,4,3,ice)
    gem(0,49,4,brass)
    gem(0,49,2,ice)
    for s in (-1,1):l(ice[0],0,52,s*7,47,s*13,44)
    # A curved mushroom bell with glowing spores and a leaf crown.
    o(blue[0],0,31,19,6)
    o(ice[3],0,31,18,5)
    for j in range(-14,17,4):l(ice[2],j,30,j+2,34)
    p(blue[0],-21,30,-15,20,-9,14,1,11,10,14,15,19,20,30,7,33,-9,33)
    p(ice[1],-19,29,-14,20,-8,15,1,12,8,14,15,21,18,29,4,32,-10,31)
    p(ice[2],-18,28,-12,19,-6,15,3,14,9,17,14,22,4,20,-1,24,-10,23)
    p(ice[3],-15,24,-11,18,-4,15,2,14,7,16,-3,16,-8,21)
    for x,y,r in [(-11,25,2),(5,22,3),(-3,19,2),(13,27,2),(-4,28,1)]:
        o(ice[3],x,y,r)
        dot(ice[4],x-1,y-1)
    gem(0,29,4,brass)
    p(leaf[1],0,12,-10,10,-12,5,-3,7,1,10,6,5,10,4,8,9,1,13)
    l(leaf[4],-11,6,-5,8,-1,12,7,7)
    for j in range(4):
        x=(-1)**j*(18+3*j)
        gem(x,12+int(5*sin(j*2+frame)),1+j%2,ice)

def sprite_set():
    global d,ox,oy
    palette={tuple(bytes.fromhex(c)) for ramp in [oak,teal,cream,blue,plum,silver,night,scarlet,auburn] for c in ramp}
    proof=Image.new('RGBA',(6*72,72*5),'#27333a')
    for j,kind in enumerate([elder,baker,host,bard,spirit]):
        sheet=Image.new('RGBA',(72*6,72))
        for i in range(6):
            im=Image.new('RGBA',(72,72))
            d=ImageDraw.Draw(im)
            ox=35
            oy=0
            kind(i)
            im=outline(flecks(im,palette,21))
            x0,y0,x1,y1=im.getbbox()
            assert min(x0,y0)>0 and x1<71 and y1<=64
            if j<4: assert y1==64
            sheet.alpha_composite(im,(72*i,0))
        sheet.save(F/(kind.__name__+'.png'))
        proof.alpha_composite(sheet,(0,72*j))
    proof_path = BASE/'checks/journey/folk.png'
    proof_path.parent.mkdir(parents=True, exist_ok=True)
    proof.resize((1296,1080),Image.Resampling.NEAREST).save(proof_path)

def icons():
    global d,ox,oy
    for name in ['bread','dew','wind','song','ember','lamp']:
        im=Image.new('RGBA',(32,32))
        ox=oy=0
        d=ImageDraw.Draw(im)
        if name=='bread':
            oval(15,17,12,8,oak)
            o(brass[2],15,15,10,6)
            o(brass[3],15,14,9,5)
            for x in (9,14,19):
                l(oak[2],x,16,x+2,10,w=2)
                l(cream[4],x-1,15,x+1,10,w=2)
            l(brass[4],5,19,9,21,19,22)
            dot(cream[4],24,17)
        elif name=='dew':
            l(leaf[1],9,28,16,17,17,7,w=3)
            for x,y,s in [(14,21,-1),(13,24,1),(16,14,-1)]:
                p(leaf[2],x,y,x+9*s,y-2,x+12*s,y-10,x+3*s,y-7)
                l(leaf[4],x,y,x+10*s,y-8)
            for x,y in [(17,8),(22,9),(21,14),(15,12)]:gem(x,y,4,ice)
            gem(18,11,3,brass)
        elif name=='wind':
            l(cream[1],6,4,13,13,22,8,26,3,w=2)
            gem(14,17,10,brass)
            gem(14,17,7,teal)
            gem(14,17,4,ice)
            l(ice[4],6,3,11,10,16,12,25,4)
            gem(14,27,2,brass)
        elif name=='song':
            p(cream[2],4,10,22,4,27,9,24,25,7,27)
            p(cream[3],5,10,22,5,23,20,7,24)
            l(oak[2],11,16,19,13,20,17)
            l(oak[1],13,20,12,12,19,10,20,17,w=2)
            o(oak[1],11,20,2)
            o(oak[1],19,17,2)
            b(brass[2],6,24,25,26)
        elif name=='ember':
            p(scarlet[2],4,21,9,10,12,13,15,3,22,12,24,10,27,21,20,28,10,27)
            p(brass[3],8,20,13,16,16,9,22,21,19,26,11,25)
            gem(16,21,4,cream)
        else:
            o(brass[3],16,8,5)
            o(ink,16,8,3)
            b(brass[1],8,10,24,25)
            b(brass[4],10,13,22,23)
            for k in [11,16,21]:l(oak[2],k,11,k,23)
            p(brass[2],5,12,14,7,18,7,27,12)
            gem(16,17,4,brass)
            b(oak[2],7,25,25,27)
        outline(im).save(U/(name+'.png'))

if __name__=='__main__':
    sprite_set()
    icons()
