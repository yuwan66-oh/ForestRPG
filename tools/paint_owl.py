"""Frost-crowned owl. Vector geometry is rasterized on the pixel grid per pose.

Draw every frame at native scale. No bitmap transformations, source image
reads or interpolation between different poses. Crown, cheeks, primary
feathers and grasping talons move about independent anchor points.
"""
from math import sin, cos, tau, hypot, pi
from pathlib import Path
from PIL import Image, ImageDraw

ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'assets/characters/boss/seven_owl.png'
W,H=352,268
dark='11152b'
gold='34213b 69404b a96145 d78a48 f6c56b fff2b7'.split()
iris='111631 35254c 804054 d36932 ffab31 fff485'.split()
moon='10182f 243255 525f89 8b95b8 c8c6d0 fff1df'.split()
wing='111a34 20375c 305984 4d89ad 86c2d4 c7ebef'.split()
white='232342 4a4e77 838aaa aac3d0 dae3e7 fff9e9'.split()
night='10132b 1c2549 2f4165 43628a 7aa8c3 acdada'.split()
rune='171835 18426a 247d97 22c2cc 79f5fa effff9'.split()
violet='1c1532 3f2559 603d89 9566bd c2a1fa efe5ff'.split()
wine='201833 422449 833455 b94b78 ff80a3 fff8e3'.split()
ice='151d3a 2d456e 5182ba 75c7df b5edff e5ffff'.split()


