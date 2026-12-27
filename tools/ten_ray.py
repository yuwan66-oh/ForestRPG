"""A sky ray carrying the lost mail. Draw 48 discrete poses from joint
positions, wing ribs, scales and pennants. No rasters or resampling inputs.
"""
from math import cos,sin,pi,tau
from pathlib import Path
from random import Random
from PIL import Image,ImageDraw,ImageFilter

ROOT=Path(__file__).resolve().parents[1]
W,H=320,256
MAIL=ROOT/"assets/characters/boss/ten_ray.png"

def pose(row,frame):
    t=frame*tau/8
    spell,dive,awaken,weak,wave=(row==i for i in range(1,6))
    hot=awaken or wave
    rng=Random(717)
    img=Image.new('RGBA',(W,H))
    pen=ImageDraw.Draw(img)
    def palette(colors):
        return ["#"+v for v in colors.split()]
    dark,shadow,indigo,blue,turq,ice,glint=palette(
        "180f2b 2d1744 53306b 9a477e d7657b ffa676 fff5c1" if hot else
        "0e132e 162149 23406b 29679b 2eabb4 76e3cd e7fff4")
    plum,copper,gold,honey,pale=palette("532331 a14b36 e28941 ffcb66 fff6c1")
    red,rose,frost=palette("a62f48 f15a55 fffefa")
    cx=172
    cy=119+round(2*sin(t)+13*dive+9*weak-8*spell-5*wave)
    if weak:
        dark,shadow,indigo,blue,turq,ice,glint=palette("15182a 232237 423451 6a5c78 8c7f95 a59eac d7c9bb")
        red,rose,honey,pale=palette("612d43 984758 be8d62 e4c5a0")
    def disk(x,y,r,c,ry=None):
        ry=r if ry is None else ry
        pen.ellipse((x-r,y-ry,x+r,y+ry),fill=c)
    def poly(c,*path):pen.polygon([(round(x),round(y)) for x,y in path],fill=c)
    def line(c,w,*path):
        pen.line([(round(x),round(y)) for x,y in path],fill=c,width=w,joint="curve")
    def star(x,y,r,c):
        poly(c,(x-r,y),(x-r*.24,y-r*.28),(x,y-r*1.52),(x+r*.24,y-r*.28),
             (x+r,y),(x+r*.24,y+r*.28),(x,y+r*1.52),(x-r*.24,y+r*.28))
    def jewel(x,y,w,c):
        for menu,prop in [(dark,1.28),(honey,1.04),(plum,.76),(c,.61)]:
            k=w*prop
            poly(menu,(x-k,y),(x,y-k*1.34),(x+k,y),(x,y+k*1.34))
        line(pale,1,(x-w*.34,y),(x,y-w*.54))
    def bell(x,y,s):
        disk(x,y,6*s,plum,9*s)
        disk(x,y,5*s,gold,8*s)
        disk(x,y,4*s,honey,6*s)
        disk(x-1,y-1,2*s,pale,4*s)
        for sign in [-1,1]:
            line(copper,2,(x-6*s,y+sign*5*s),(x+6*s,y+sign*5*s))
            line(honey,1,(x-5*s,y+sign*5*s-1),(x+5*s,y+sign*5*s-1))
        line(rose,2,(x,y+8*s),(x-4*s,y+16*s))
    tilt=round(5*sin(t-.4))
    # Long tapering tails and a copper-pennant bridle.
    for band in [0,1,2]:
        trail=[]
        for i in range(57):
            u=i/56
            x=135-118*u+(13-11*band)*u+7*sin(5*u+t)*u*(1-u)
            y=cy-3+u*[-44,6,37][band]+sin(8*u-t+band)*u*(13 if not weak else 5)
            trail.append((x,y))
        x,y=trail[-1]
        for j,col in enumerate([[dark,copper,gold],[dark,blue,ice],[plum,red,rose]][band]):
            for i in range(56):
                line(col,round((11 if band==1 else 7)*(1-i/77))+2-j*2,*trail[i:i+2])
        if band==1:
            poly(turq,(x+8,y),(x-9,y-9),(x-6,y),(x-10,y+9))
            jewel(x+5,y,5,ice)
        elif band==0:
            bell(x,y,.85)
        else:
            poly(rose,(x+6,y),(x-5,y+9),(x,y),(x-4,y-9))
        for j in range(7,54,13):
            a,b=trail[j]
            disk(a,b,2,honey)
        if band!=1:
            for i in range(3):
                a,b=trail[20+i*10]
                star(a,b+9,3,ice if i!=1 else pale)
    # Each fan folds around a different pectoral joint. Distinct tip travel,
    # thickness and rib paths keep the opposite wings out of phase.
    def wing(sign):
        far=sign<0
        spread=(.88 if far else .98)+(.054 if not weak else .013)*cos(t+.3*sign)
        rake=4*sin(t+sign*.49)
        if weak:spread=.39 if far else .62;rake=-9
        if spell:spread=.98 if far else .86;rake=26
        if wave:spread=.99 if far else .92;rake=22
        if dive:spread=.53 if far else .58;rake=-44
        if awaken:spread=.98 if far else 1.;rake=-5
        def pt(u,v):
            # v from trailing to leading edge. The tip curls independently.
            center=(153 if far else 155)+u*((-31 if far else -52)+rake)+9*sin(pi*u)
            center+=u**1.7*(10*sin(t+2.9*u+sign))
            width=(76 if far else 79)*(1-u)**.79
            x=center+width*(v*2-1)
            y=cy+sign*(6+spread*u*(110 if far else 113))
            y+=sin(v*3)*3+u*(1-u)*13*cos(t+v)-u*u*sign*7
            if weak:y+=u*24
            return x,y
        def ribbon(lo,hi,c,a=0,b=1):
            path=[pt(a+(b-a)*i/27,lo) for i in range(28)]
            poly(c,*path,*[pt(a+(b-a)*i/27,hi) for i in reversed(range(28))])
        ribbon(0,1,dark)
        ribbon(.015,.98,indigo)
        ribbon(.21,.81,blue)
        ribbon(.31,.77,shadow)
        ribbon(.88,.95,turq)
        ribbon(.95,.98,glint)
        ribbon(.77,.793,honey)
        ribbon(.045,.112,turq)
        ribbon(.025,.045,ice)
        for i in range(6):
            u=.03+i*.125
            x,y=pt(u,0)
            x2,y2=pt(u+.09,.15)
            a,b=pt(u+.08,.32)
            poly(shadow,(x-13,y+sign*11),(x+6,y-5*sign),(a,b),(x2,y2))
            line(ice,2,(x-11,y+sign*10),(x+4,y),(a,b))
            line(turq,2,(x-7,y+sign*9),(x2,y2))
        for v in [.16,.235,.805]:
            path=[pt(j/26,v) for j in range(25)]
            line(turq if v!=.235 else gold,1,*path)
        for j in range(6):
            u=.07+.13*j
            for k in range(2):
                a=pt(u,.17+k*.42)
                b=pt(u+.16,.52+k*.25)
                line(blue if k==0 else turq,2,a,b)
            a,b=pt(u+.06,.834)
            disk(a,b,2,glint)
        for _ in range(75):
            u,v=rng.uniform(.1,.95),rng.uniform(.21,.73)
            x,y=pt(u,v)
            disk(x,y,rng.choice([.6,1.,1.3]),rng.choice([turq,blue,ice,honey]))
        path=[pt(u,v) for u,v in [(.82,.53),(.62,.36),(.48,.57),(.31,.36),(.22,.57)]]
        line(gold,1,*path)
        for j,(x,y) in enumerate(path):
            star(x,y,3+(j%3)*1.1,honey)
            disk(x,y,1,pale)
        x,y=pt(.52,.53)
        size=.75 if dive or weak else 1.
        disk(x,y,13*size,indigo)
        disk(x,y,12*size,honey)
        disk(x+2,y,10*size,shadow)
        disk(x+7,y-4,3,ice)
        star(x+3,y+1,6,glint)
        for v,w,c in [(.32,4,copper),(.42,3,honey),(.62,2,pale)]:
            x,y=pt(.74,v)
            x1,y1=pt(1.,.5)
            line(c,w,(x,y),(x1,y1))
        for u in [.11,.38,.68]:
            x,y=pt(u,.91)
            jewel(x,y,4,rose if hot else ice)
    wing(-1)
    # Finlets cresting the back.
    for i in range(6):
        x,y=110+16*i,cy-18-round(11*sin(pi*i/6))
        h=10+(i%3)*4+2*sin(t-.2*i)
        poly(dark,(x+13,y+11),(x,y-h),(x-12,y-h*1.1),(x-9,y+10))
        poly(blue,(x+10,y+10),(x-1,y-h+3),(x-11,y-h+2),(x-5,y+6))
        line(turq,2,(x-10,y-h+1),(x-1,y-h+3),(x+8,y+4))
    # Broad lips turn up for the spell and droop for the exhausted pose.
    nose=cy+(10 if dive or weak else (-7 if wave or spell else 1))
    for i in [-1,1]:
        x,y=231,nose+i*10
        u=-16 if i<0 else 5
        end_y=y+i*(19+6*sin(t+i))+u+23*weak
        poly(dark,(x,y-i*14),(279,y+i*6),(294,end_y),(276,end_y+3),(263,y+i*12),(238,y+i*19))
        poly(indigo,(x,y-i*12),(277,y+i*7),(292,end_y),(278,end_y+2),(264,y+i*10),(240,y+i*16))
        line(turq,4,(x+3,y),(269,y+i*8),(288,end_y))
        line(ice,2,(x-1,y),(269,y+i*9),(292,end_y))
        line(gold,2,(x+3,y+i*15),(265,y+i*12),(277,end_y+2),(289,end_y))
    body=[(66,cy),(96,cy-16),(156,cy-32),(194,cy-36),(232,nose-25),(260,nose-15),(266,nose-5),
          (257,nose+10),(241,nose+20),(211,cy+32),(183,cy+39),(149,cy+32),(87,cy+11)]
    poly(dark,*body)
    poly(indigo,*[(x+(1 if x<200 else -1),y+(2 if y<cy else -2)) for x,y in body])
    poly(blue,(72,cy-1),(105,cy-17),(170,cy-32),(213,nose-26),(253,nose-13),
         (216,nose-9),(167,cy-2),(70,cy+6))
    poly(ice,(123,cy+18),(176,cy+21),(212,nose+16),(237,nose+13),(261,nose),
         (253,nose+10),(218,nose+26),(184,cy+36))
    poly(glint,(170,cy+26),(222,nose+17),(250,nose+10),(219,nose+24),(184,cy+33))
    for j in range(7):
        x,y=177+j*7,cy+23-j
        line(turq,1,(x,y),(x+7,y+6))
    for j in range(32):
        x,y=rng.uniform(119,221),cy+rng.uniform(-22,14)
        disk(x,y,rng.choice([1,1,2]),rng.choice([turq,ice,glint]))
    # A rolled leather harness and one large glass eye.
    path=[(138,cy-31),(174,cy-19),(190,cy+3),(201,cy+24),(218,cy+25)]
    for c,r in [(dark,10),(copper,8),(honey,4),(red,2)]:line(c,r,*path)
    wing(1)
    poly(indigo,(112,cy+12),(130,cy-8),(174,cy-14),(215,nose+10),(201,cy+21),(159,cy+28))
    for j in range(7):
        x,y=99+15*j,cy+7+(j%2)*4
        line(turq,3,(x-11,y-11),(x-4,y-6),(x+6,y-4))
        line(ice,2,(x-10,y-11),(x-4,y-7))
    for j in range(4):
        x,y=134+j*12,cy+13+j%2*3
        line(blue,3,(x-8,y-6),(x,y),(x+4,y+13))
    for i in range(3):
        x=158+i*15
        jewel(x,cy-10+4*i,6 if i==1 else 4.9,rose)
    for i in range(4):
        x=200+i*4
        line(ice if i%2==0 else turq,2,(x,nose-7+i),(x+6,nose+2+i))
    disk(232,nose-7,14,dark,12)
    disk(232,nose-7,11,gold,10)
    disk(232,nose-7,9,honey,8)
    disk(233,nose-8,7,dark)
    disk(235,nose-6,3,turq)
    disk(236,nose-10,3,frost)
    disk(230,nose-4,1,pale)
    if weak:
        disk(232,nose-10,14,indigo,12)
        line(honey,2,(221,nose-3),(234,nose+1),(245,nose-5))
    line(glint,3,(210,nose-22),(237,nose-17),(248,nose-13))
    line(ice,2,(242,nose+4),(250,nose+1),(262,nose-5))
    line(dark,2,(226,nose+8),(240,nose+9),(256,nose+2))
    line(turq,2,(223,nose+11),(240,nose+12))
    # Copper circlet with horn, a red satchel and the sealed envelope.
    for dx,h in [(189,16),(203,27),(214,13)]:
        x,y=dx,cy-27
        poly(plum,(x-5,y+4),(x-9,y-h),(x+6,y+2))
        line(honey,3,(x-1,y),(x-8,y-h))
        star(x-8,y-h,3,gold)
    line(copper,7,(177,cy-25),(214,cy-25),(228,nose-19))
    line(honey,3,(177,cy-26),(214,cy-26),(228,nose-20))
    jewel(203,cy-24,8,turq)
    line(plum,7,(199,cy-8),(207,cy+20),(221,cy+33))
    line(honey,3,(199,cy-8),(207,cy+20),(221,cy+33))
    jewel(218,cy+30,5,rose)
    x,y=192+tilt,cy+32
    line(copper,2,(206,cy+12),(x,y))
    for w,h,c in [(15,11,plum),(14,10,rose),(13,8,red),(11,7,honey),(10,6,pale)]:
        pen.rectangle((x-w,y-h,x+w,y+h),fill=c)
    line(copper,2,(x-10,y-5),(x,y+2),(x+10,y-5))
    disk(x,y+1,3,red)
    # Towing beacon and light-gathering filaments.
    for i in [-1,1]:
        points=[]
        for j in range(24):
            n=j/23
            points.append((247+55*n+9*sin(4.7*n),nose+9+i*n*(29+13*cos(4*n+t))+i*6+3*sin(n*8-t)+24*n*weak))
        line(copper,3,*points)
        line(honey,1,*points)
        x,y=points[-1]
        star(x,y,3,pale)
    x,y=245+tilt,nose+52+3*cos(t)
    line(plum,2,(232,nose+17),(242,nose+31),(x,y-4))
    line(honey,1,(232,nose+18),(243,nose+31),(x+1,y-4))
    bell(x,y,1.2)
    if wave or spell:
        for j in range(10):
            a=j*tau/10+t
            x,y=243+cos(a)*51,nose+sin(a)*58
            star(x,y,3+(j%3),ice if j%3==1 else pale)
    if awaken:
        for j in range(25):
            x=44+((29*j+frame*26)%208)
            y=27+((31*j-frame*25)%200)
            star(x,y,2+(j%3),pale)
    alpha=img.getchannel('A')
    border=Image.new("RGBA",img.size,dark)
    border.putalpha(alpha.filter(ImageFilter.MaxFilter(3)))
    border.alpha_composite(img)
    x,y,r,b=border.getbbox()
    assert 0<x and 0<y and r<W and b<H,(row,frame,x,y,r,b)
    return border

