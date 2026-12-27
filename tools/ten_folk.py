"""The six post roads. Original 72-pixel paper residents with six keyed poses.
Run with Python and Pillow. Artwork is drawn entirely from pixel coordinates.
"""
from math import sin, pi
from PIL import Image, ImageDraw
import draw_folk as g
from draw_folk import (F, BASE, b, p, l, o, dot, gem, oval, boot, face, fringe,
                       body, sleeve, outline, skin, brass, cream, silver, plum, night,
                       scarlet, oak, auburn, blue, ice, leaf, teal, dark, ink)

sea = ['18263c', '203f67', '2f7390', '60b6c3', 'acf3e1']
rose = ['421c39', '962b4d', 'cb4561', 'ff8792', 'ffd89a']
mint = ['203238', '175454', '28846b', '77c88c', 'ccf5ac']
iris = ['2c1b46', '48326d', '7855b0', 'ba92dd', 'ffe8ff']
fawn = ['45252a', '8c4e30', 'c49552', 'e7c480', 'fff5b8']
snow = ['2b2344', '475578', '86acd0', 'cceafb', 'fffbe2']
charcoal = ['171424', '2b243d', '423750', '73637a', 'b58d8b']

# role, hair, coat, hem, cap type, prop, long coat, age
FOLK = [
    ('scribe', night, rose, cream, 'cap', 'mail', True, 0),
    ('boat', silver, sea, scarlet, 'kerchief', 'oar', True, 1),
    ('scout', auburn, teal, leaf, 'archer', 'staff', False, 0),
    ('pilot', fawn, blue, brass, 'leather', 'kite', False, 0),
    ('diver', iris, sea, ice, 'crown', 'shell', True, 0),
    ('warden', night, scarlet, snow, 'earflaps', 'hammer', False, 1),
    ('paws', auburn, fawn, plum, 'ears', 'wool', False, -1),
    ('cook', charcoal, cream, mint, 'chef', 'pot', True, 0),
    ('reed', leaf, mint, brass, 'fungus', 'lute', True, 0),
    ('flock', night, rose, blue, 'straw', 'flag', False, -1),
    ('glass', silver, iris, brass, 'veil', 'mirror', True, 1),
    ('nurse', snow, blue, rose, 'fur', 'salve', True, 0),
    ('binder', fawn, mint, brass, 'owl', 'library', True, 0),
]


def letter(x, y, c=rose):
    b(ink,x-7,y-4,x+7,y+4)
    b(cream[4],x-6,y-3,x+6,y+3)
    l(cream[2],x-6,y-2,x,y+1,x+6,y-2)
    b(c[2],x-1,y,x+1,y+2)
    dot(brass[3],x,y)


def feather(x, y, hue, wind):
    l(hue[0],x,y+7,x+wind+8,y,w=2)
    for i in range(7):
        u=x+i+round(i*wind/6)
        l(hue[2],u,y+6-i,u+2,y+6-i)
        l(hue[4],u,y+5-i,u+1,y+4-i)