def pt(x,y):
    return (W//2+round(x),round(y))


def poly(color,*pts):
    pen.polygon([pt(*p) for p in pts],fill='#'+color)


def line(color,*pts,width=1):
    pen.line([pt(*p) for p in pts],fill='#'+color,width=width)


def dot(c,x,y):
    pen.point(pt(x,y),fill='#'+c)


def disc(c,x,y,r,h=None):
    if h is None:h=r
    pen.ellipse([pt(x-r,y-h),pt(x+r,y+h)],fill='#'+c)


def arc(c,x,y,r,start,stop,k=1):
    pen.arc([pt(x-r,y-r),pt(x+r,y+r)],start,stop,fill='#'+c,width=k)


def jewel(x,y,r,h,pal):
    poly(pal[0],(x-r-1,y),(x,y-h-2),(x+r+1,y),(x,y+h+2))
    poly(pal[2],(x-r,y),(x,y-h),(x+r,y),(x,y+h))
    poly(pal[4],(x-r,y),(x,y-h),(x,y+1))
    poly(pal[3],(x+r,y),(x,y+h),(x,y-1))
    line(pal[5],(x-r,y),(x,y-h),(x+r,y))
    dot(pal[5],x-1,y-1)


def bead(x,y,r,pal):
    disc(pal[0],x,y,r+1)
    disc(pal[2],x,y,r)
    if r>=2:disc(pal[4],x,y-1,r-1)
    dot(pal[5],x-1,y-1)


def feather(a,b,w,pal,mark=0,cut=0):
    # A lancet with an uneven vane. Small groups of pixels interrupt its edge.
    dx,dy=b[0]-a[0],b[1]-a[1]
    length=max(.001,hypot(dx,dy))
    ux,uy=-dy/length*w,dx/length*w
    def p(t,u):
        return a[0]+dx*t+ux*u,a[1]+dy*t+uy*u
    poly(pal[0],p(0,0),p(.19,-.86),p(.52,-1.03),p(.71,-.85),p(1.035,0),p(.64,.91),p(.39,1.05),p(.16,.76))
    poly(pal[2],p(0,0),p(.27,-.9),p(.51,-.94),p(.76,-.54),p(1.,0),p(.68,.66),p(.45,.91),p(.2,.82))
    poly(pal[3],p(.04,-.02),p(.33,-.88),p(.54,-.87),p(.73,-.53),p(1,0),p(.6,.11))
    poly(pal[1],p(.03,.13),p(.4,.52),p(.75,.36),p(.41,.17))
    line(pal[4],p(.11,-.03),p(.56,-.16),p(.95,0))
    line(pal[4],p(.39,-.78),p(.66,-.64),p(.83,-.34))
    if length>26:
        for j in range(3):
            t=.38+j*.116
            line(pal[2],p(t,-.69),p(t+.12,-.23))
            line(pal[3],p(t,.51),p(t+.11,.26))
        if cut%3:
            poly(pal[0],p(.66,.85),p(.54,.34),p(.71,.7))
        line(pal[4],p(.73,.5),p(.94,.12))
    if mark:
        ornament=gold if mark==1 else accent
        line(ornament[2],p(.58,-.87),p(.7,0),p(.58,.76),width=2)
        line(ornament[5],p(.57,-.81),p(.68,0),p(.57,.72))
        poly(ornament[3],p(.76,0),p(.79,-.22),p(.87,0),p(.79,.22))
        dot(ornament[5],*p(.8,0))
    elif w>=5:
        poly(pal[5],p(.82,-.28),p(.78,-.14),p(.98,0),p(.86,.1))


def train(x,y,arc,weak):
    for j in range(-5,6):
        span=abs(j)/5
        tip=(x+j*11+arc,y+(55 if weak else 88)-span*27)
        feather((x+j*3,y-15),tip,10 if j else 13,night if j%2 else accent,1+(j%2),j)
    for j in range(-3,4):
        feather((x+j*6,y-15),(x+j*12+arc*.4,y+(36 if weak else 57)-abs(j)*4),9,wing if j%2 else white,0,j)


def pinion(s,body,beat,flap):
    x,y=body
    weak=beat==4
    far=s>0
    # shoulder, wrist, longest outer primary and inner edge of the fan
    wx=79+5*flap
    wy=87+flap*9
    tipx=156
    tipy=100+flap*21
    endx,endy=63,196+flap*11
    if beat in (1,3,5):
        wy=62+flap*5
        wx=80+flap*4
        tipx=142
        tipy=24+flap*12
        endy=163+flap*13
        endx=73
    elif beat==2:
        wx=80 if far else 99
        wy=90+flap*9
        tipx=123 if far else 173
        tipy=(162 if far else 46)+flap*18
        endx=55 if far else 88
        endy=192+flap*7
    elif weak:
        wx=65
        wy=142+flap*4
        tipx=115
        tipy=204+flap*10
        endx,endy=51,228+flap*4
    tipx=min(tipx,163-s*x)
    base=(x+s*22,y-35)
    wrist=(x+s*wx,wy)
    def tip(t):
        return (x+s*(tipx*(1-t)+endx*t+16*sin(pi*t)),tipy*(1-t)+endy*t+20*sin(pi*t))
    def inner(t):
        return (wrist[0]*(1-t)+base[0]*t,wy*(1-t)+(base[1]+33)*t)
    def half(t,f):
        u=inner(t)
        v=tip(t)
        return (u[0]*(1-f)+v[0]*f,u[1]*(1-f)+v[1]*f)
    poly(night[1],base,wrist,half(.13,.86),half(.37,.92),half(.64,.92),half(.9,.91),inner(1))
    for j in reversed(range(13)):
        t=j/12
        feather(inner(t),tip(t),11.2-(3.*t),night if j%4 else mantle,1 if j%3 else 2,j)
    for j in reversed(range(11)):
        t=j/10
        feather(inner(t),half(t,.72 if j%2 else .79),10.3,accent if j%4==0 else mantle,0,j)
    for j in reversed(range(10)):
        t=j/9
        feather(inner(t),half(t,.51 if j%2 else .57),9.8,white if not weak else moon,1 if j%4==1 else 0,j)
    for j in range(6):
        t=j/6.
        feather((base[0]+s*(wx-22)*t,base[1]+(wy-base[1])*t),
                half(t,.35),12,mantle if j%2 else white,0,j)
    # The leading edge is inset with brass and articulated plates.
    joint=(x+s*(wx+11),wy+5)
    line(gold[0],base,(x+s*54,wy+4),joint,width=10)
    line(gold[3],base,(x+s*54,wy+4),joint,width=7)
    line(gold[5],base,(x+s*54,wy+2),joint,width=2)
    for j in range(3):
        t=(j+1)*.23
        pt1=(base[0]*(1-t)+joint[0]*t,base[1]*(1-t)+joint[1]*t)
        feather(pt1,(pt1[0]+s*29,pt1[1]-17+j*2),7,white)
    bead(*joint,10,gold)
    jewel(*joint,6,9,accent)
    for j in range(4):
        vx=joint[0]+s*(5+j*6)
        vy=joint[1]+(9-j*2 if not weak else 11+j)
        bead(vx,vy,2,gold)


def claw(x,y,s,dive,weak):
    dx=14 if dive else 0
    oval=(x+dx,y-(0 if not weak else 3))
    for i in range(-1,2):
        u=oval[0]+i*5
        ty=oval[1]-abs(i)*2
        line(gold[0],(x,y-17),(u,ty-4),(u+5,ty),(u+5,ty+5),width=6)
        line(gold[3],(x,y-16),(u,ty-6),(u+6,ty),width=4)
        line(gold[5],(u-1,ty-6),(u+6,ty))
        poly(night[0],(u+3,ty-2),(u+9,ty+1),(u+3,ty+10),(u+4,ty+4))
        line(ice[4],(u+5,ty+1),(u+8,ty+2),(u+5,ty+6))
    for j in [-1,0,1]:feather((x+j*3,y-38),(x+9*j,y-9-abs(j)*2),6,white if j==0 else mantle)


def medallion(x,y,phase,weak):
    bead(x,y,19,gold)
    disc(dark,x,y,16)
    arc(gold[3],x,y,14,18,168)
    arc(gold[4],x,y,14,192,358)
    for j in range(12):
        a=tau*j/12
        u,v=cos(a),sin(a)
        line(gold[5] if j%3 else accent[4],(x+u*11,y+v*11),(x+u*14,y+v*14),width=1 if j%3 else 2)
    if not weak:
        a=-.78+phase*.4
        line(gold[4],(x-6,y-4),(x,y),(x+11*cos(a),y+11*sin(a)),width=2)
    else:
        line(ice[3],(x-5,y-11),(x-1,y-5),(x-4,y+1),(x+7,y+15))
    jewel(x,y,5,6,accent)


def torso(x,y,phase,weak,dive):
    disc(dark,x,y,42,58)
    disc(night[2],x,y,41,55)
    disc(white[2],x+4,y-2,33,51)
    for j in reversed(range(5)):
        for k in range(-3,4):
            dx=k*(9-j*.39)
            dy=11*j-23-abs(k)*2
            n=(k+j)%3
            feather((x+dx,y+dy),(x+dx*1.23,y+dy+25-abs(k)),8,
                    (white if n else moon) if abs(k)<3 else mantle,0,j+k)
    for s in [-1,1]:
        for i in range(5):
            feather((x+s*(32-i*2),y-40+3*i),(x+s*(46-i*3),y+12+i*8),10,
                    mantle if i%2 else night,1 if i%2 else 0,i)
        claw(x+19*s+(14 if dive else 0),y+(65 if dive else 62)+s*4,s,dive,weak)
        # Two strings of beads under the fan of feathers.
        for j in range(9):
            t=j/8
            bead(x+s*(18+t*48),y-26-24*t+26*sin(pi*t),2,gold)
        bx=x+s*48
        by=y-14
        sway=4*sin(phase+s)
        line(gold[1],(bx,by),(bx+sway,by+43),width=2)
        for j in range(5):bead(bx+sway*j/5,by+8*j,2,gold)
        jewel(bx+sway,by+42,6,10,gold)
        jewel(bx+sway,by+42,3,6,accent)
        bead(bx+sway+1,by+56,2,gold)
    for j in reversed(range(3)):
        for k in range(-4,5):
            feather((x+k*6,y-62+6*j),(x+11*k,y-24+12*j-abs(k)*2),9,white if j!=1 else mantle,1 if j==1 else 0,k)
    medallion(x+4,y+9,phase,weak)
    jewel(x+4,y+36,6,11,gold)
    jewel(x+4,y+36,3,8,accent)


def eye(x,y,s,r,blink,beat):
    pal=iris if beat not in [3,5] else rune
    disc(dark,x,y,r+4)
    disc(gold[2],x,y,r+2)
    disc(night[0],x,y,r+1)
    arc(gold[4],x,y,r+3,10,160,2)
    if blink:
        disc(moon[1],x,y,r,r-1)
        line(moon[4],(x-s*r,y),(x,y+3),(x+s*r,y-3),width=2)
        line(gold[0],(x-s*r,y+2),(x,y+5),(x+s*r,y-2),width=2)
        return
    disc(pal[2],x+1,y+1,r-1)
    disc(pal[3],x+1,y+2,r-2)
    disc(pal[4],x+2,y+2,r-4)
    for i in range(13):
        a=i/13*tau
        line(pal[3+i%3],(x+1+(r-4)*cos(a),y+1+(r-4)*sin(a)),
             (x+1+(r-1)*cos(a),y+1+(r-1)*sin(a)))
    disc(night[0],x+3,y,r//2,r*2//3)
    disc(pal[0],x+4,y-1,r//3,r//2)
    disc('ffffff',x+1,y-3,2)
    dot(white[5],x+5,y+2)
    arc(pal[5],x+1,y,r-2,47,124,2)


def visage(x,y,beat,tick):
    weak=beat==4
    dive=beat==2
    x+=6+(11 if dive else 0)
    y+=13 if dive or weak else 0
    disc(dark,x,y,45,39)
    disc(mantle[2],x,y,43,38)
    for s in [-1,1]:
        # Long ear tufts, each with a blue inner vane.
        for j in range(4):
            feather((x+s*(17+j*5),y-9+j*3),
                    (x+s*(49+j*2),y-43+11*j+(30 if weak else 0)),9,
                    [night,mantle,ice,white][j],1 if j==1 else 0,j)
        for j in range(6):
            feather((x+s*19,y-16+4*j),(x+s*(51-4*j),y+11+6*j),8,
                    white if j%3 else moon,0,j)
    for k in range(-3,4):
        feather((x+k*5,y+5),(x+k*9+4,y+47-4*abs(k)),9,white)
    for s in [-1,1]:
        dx=6 if s<0 else 3
        ex=x+18*s+dx+(6 if dive else 0)
        ey=y+4+s*(5 if dive else -2)
        r=12 if s<0 else 10
        disc(moon[1],ex,ey,r+11,r+14)
        disc(white[4],ex,ey,r+9,r+12)
        for j in range(15):
            a=-pi*.57+j*.214
            u,v=s*cos(a),sin(a)
            feather((ex+u*13,ey+v*12),(ex+u*(r+13),ey+v*(r+15)),4.5,
                    moon if j%3 else white,0,j)
        eye(ex,ey,s,r,weak or (tick==5 and beat==0),beat)
        base=(x+5,y-2)
        tip=(x+s*52,y-26+12*int(weak)+s*6*int(dive))
        poly(night[0],base,(tip[0],tip[1]+2),(ex,y-20),(x+5,y-15))
        feather(base,tip,7.6,white,0,1)
        line(gold[4],(x+6,y-3),(ex,y-11),(tip[0],tip[1]+1),width=2)
        dot(white[5],*tip)
    bx=x+6+(7 if dive else 0)
    by=y+12
    poly(dark,(bx-9,by-3),(bx-2,by-11),(bx+8,by-3),(bx+2,by+18))
    if beat in [1,3,5]:
        poly(wine[2],(bx-6,by+3),(bx+7,by),(bx+2,by+18))
        line(gold[4],(bx-4,by+10),(bx+2,by+18),(bx+6,by+6),width=2)
    poly(gold[2],(bx-8,by-3),(bx-1,by-10),(bx+7,by-4),(bx+3,by+9))
    poly(gold[4],(bx-7,by-3),(bx-1,by-10),(bx+3,by+7))
    line(gold[5],(bx-6,by-3),(bx-1,by-9),(bx+4,by-3))
    # Five gilt spires with frozen star points. Tip broadens in phase two.
    cx=x+3
    for j in [-2,2,-1,1,0]:
        dx=j*13
        cy=y-23-abs(j)*3
        peak=y-57+abs(j)*6+(7 if weak else 0)
        poly(gold[0],(cx+dx-9,cy),(cx+dx-6,cy-15),(cx+dx*1.48,peak),
             (cx+dx+5,cy-12),(cx+dx+11,cy),(cx+dx,cy+11))
        poly(gold[3],(cx+dx-6,cy),(cx+dx*1.48,peak+3),(cx+dx+7,cy),(cx+dx,cy+9))
        line(gold[5],(cx+dx-6,cy),(cx+dx*1.48,peak+2),(cx+dx,cy+6))
        jewel(cx+dx*1.48,peak+2,3,5,accent)
        jewel(cx+dx,cy,6 if j else 10,8 if j else 14,accent)
    jewel(cx,y-21,4,8,gold)


def pose(beat,tick):
    global pen,accent,mantle
    phase=tick*tau/8
    flap=sin(phase)
    # idle / cast / dive / midnight / exhausted / stop time
    weak=beat==4
    dive=beat==2
    accent=[rune,rune,ice,violet,moon,wine][beat]
    mantle=[wing,wing,night,violet,night,violet][beat]
    img=Image.new('RGBA',(W,H))
    pen=ImageDraw.Draw(img)
    x=(21+flap*3) if dive else 0
    y=[141,135,143,133,169,133][beat]+sin(phase)*2.
    train(x-5,y+20,(-93 if dive else 9*cos(phase)),weak)
    for s in [1,-1]:pinion(s,(x,y),beat,flap)
    torso(x,y,phase,weak,dive)
    visage(x,y-62+sin(phase+.7)*2.,beat,tick)
    box=img.getbbox()
    assert box[0]>0 and box[1]>0 and box[2]<W and box[3]<H,(beat,tick,box)
    return img


def run():
    sheet=Image.new('RGBA',(8*W,6*H))
    for j in range(6):
        for i in range(8):
            sheet.alpha_composite(pose(j,i),(i*W,j*H))
    sheet.save(OUT,optimize=True)
    print('Frost owl',sheet.size,OUT.stat().st_size)


if __name__=='__main__':run()
