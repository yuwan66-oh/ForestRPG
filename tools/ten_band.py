"""Six itinerant players. Front performance and directional walking poses."""
from PIL import Image, ImageDraw
import draw_folk as g
from draw_folk import (F, BASE, p, b, o, l, dot, oval, gem, outline, face, boot,
                       fringe, body, sleeve, oak, ink, brass, silver, teal, skin, leaf,
                       cream, auburn, scarlet, night, plum, ice)
from ten_folk import rose, mint, snow, iris, fawn, sea, charcoal, feather

PLAYERS=[
    (auburn, leaf, fawn, False),
    (night, cream, mint, False),
    (fawn, iris, rose, True),
    (silver, sea, snow, True),
    (charcoal, scarlet, brass, False),
    (rose, snow, iris, True),
]


def hat(k,i,hair,trim):
    d=[0,1,1,0,-1,-1][i]
    if k==0:
        oval(-3,11,14,7,leaf)
        b(leaf[0],-15,13,14,15)
        l(brass[3],-12,11,0,13,12,11,w=2)
        feather(-13,6,scarlet,d)
        gem(8,13,3,rose)
    elif k==1:
        l(trim[2],-12,15,-3,11,5,11,12,14,w=2)
        for j in range(3):
            l(leaf[0],9+j,15,13+j*3,5+j*2+d,w=4)
            l(leaf[3],10+j,14,13+j*3,6+j*2+d,w=2)
        gem(11,14,3,cream)
        for a in [-1,1]:gem(11*a,28+d,2,teal)
    elif k==2:
        for j in range(-3,4):
            oval(j*4,12-abs(j),3,4,rose if j%2 else cream)
            dot(brass[4],j*4,11-abs(j))
        l(brass[1],-12,13,-3,15,4,15,12,13)
        gem(0,16,2,iris)
    elif k==3:
        oval(0,10,13,6,sea)
        l(ice[1],-14,15,-3,11,14,15,w=5)
        l(brass[3],-14,13,-3,9,14,13,w=2)
        gem(-4,12,3,ice)
        p(silver[1],-10,27,-3,32,9,27,7,36,-3,40,-10,35)
        l(silver[3],-9,29,-3,28,7,30,w=2)
        l(cream[2],-8,34,-2,37,3,35)
        for a in [-1,1]:gem(11*a,27+d,2,brass)
    elif k==4:
        oval(-7,8,6,5,hair)
        l(scarlet[1],-13,16,0,12,12,16,w=5)
        l(scarlet[4],-12,15,0,11,12,15)
        gem(1,13,3,brass)
        p(scarlet[2],-10,11,-19,4+d,-16,13,-24,19+d,-12,17)
        l(cream[3],-22,18+d,-16,15)
    else:
        oval(1,11,13,7,snow)
        b(iris[2],-12,11,13,16)
        oval(-11,16,5,6,cream)
        oval(12,16,4,5,cream)
        for j in (-1,0,1):
            gem(7*j,11,3 if j else 5,ice if j else brass)
            dot(cream[4],j*7,10)
        for j in range(3):dot(brass[4],12+j*2,13-j*3+d)