def head(i, hair, hue, cap, age):
    rise=[0,0,1,1,0,-1][i]
    oval(0,20,12,12,hair)
    face(0,23,hair,i==5,age==1)
    fringe(hair,14)
    if age==1 and cap=='earflaps':
        p(hair[1],-10,25,0,30,10,25,7,36,1,39,-7,35)
        l(silver[3],-8,29,-3,27,0,29,4,27,9,29,w=2)
        l(silver[2],-5,32,1,36,5,33)
    if cap=='cap':
        oval(0,12,14,8,rose)
        b(rose[1],-12,13,12,16)
        b(brass[3],-11,13,11,13)
        p(night[0],-12,15,11,15,15,18,1,19,-7,17)
        l(oak[3],-8,16,9,16,13,17)
        letter(0,10)
        feather(9,6,cream,rise)
    elif cap=='kerchief':
        p(hue[0],-12,19,-10,8,-5,6,8,6,12,14,12,19,6,14,-5,14)
        p(hue[2],-11,17,-9,9,-2,6,8,8,10,15,2,12,-6,13)
        l(hue[4],-9,11,-5,8,4,8)
        for x in (-7,-2,3,8):dot(cream[3],x,11)
        oval(-12,16,4,4,hue)
        for x in [-3,5]:
            g.d.arc((g.ox+x-3,g.oy+20,g.ox+x+3,g.oy+26),0,359,g.col(brass[2]))
        l(cream[4],-1,22,2,22)
    elif cap=='archer':
        p(teal[0],-15,19,-9,9,6,3,15,15,11,18)
        p(mint[2],-12,16,-7,10,6,4,11,14)
        l(leaf[3],-15,18,-4,14,14,15,w=2)
        feather(-17,5,scarlet,rise)
        gem(-8,14,3,brass)
    elif cap=='leather':
        oval(0,12,12,8,oak)
        l(fawn[3],0,5,0,12,w=2)
        for sign in [-1,1]:
            oval(11*sign,19,4,7,oak)
            oval(5*sign,14,6,5,brass)
            oval(5*sign,14,5,4,sea)
            l(cream[4],sign*5-2,14,sign*5,12)
        b(cream[3],-1,14,1,15)
    elif cap=='crown':
        for x in range(-12,13,6):
            gem(x,12+abs(x)//3,4 if x else 6,ice if x else brass)
            dot(cream[4],x,10+abs(x)//3)
        for s in [-1,1]:
            l(ice[2],s*11,17,s*14,11,s*19,9,s*14,18,w=2)
            gem(s*12,28+rise,2,brass)
    elif cap in ('fur','earflaps'):
        oval(0,12,12,8,hue)
        oval(1,8,4,4,cream)
        for x in (-12,12):oval(x,18,3,7,cream)
        for x in range(-10,13,4):oval(x,14,4,3,cream)
        gem(1,14,3,ice if cap=='earflaps' else rose)
    elif cap=='ears':
        for x in (-9,9):
            oval(x,11,6,7,fawn)
            oval(x,10,3,4,rose)
        for x in range(-9,12,4):oval(x,14,4,3,fawn)
        oval(1,15,3,2,night)
    elif cap=='chef':
        for x in (-7,1,8):oval(x,11-1*(x==1),7,6,cream)
        b(cream[3],-10,12,11,16)
        b(mint[2],-10,16,11,17)
        gem(6,15,3,scarlet)
    elif cap=='fungus':
        oval(0,15,18,6,cream)
        p(leaf[0],-18,14,-9,6,0,4,10,6,18,14,13,16,-13,16)
        p(mint[2],-16,14,-10,8,0,4,9,6,16,14)
        for x in (-13,-6,0,8,13):
            oval(x,8+(abs(x)//3),2,2,ice)
        feather(8,6,brass,rise)
    elif cap=='straw':
        oval(0,12,11,8,brass)
        l(rose[2],-11,11,11,11,w=3)
        oval(1,15,19,4,fawn)
        for x in [-12,-5,2,9]:l(oak[2],x,14,x-1,16)
        gem(-10,11,4,rose)
    elif cap=='owl':
        p(night[1],-15,14,-15,4,-6,8,0,6,8,8,15,3,15,15,8,17,-8,17)
        p(mint[1],-14,10,-13,7,-6,11,0,8,6,11,13,6,13,12,0,17)
        l(brass[2],-13,15,0,18,13,15,w=2)
        gem(0,12,4,brass)
        gem(0,12,2,mint)
        for x in [-4,5]:
            g.d.arc((g.ox+x-4,g.oy+19,g.ox+x+4,g.oy+27),0,359,g.col(brass[3]))
            l(ice[4],x-2,22,x,20)
        l(brass[2],-10,21,-9,31)
        gem(-9,31,2,rose)
    elif cap=='veil':
        p(iris[0],-14,17,-9,7,0,4,10,7,14,17,0,10)
        p(iris[2],-13,16,-8,7,0,4,7,7,13,16,0,10)
        for x in [-9,-5,0,5,9]:gem(x,12+abs(x)//2,3,brass)
        gem(0,10,5,ice)
        for x in [-12,12]:l(brass[2],x,15,x,33)


def resident(role,hair,coat,hem,cap,prop,robe,age,i):
    wind=[0,1,2,1,0,-1][i]
    sway=[0,0,-1,-1,0,0][i]
    short=age<0
    for x in (-5,5):boot(x)
    if short:g.oy+=4
    if prop in ('mail','oar','salve','shell','wool','mirror'):
        for side in (-1,1):
            for j in range(4):
                oval(side*(9+j)+wind//2,20+j*5,4,5,hair)
            gem(side*12,37,3,hem)
    if prop in ('kite','flag'):
        p(hem[1],-2,32,-22,29+wind,-26,33+wind,-21,34+wind,-25,38+wind,-11,36,-3,39)
        l(hem[3],-4,33,-17,31+wind,-23,33+wind)
    g.oy+=sway
    body(coat,hem,True,robe)
    if prop=='mail':
        l(oak[0],8,34,-9,47,w=4)
        l(oak[3],8,34,-9,47,w=2)
        b(oak[1],-16,41,-4,52)
        b(oak[3],-15,42,-5,47)
        gem(-10,47,2,brass)
    sleeve(-11,38,coat)
    sleeve(11,37+wind,coat,-1)
    head(i,hair,hem,cap,age)
    x,y=13,41+wind
    if prop=='mail':
        letter(11,39+wind)
        oval(7,42+wind,3,2,skin)
    elif prop=='oar':
        l(oak[0],x-3,52,x+7,17,w=5)
        l(oak[3],x-3,52,x+7,17,w=2)
        p(oak[0],16,26,16,14,22,8,26,15,21,26)
        l(brass[2],18,24,22,12,22,18,20,22,w=3)
        l(cream[3],15,26,20,27)
        oval(12,43,3,3,skin)
    elif prop in ('hammer','staff','flag'):
        x=16
        l(oak[0],x,56,x,18,w=4)
        l(brass[2],x,53,x,18)
        if prop=='hammer':
            b(night[0],10,15,24,26)
            b(blue[2],11,16,23,25)
            b(snow[3],11,16,24,18)
            gem(16,21,4,brass)
        elif prop=='staff':
            gem(16,19,5,brass)
            gem(16,19,3,ice)
            l(mint[3],16,17,20,9+wind,24,8+wind,w=2)
        else:
            p(rose[1],16,18,29,20+wind,24,25,29,30+wind,16,29)
            gem(21,23+wind,3,brass)
        oval(14,y,3,3,skin)
    elif prop=='kite':
        x=20+wind
        l(cream[3],10,42,x,23)
        gem(x,23,10,rose)
        l(brass[4],x-8,23,x+8,23)
        l(brass[4],x,14,x,32)
        gem(x,23,4,sea)
    elif prop=='shell':
        for j in [-6,-3,0,3,6]:
            oval(10+j,y-3+abs(j)//2,3,6,iris)
            l(snow[4],10,y+3,10+j,y-5)
        oval(10,y+1,3,3,ice)
    elif prop=='wool':
        oval(5,y,8,8,rose)
        for j in [-3,0,3]:l(cream[3],3+j,y-5,9+j,y+2)
        l(rose[3],10,y+4,19,y+10,18,y+14)
    elif prop=='pot':
        oval(1,44,12,7,night)
        oval(1,41,13,4,silver)
        oval(1,41,10,3,scarlet)
        for u in [-6,-2,4]:dot(leaf[4],u,41)
        for u in [-4,3]:
            l(cream[3],u,38,u+1+wind,36,u,33+wind//2)
    elif prop=='lute':
        oval(-4,45,9,8,oak)
        oval(-4,45,5,5,brass)
        o(night[0],-4,45,3)
        l(oak[0],-2,44,18,26,w=5)
        l(cream[3],-8,49,18,26)
        oval(17,27,4,3,oak)
        oval(9,35,3,3,skin)
    elif prop=='library':
        y=39+wind//2
        p(oak[0],-12,y,-2,y+2,11,y,12,y+10,0,y+12,-12,y+9)
        p(cream[3],-12,y-2,-1,y,10,y-2,11,y+5,0,y+8,-11,y+5)
        l(oak[2],0,y,0,y+7)
        l(oak[2],-10,y+1,-3,y+2)
        l(oak[2],2,y+3,8,y+1)
        l(rose[2],-1,y+4,0,y+12,2,y+13,w=2)
        oval(-10,y+8,3,2,skin)
        oval(10,y+8,3,2,skin)
        l(oak[1],9,y+4,19,y-11,w=2)
        feather(15,y-9,ice,wind//2)
    elif prop=='mirror':
        l(brass[2],14,44,19,25+wind,w=3)
        oval(19,25+wind,7,9,brass)
        oval(19,25+wind,5,7,sea)
        l(snow[4],17,26+wind,21,22+wind)
    else:
        b(brass[2],9,33+wind,16,38+wind)
        oval(12,41+wind,7,6,ice)
        l(cream[4],8,40+wind,10,38+wind)
        gem(13,42+wind,2,rose)


def cat(i):
    t=[0,1,3,2,0,-1][i]
    for x in [-7,4]:
        oval(x,61,4,1,cream)
    l(charcoal[0],7,58,14,55,18+t,47,16+t,43,w=5)
    l(charcoal[2],7,57,14,54,18+t,47,16+t,43,w=3)
    oval(16+t,43,2,2,cream)
    oval(0,54,11,7,charcoal)
    oval(-4,55,5,5,cream)
    b(rose[2],-10,50,3,52)
    gem(-4,53,2,brass)
    y=44+t//2
    for x in [-11,2]:
        p(charcoal[1],x-4,y-4,x-2,y-11,x+4,y-5)
        dot(rose[3],x-2,y-8)
    oval(-4,y,10,8,charcoal)
    for x in [-9,-2]:
        l(brass[4],x-1,y+1,x+1,y+1)
        if i!=3:l(leaf[4],x,y,x,y+2)
    for x in [-7,-4]:oval(x,y+4,2,1,cream)
    dot(rose[3],-6,y+3)


def main():
    proof=Image.new('RGBA',(72*6,72*7),'#2a3940')
    for index,entry in enumerate(FOLK+[('cat',)]):
        canvas=Image.new('RGBA',(432,72))
        for i in range(6):
            frame=Image.new('RGBA',(72,72))
            g.ox,g.oy=35,0
            g.d=ImageDraw.Draw(frame)
            if entry[0]=='cat':cat(i)
            else:resident(*entry,i)
            frame=outline(frame)
            bounds=frame.getbbox()
            assert bounds[0]>0 and bounds[1]>0 and bounds[2]<71 and bounds[3]==64,(entry[0],bounds)
            canvas.alpha_composite(frame,(72*i,0))
            if i in (0,2,5):proof.alpha_composite(frame,((index%2*3+(0,2,5).index(i))*72,index//2*72))
        canvas.save(F/('ten_'+entry[0]+'.png'))
    folder=BASE/'checks/ten'
    folder.mkdir(exist_ok=True,parents=True)
    proof.resize((1296,1512),Image.Resampling.NEAREST).save(folder/'cast.png')


if __name__=='__main__':
    main()
