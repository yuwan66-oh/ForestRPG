"""Draw six miniature landscapes directly on an indexed-scale sea chart.
No source art or fonts needed. Coordinates are shared with ui/itinerary.gd.
"""
from math import cos, sin, pi, sqrt
from pathlib import Path
from random import Random
from PIL import Image, ImageDraw

TARGET = Path(__file__).resolve().parents[1] / 'assets/ui/seven/world.png'
R = Random(70481)
W, H = 396, 239
CANVAS = Image.new('RGB', (W, H), '#122735')
p = ImageDraw.Draw(CANVAS)
DARK = '#132232'
OCHRE = '#cf8949'
GOLD = '#ffc964'
PAPER = '#fff0b8'
MINT = '#9ffadd'


def line(points, c, w=1):
    p.line(points, c, w)


def box(x, y, w, h, c):
    p.rectangle((x, y, x+w-1, y+h-1), c)


def dot(x, y, r, c):
    p.ellipse((x-r, y-r, x+r, y+r), c)


def spark(x, y, r, c):
    line([(x-r, y), (x+r, y)], c)
    line([(x, y-r-1), (x, y+r+1)], c)
    dot(x, y, 1, PAPER)


def coast():
    for y in range(H):
        for x in range(W):
            wave = cos(x*.032+cos(y*.082))+sin(y*.086+cos(x*.047))*.52
            k = int((wave+1.8)*1.55+R.random())
            p.point((x, y), (12+k*2, 34+k*3, 47+k*3))
    for t in range(20, H, 33):
        line([(0,t),(W,t)], '#254050')
    for t in range(16, W, 33):
        line([(t,0),(t,H)], '#254050')
    for i in range(630):
        x,y = R.randrange(W),R.randrange(H)
        line([(x,y),(x+R.randrange(1,6),y)], R.choice(['#254553','#1f424e','#16313f']))
        if i%14==0:
            line([(x-3,y+2),(x,y+1),(x+2,y+2),(x+5,y+1),(x+7,y+2)],'#40636b')
    for x,y,r in [(38,201,15),(299,184,17),(13,112,5),(142,88,10),(372,93,12),(220,107,7),(135,13,9),(48,218,5)]:
        pts = [(x-r,y),(x-r//3,y-r//3),(x+r//4,y-r//2),(x+r,y),(x+r//2,y+r//4),(x-r//2,y+r//4)]
        p.polygon(pts,'#23454b','#506467')
        for i in range(r//5):
            pine(x+i*5-r//4,y,4+i*2,['#284449','#415e55','#6b7855'])
    # A copper compass rose and parallel hairlines, beneath the UI overlays.
    cx,cy=340,189
    for r in [15,23,26]:
        p.ellipse((cx-r,cy-r,cx+r,cy+r),outline='#635f4a')
    for j in range(32):
        a=j*pi/16
        rad=28 if j%4==0 else 23
        line([(cx+19*cos(a),cy+19*sin(a)),(cx+rad*cos(a),cy+rad*sin(a))],'#8c7c55')
    for j in range(8):
        a=j*pi/4
        q=(cx+cos(a)*(32 if j%2==0 else 18),cy+sin(a)*(32 if j%2==0 else 18))
        for s in [-1,1]:
            p.polygon([(cx,cy),(cx+cos(a+s*.72)*6,cy+sin(a+s*.72)*6),q],
                      ['#b6955e','#786447'][s==1] if j%2==0 else '#5e6152')
    dot(cx,cy,5,DARK)
    dot(cx,cy,3,OCHRE)
    dot(cx-1,cy-1,1,PAPER)


def island(x,y,w,h,palette):
    s1,s2=R.random()*6.28,R.random()*6.28
    def edge(t):
        return 1+.10*sin(4*t+s1)+.05*sin(13*t+s2)+.025*cos(26*t+s1)
    for rad,drop,c in [(1.2,4,'#204557'),(1.18,4,'#234c60'),(1.12,5,'#1f3947'),(1.08,5,'#68b3b0'),
                       (1.04,5,'#285058'),(1,5,DARK),(1,4,palette[0]),(1,1,palette[1]),(.98,0,palette[2])]:
        pts=[]
        for j in range(101):
            a=2*pi*j/100
            k=edge(a)*rad
            pts.append((round(x+w*k*cos(a)), round(y+h*k*sin(a)+drop)))
        p.polygon(pts,c)
    for i in range(int(w*h*.31)):
        t=R.random()*6.28
        k=R.uniform(.35,.93)*edge(t)
        X=round(x+cos(t)*k*w)
        Y=round(y+sin(t)*k*h)
        line([(X,Y),(X+R.randrange(1,4),Y)],R.choice(palette[1:]))


def peak(x,y,w,h,cold):
    a,b,c,d=('#41486b','#637a9d','#aecbe7','#ebf8fc') if cold else ('#23354e','#454a6c','#8174aa','#85bcc7')
    ridge=[(x-w,y),(x-w*.44,y-h*.55),(x,y-h),(x+w*.37,y-h*.61),(x+w,y)]
    p.polygon(ridge,b,a)
    p.polygon([(x,y-h),(x-2,y-h*.43),(x+4,y-h*.53),(x-1,y),(x+w,y)],a)
    p.polygon([(x-w*.41,y-h*.56),(x,y-h),(x+w*.45,y-h*.53),(x+2,y-h*.68),
               (x+2,y-h*.52),(x-3,y-h*.71),(x-w*.45,y-h*.38)],c)
    line([(x-w*.57,y-h*.44),(x,y-h),(x+4,y-h+5)],d,2)
    for j in range(5):
        X=x-R.randrange(4,w)
        Y=y-R.randint(0,4)
        line([(X,Y),(X+R.randint(0,3),Y-4)],b if j%2 else a)


def pine(x,y,h,pal):
    line([(x,y),(x,y-h//2)],DARK)
    for j in range(3):
        t=y-h+int(h*j*.19)
        w=max(1,int(h*(.16+j*.066)))
        b=t+int(h*.53)
        p.polygon([(x,t),(x+w,b),(x-w,b)],pal[0])
        line([(x-w+1,b-2),(x,t),(x+w-1,b-2)],pal[1])
        line([(x-w+1,b-2),(x,t)],pal[2])
    dot(x,y-h,0,pal[2])


def grove(x,y,r,pal):
    box(x-1,y-r,2,r,DARK)
    for i in range(7):
        X=x+R.randint(-r+2,r-2)
        Y=y-r+R.randint(-r,0)
        rad=R.randint(2,r-1)
        dot(X,Y,rad,pal[0])
        dot(X-1,Y-1,rad-1,pal[1])
        p.arc((X-rad,Y-rad,X+rad,Y+rad),197,310,pal[2])


def house(x,y,r):
    box(x-r,y-r,r*2,r+1,'#733e30')
    box(x-r+1,y-r,r*2-2,r,'#e2b870')
    box(x,y-r,r,r,'#b27950')
    box(x+1,y-r+1,2,3,GOLD)
    box(x-3,y-4,3,5,DARK)
    box(x+r-3,y-r*2+2,3,6,'#784841')
    p.polygon([(x-r-2,y-r),(x-r+2,y-r*2),(x+r-2,y-r*2),(x+r+2,y-r)],'#ab4532',DARK)
    line([(x-r-1,y-r-1),(x-r+2,y-r*2),(x+r-2,y-r*2)],'#ff9454')
    for i in range(2,r-1,3):line([(x-r+2,y-r-i),(x+r-1,y-r-i)],'#cf5e35')


def crystal(x,y,h,c):
    p.polygon([(x,y),(x-3,y-h*.63),(x+1,y-h),(x+3,y-h*.65),(x+2,y-2)],c)
    line([(x-2,y-h*.65),(x+1,y-h),(x+2,y-h*.65)],PAPER)
    line([(x,y-h+2),(x+1,y-2)],MINT)


def town():
    x,y=94,128
    island(x,y,55,22,['#514638','#938048','#668655','#95ae5f'])
    for j in range(15):
        X=x+R.randrange(-36,38)
        grove(X,y-R.randrange(4,15),R.randrange(4,8),['#23453a','#487342','#adc750'])
    line([(x-40,y+11),(x-13,y+7),(x+24,y+9),(x+44,y+5)],'#e9c16a',5)
    for i,j,r in [(-19,-5,8),(20,-2,9),(1,-3,13),(-27,9,7),(31,8,6)]:house(x+i,y+j,r)
    p.ellipse((x-9,y+4,x+10,y+12),'#389fad',PAPER,2)
    line([(x,y+7),(x,y-4)],'#b7ecf5',3)
    dot(x,y-4,3,PAPER)
    for i in [-1,1]:
        line([(x,y-3),(x+4*i,y-5),(x+7*i,y+2)],'#c5f8ff')
        grove(x+39*i,y+4,6,['#254743','#61883a','#c6da67'])
        spark(x+14*i,y+6,1,GOLD)


def trail():
    x,y=55,46
    island(x,y,46,17,['#284042','#447065','#336058','#5b8870'])
    for j in range(23):
        X=x+R.randrange(-35,35)
        pine(X,y+R.randint(-9,4),R.randrange(10,25),['#15333c','#206057','#47a072'])
    for i in [-1,1]:
        box(x+10*i-2,y-15,6,19,'#657571')
        box(x+10*i-3,y-16,6,20,'#829484')
        box(x+10*i-3,y-16,2,20,'#ccc88c')
        for j in range(2):box(x+10*i-3,y-9+j*6,6,1,'#465554')
    p.arc((x-13,y-26,x+13,y-1),180,360,'#aac0a0',6)
    p.arc((x-12,y-26,x+12,y-1),180,360,'#ece6a2')
    spark(x,y-20,3,MINT)
    line([(x-32,y+6),(x-13,y+4),(x+12,y+11),(x+34,y+3)],'#64d6e6',4)
    line([(x-32,y+4),(x-13,y+3),(x+12,y+9),(x+34,y+2)],'#99f7e6')
    for i in range(-3,12,2):box(x-6,y+i,11,2,'#a57044'); box(x-5,y+i,9,1,'#cb9459')
    for i in [-1,1]:
        for j in range(3):
            X=x+i*(18+j*6)
            box(X,y-1,1,6,PAPER)
            p.pieslice((X-4,y-5,X+4,y+4),180,360,['#5af1e8','#8ac5ff','#ae7cfa'][j])
        spark(x+20*i,y-13,1,MINT)



def cavern():
    x,y=188,46
    island(x,y,48,19,['#263346','#40516b','#52507a','#54719a'])
    for i,j,w,h in [(-8,0,19,34),(10,0,21,32),(-25,1,16,24),(27,1,17,19)]:
        peak(x+i,y+j,w,h,False)
    dot(x,y-13,12,DARK)
    box(x-12,y-14,25,15,DARK)
    p.arc((x-16,y-29,x+16,y+7),175,360,'#695186',4)
    dot(x,y-13,7,'#ffddfd')
    dot(x+3,y-15,6,DARK)
    p.ellipse((x-33,y-3,x+32,y+10),'#45609e','#80cfed',2)
    for j in range(0,11,3):
        w=R.randint(2,5)
        line([(x-w,y+j-1),(x+w,y+j-1)],'#f3b9ff')
    for side in [-1,1]:
        for i in range(5):
            crystal(x+side*(15+i*5),y+R.randint(2,7),R.randint(7,21),['#a274ea','#5cbde5'][i%2])
        spark(x+19*side,y-20,2,'#d8befe')


def windmill():
    x,y=252,137
    island(x,y,55,20,['#574c48','#be8959','#c6ae60','#ffe37d'])
    for i in range(5):
        pine(x-36+R.randint(-6,9), y+R.randint(-9,6), R.randint(9,18), ['#37554b','#738746','#bcba51'])
    for i in range(70):
        X=x+R.randrange(-30,35)
        Y=y+R.randrange(-10,13)
        line([(X,Y),(X+2,Y-3)],'#f8d35c')
        dot(X+2,Y-3,0,PAPER)
    for ox,oy,k in [(21,-1,.68),(-6,5,1)]:
        X=x+ox
        Y=y+oy
        p.polygon([(X-10*k,Y),(X-6*k,Y-26*k),(X+6*k,Y-26*k),(X+10*k,Y)],'#f8d594','#844838')
        p.polygon([(X+3*k,Y),(X+1*k,Y-26*k),(X+6*k,Y-26*k),(X+10*k,Y)],'#be8959')
        p.polygon([(X-9*k,Y-25*k),(X,Y-34*k),(X+9*k,Y-25*k)],'#a64132','#7a3b2f')
        box(X-3,Y-6,4,7,'#593435')
        cy=Y-int(24*k)
        for n in range(4):
            a=.49+n*pi/2
            tip=(X+cos(a)*21*k,cy+sin(a)*21*k)
            line([(X,cy),tip],'#6d4538',2)
            line([(X+cos(a)*8*k,cy+sin(a)*8*k),tip],PAPER,int(4*k))
            line([(X+cos(a-.23)*8*k,cy+sin(a-.23)*8*k),(tip[0]+sin(a)*2,tip[1]-cos(a)*2)],OCHRE)
        dot(X,cy,2,'#553235')
        dot(X,cy,1,GOLD)


def ridge():
    x,y=328,48
    island(x,y,52,22,['#394b67','#88aed0','#abbee1','#fffbff'])
    for X,w,h in [(-11,22,38),(15,25,41),(-27,19,20),(30,17,24)]:
        peak(x+X,y-2,w,h,True)
    for side in [-1,1]:
        for j in range(6):
            pine(x+side*(16+4*j), y+R.randint(1,8),R.randint(10,25),['#1e3552','#6193ae','#def8ff'])
    for j in range(4):
        box(x-17+j*2,y+8-3*j,35-j*4,3,'#7179a4')
        box(x-17+j*2,y+8-3*j,35-j*4,1,'#ddf3ff')
    box(x-10,y-26,21,25,'#465179')
    for i in [-1,1]:
        box(x+9*i-2,y-25,5,24,'#96afd1')
        box(x+9*i-3,y-25,2,24,'#cbb983')
        box(x+9*i-3,y-25,6,3,'#e7f5ff')
    p.polygon([(x-13,y-26),(x,y-37),(x+13,y-26)],'#304668','#f8fafc')
    line([(x-13,y-26),(x,y-37),(x+13,y-26)],'#fffafa',2)
    dot(x,y-15,10,GOLD)
    dot(x,y-15,9,'#24467d')
    for j in range(12):
        a=j*pi/6
        dot(x+round(cos(a)*8),y-15+round(sin(a)*8),0,PAPER)
    line([(x-4,y-19),(x,y-15),(x+6,y-20)],GOLD)
    dot(x,y-15,1,PAPER)
    spark(x,y-38,2,PAPER)
    for j in range(14):
        dot(x+R.randint(-44,43),y+R.randint(-37,-5),R.randint(0,1),'#bfdfff')


def port():
    x,y=166,200
    island(x,y,61,19,['#704438','#b76f44','#d69244','#ffbc58'])
    for i in range(8):
        X=x+R.randint(-44,42)
        grove(X,y-R.randint(4,9),R.randint(4,7),['#8e4b36','#e4672e','#ffb641'])
    house(x+19,y-4,8)
    house(x-12,y-8,8)
    p.polygon([(x-37,y-2),(x-22,y-7),(x+27,y-2),(x+40,y+7),(x+12,y+15),(x-48,y+9)],'#386884')
    for i in range(40):
        X=x+R.randint(-33,29)
        Y=y+R.randint(-1,10)
        line([(X,Y),(X+R.randint(1,4),Y)],R.choice(['#fd9d56','#80cad3','#fcdfac']))
    x-=29
    y+=1
    p.polygon([(x-9,y),(x-5,y-27),(x+6,y-27),(x+9,y)],'#f7c881','#85403a')
    for h in (0,14):
        box(x-7,y-h-4,15,5,'#bf4936')
    box(x-7,y-33,15,11,'#70373b')
    box(x-5,y-32,11,8,'#fff6b6')
    box(x-9,y-23,19,2,OCHRE)
    p.polygon([(x-9,y-33),(x,y-42),(x+9,y-33)],'#d84627',OCHRE)
    line([(x+7,y-30),(x+40,y-32)],'#e8b45b')
    spark(x,y-28,3,PAPER)
    for X,Y in [(x+30,y+5),(x+60,y+7)]:
        line([(X,Y),(X,Y-15)],'#562d2b')
        p.polygon([(X+1,Y-17),(X+2,Y-4),(X+10,Y-5)],PAPER)
        p.polygon([(X-1,Y-11),(X-1,Y-4),(X-7,Y-4)],'#ffc669')
        p.polygon([(X-10,Y-3),(X+11,Y-3),(X+7,Y+1),(X-6,Y+1)],'#a6462a')
        line([(X-8,Y+2),(X+6,Y+2)],'#ffda7d')


if __name__ == '__main__':
    coast()
    for landscape in [trail, cavern, ridge, town, windmill, port]:
        landscape()
    for x,y in [(11,79),(245,31),(277,79),(350,134),(103,85),(225,180),(42,182),(270,215),(74,221),(106,17)]:
        spark(x,y,1,'#b69866')
    TARGET.parent.mkdir(exist_ok=True,parents=True)
    CANVAS.save(TARGET)