def instrument(k,i,walking):
    d=[0,-2,-2,0,2,1][i] if not walking else 0
    if k==0:
        oval(-5,43,11,9,oak)
        oval(-5,42,9,7,brass)
        l(oak[0],-2,43,17,29,w=5)
        l(brass[2],0,42,18,29,w=3)
        oval(-3,42,3,3,charcoal)
        l(cream[3],-10,46,21,26)
        for j in range(3):gem(16+2*j,27-2*j,1,brass)
        oval(-9+d,42,3,3,skin)
        oval(9,37-d,3,3,skin)
    elif k==1:
        y=38 if walking else 29
        l(oak[0],0,y,23,y+6+d,w=4)
        l(brass[4],0,y-1,24,y+5+d)
        for j in (2,7,15,19):dot(ink,j,y+(j*(6+d))//23)
        l(scarlet[2],21,y+5+d,24,y+12+d,w=2)
        oval(5,32 if not walking else 41,3,3,skin)
        oval(14,y+5+d,3,3,skin)
        l(leaf[3],-10,35,0,29 if not walking else 38,w=4)
    elif k==2:
        p(oak[0],-6,31,-9,39,-4,53,10,53,19,29,5,33)
        p(iris[0],-5,34,-5,41,-1,50,9,50,15,32,5,36)
        for j in range(6):l(cream[3],j*3-3,35-abs(j-2),j*2-2,50)
        l(brass[2],-7,31,-8,40,-2,52,10,52,18,29,6,34,-5,31,w=3)
        l(brass[4],9,50,16,32,5,35)
        gem(17,28,3,ice)
        oval(-4+d,43,3,3,skin)
        oval(9+d,39-d,3,3,skin)
    elif k==3:
        oval(5,49,10,9,oak)
        oval(5,38,8,7,oak)
        p(oak[2],1,37,12,38,11,48,-1,48)
        l(night[0],6,43,15,16,w=4)
        oval(16,15,4,4,oak)
        l(cream[3],3,54,16,18)
        l(ink,0,41,-1,44,0,45)
        l(ink,10,44,11,46,9,47)
        l(oak[0],-15,43+d,18,40+d,w=3)
        l(brass[4],-15,43+d,18,40+d)
        oval(-11+d,43+d,3,3,skin)
        oval(12,31+d,3,3,skin)
    elif k==4:
        b(scarlet[0],-13,40,13,52)
        b(scarlet[2],-11,42,11,51)
        for x in range(-10,11,4):l(brass[1],x-2,44,x,51,x+2,45)
        l(brass[4],-12,51,12,51,w=2)
        oval(0,41,14,5,oak)
        oval(0,40,12,4,cream)
        for side in [-1,1]:
            y=34+d*side*2 if not walking else 33
            l(oak[0],12*side,42,4*side,y,w=3)
            l(brass[3],12*side,42,4*side,y)
            oval(13*side,41,3,3,skin)
            oval(4*side,y,2,2,brass)
    else:
        for side in [-1,1]:
            x=13*side
            y=34+d*side
            l(brass[2],x,y,x,y+9,w=3)
            l(cream[4],x-1,y,x-1,y+8)
            oval(x,y+9,3,3,skin)
            for j in range(-1,2):
                gem(x+j*4,y-2+abs(j)*2,3,brass if j else ice)
                dot(cream[4],x+j*4-1,y-3+abs(j)*2)


def draw(k,i,walking):
    frame=Image.new('RGBA',(72,72))
    g.ox,g.oy=35,0
    g.d=ImageDraw.Draw(frame)
    hair,cloth,trim,robe=PLAYERS[k]
    if walking:
        for side in (-1,1):
            j=(i+(3 if side<0 else 0))%6
            dx=[0,5,9,5,0,-4][j]
            g.oy=[0,0,0,-1,-3,-3][j]
            boot(dx-3)
        g.oy=[0,-1,0,0,-1,0][i]
        g.ox+=1
    else:
        boot(-5)
        boot(5)
        g.oy=[0,0,-1,-1,0,0][i]
    if k in (1,2,5):
        for side in (-1,1):
            for a in range(4):
                oval(side*(9+a)+([0,1,2,1,0,-1][i] if not walking else -a),19+a*5,4,5,hair)
            gem(12*side,35,3,trim)
    body(cloth,trim,True,robe)
    sleeve(-11,37,cloth)
    sleeve(11,37,cloth,-1)
    oval(0,20,12,12,hair)
    face(2 if walking else 0,23,hair,i==5 and not walking,k==3)
    fringe(hair,14)
    hat(k,i,hair,trim)
    instrument(k,i,walking)
    return outline(frame)


def main():
    proof=Image.new('RGBA',(72*6,72*6),'#243840')
    for k in range(6):
        strip=Image.new('RGBA',(72*12,72))
        for j in range(12):
            frame=draw(k,j%6,j>=6)
            bounds=frame.getbbox()
            assert min(bounds[:2])>=1 and bounds[2]<71 and bounds[3]==64,(k,j,bounds)
            strip.alpha_composite(frame,(72*j,0))
            if j%2==0:proof.alpha_composite(frame,(72*(j//2),72*k))
        strip.save(F/f'ten_song{k}.png')
    folder=BASE/'checks/ten'
    folder.mkdir(exist_ok=True,parents=True)
    proof.resize((1296,1296),Image.Resampling.NEAREST).save(folder/'ensemble.png')


if __name__=='__main__':main()