def hatchling():
    """A second, much smaller pixel grid for the adventuring companion."""
    strip=Image.new("RGBA",(48*8,40))
    for i in range(8):
        f=Image.new("RGBA",(48,40))
        d=ImageDraw.Draw(f)
        a=i*tau/8
        tip=12+round(7*sin(a))
        ink,fin,blue,cold,gold,paper="#221e42","#245595","#2599bb","#88fbfd","#ffb336","#fff6c2"
        d.line([(3,15+round(4*cos(a))),(8,17+round(3*cos(a))),(11,21),(20,20)],blue,2)
        d.line([(2,14+round(4*cos(a))),(5,15+round(4*cos(a)))],gold,2)
        d.polygon([(14,18),(14,tip),(11,tip-2),(19,tip),(29,16),(25,20)],fin)
        d.polygon([(15,tip+1),(20,tip+2),(25,16),(19,14)],cold)
        d.line([(26,17),(35,17),(39,14),(44,13)],gold,2)
        d.line([(31,22),(37,23),(42,21)],gold,2)
        d.ellipse((12,15,39,24),paper)
        d.ellipse((13,14,38,22),blue)
        d.rectangle((20,14,34,15),cold)
        d.ellipse((31,16,35,20),ink)
        d.rectangle((32,16,33,17),paper)
        d.line([(36,21),(39,21)],ink)
        k=39-tip
        d.polygon([(13,19),(25,20),(22,k),(16,k+1),(10,k+2),(14,k-3)],fin)
        d.line([(10,k+2),(19,k),(24,21)],cold,2)
        d.line([(13,20),(19,20),(22,23)],gold)
        d.point((17,23),paper)
        d.line([(28,23),(28,27)],ink)
        d.rectangle((25,26,31,30),gold)
        d.rectangle((26,27,30,29),paper)
        d.line([(26,27),(28,29),(30,27)],"#d1424c")
        mask=f.getchannel("A").filter(ImageFilter.MaxFilter(3))
        edge=Image.new("RGBA",f.size,ink)
        edge.putalpha(mask)
        edge.alpha_composite(f)
        strip.paste(edge,(48*i,0))
    strip.save(ROOT/"assets/characters/folk/ten_little.png")


def main():
    hatchling()
    out=Image.new("RGBA",(W*8,H*6))
    contact=Image.new("RGB",(W*2,H*3),"#444364")
    for row in range(6):
        for i in range(8):
            im=pose(row,i)
            out.paste(im,(W*i,H*row))
            if i==2:contact.paste(im,(row%2*W,row//2*H),im)
    out.save(MAIL)
    folder=ROOT/"checks/ten"
    folder.mkdir(parents=True,exist_ok=True)
    contact.save(folder/"wing_study.png")
    print(MAIL,out.size,MAIL.stat().st_size)

if __name__=="__main__":
    main()
