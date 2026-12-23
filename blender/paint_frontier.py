"""16 texels/metre, hand-set paths. The old town and trail centres are read-only sources."""
from pathlib import Path
import math, random
import numpy as np
from PIL import Image, ImageDraw

B=Path(__file__).resolve().parent
OUT=B/'frontier_art'
OUT.mkdir(exist_ok=True)
MODELS=B.parent/'assets/models'
N=2048
def point(x,z):return (round(N/2+x*16),round(N/2+z*16))
def col(s):return tuple(bytes.fromhex(s))
def swatches(s):return list(map(col,s.split()))
def tone(rgb,v):return tuple(max(0,min(255,c+v)) for c in rgb)

# Bank limits correspond to actual collision seams in landscape.gd.
LANDS={
 'Vale':(14,20,'537e40 688e43 577d3b 799d4a 578738 46764b','ad7b4d b78353 cf965d e3b278 e0b678','f0c44c eceabb f29446 ed672c', '286886 2b8794 2a7786 469c99 23697c',
 [[(-3,0),(-10,-1),(-18,-3),(-26,-2),(-34,-3),(-42,-3)],[(10,3),(18,3),(25,5),(32,4),(42,3)],[(0,9),(0,16),(0,22),(4,25),(14,25),(20,23),(20,19)],[(-26,18),(-26,24),(-18,26),(-6,24),(0,22)],[(-26,15),(-26,9),(-23,4),(-26,-2),(-29,-9),(-28,-16)],[(25,5),(25,1),(25,-6),(23,-17),(16,-20),(7,-19),(0,-21),(-10,-19),(-20,-22),(-28,-16)],[(18,3),(21,7),(20,14)],[(8,-3),(11,-3),(16,-6),(18,-13),(16,-20)], [(-5,7),(-11,10),(-18,9),(-23,4)],[(30,4),(32,8),(32,12)]]),
 'Stream':(3,9,'2e5842 3b6749 344f45 415e3f 527441 34583b','604f46 715b4b 856857 8d8065 a19379','63bee0 92fff1 d097ef ffe987','1a446a 21537b 2b7386 388893 214d72',
 [[(-38,15),(-32,14),(-28,17),(-20,16),(-10,13),(-4,14),(0,15)],[(0,12),(9,14),(14,17),(20,16),(20,9)],[(20,2),(20,-3),(24,-7),(30,-9),(38,-9)],[(0,-1),(9,-3),(14,-5),(20,-3)],[(0,-10),(-8,-8),(-16,-10),(-22,-8),(-32,-7)],[(-10,-8),(-15,-16),(-22,-21),(-28,-19),(-29,-12)],[(28,-8),(30,-16),(24,-21),(14,-21),(10,-14),(5,-11)],[(-3,1),(-8,-1),(-17,-1),(-24,-4),(-32,-7)],[(20,16),(27,13),(32,19),(28,22)]]),
 'Breeze':(-10,-4,'9ca243 c0ac4e a3983e daa954 bbae5b 82a053','a35c37 c28245 e3a257 eeba68 f5ce7d','ffe381 f5e4bd df6240 e86d2b','3c7286 579096 67a9af 73babb 31667a',
 [[(-49,6),(-36,6),(-28,4),(-22,6),(-16,11),(-5,11),(3,8),(10,5),(19,7),(26,5),(34,5),(46,6)],[(-16,10),(-17,1),(-17,-5)],[(-17,-9),(-17,-14),(-23,-16),(-29,-18),(-35,-24)],[(-17,-14),(-8,-15),(-2,-13),(9,-13),(17,-13),(25,-15),(31,-11)],[(10,6),(10,-4)],[(26,5),(26,12),(24,18),(19,24),(12,26),(3,23),(-4,20),(-9,16),(-9,11)],[(-10,17),(-20,18),(-28,21),(-36,17),(-35,10),(-36,6)],[(34,5),(31,0),(31,-3)],[(30,-14),(32,-21),(22,-25),(13,-23)],[(3,8),(2,1),(-5,-1),(-10,2),(-17,1)]]),
 'Grotto':(-4,4,'23374a 283e53 264650 344459 253653 254d55','38445e 4b4c6b 505175 666086 7e84a3','5dd5f5 80ffe5 b993fa e298d0','18254c 183460 215078 246586 173962',
 [[(-42,12),(-34,12),(-28,14),(-21,16),(-15,14),(-8,14),(0,13),(10,13),(18,16),(28,12),(42,11)],[(-24,15),(-25,10),(-24,3)],[(-24,-4),(-24,-10),(-19,-14),(-13,-12),(0,-10),(12,-13),(24,-11),(32,-15)],[(-29,14),(-30,19),(-24,24),(-12,21),(-8,14)],[(0,13),(0,5)],[(24,14),(24,3)],[(24,-12),(24,-4)],[(0,-22),(0,-5)],[(14,14),(12,22),(19,24),(25,19),(28,13)]])
}

def make_land(name,info):
    rng=random.Random(6409+len(name)*82+ord(name[0]))
    left,right,soil,path,bloom,water,paths=info
    base,lane,petals,stream=map(swatches,[soil,path,bloom,water])
    im=Image.new('RGB',(N,N),base[0]);d=ImageDraw.Draw(im)
    cold=name in ('Grotto','Stream')
    # Grass is deliberately quantised. Two-scale tufts catch the low sun.
    for count,hi in [(5800,87),(39700,18)]:
        for _ in range(count):
            x,y=rng.randrange(N),rng.randrange(N)
            w=rng.randint(3,hi)
            d.ellipse((x-w,y-w//2,x+w,y+w//2),rng.choice(base))
    for i in range(141000):
        x,y=rng.randrange(N),rng.randrange(N)
        c=tone(rng.choice(base),rng.choice([-24,19,39]))
        d.line((x,y,x+2,y),c)
        if i%5==0:
            d.line((x+1,y,x+1,y-2),c)
            d.point((x+3,y-1),c)
    for _ in range(1280):
        x,y=rng.randint(254,1794),rng.randint(392,1656)
        p=rng.choice(petals)
        for j in range(rng.randint(5,22)):
            u,v=x+rng.randint(-25,25),y+rng.randint(-14,14)
            d.line((u,v,u,v-3),tone(base[2],-15))
            d.line((u,v-2,u+1,v-2),p)
    for route in paths:
        for a,b in zip(route,route[1:]):
            x,y=point(*a);u,v=point(*b)
            ds=math.hypot(u-x,v-y)
            for k in range(round(ds)):
                m,n=round(x+(u-x)*k/ds),round(y+(v-y)*k/ds)
                for q in range(12):
                    r1,r2=int(rng.gauss(0,9.7)),int(rng.gauss(0,8.4))
                    c=rng.choice(lane[:3] if abs(r1)+abs(r2)>19 else lane[1:])
                    h=rng.randint(1,5)
                    d.ellipse((m+r1-h,n+r2-h//2,m+r1+h,n+r2+h//2),c)
    # Staggered flagstones, with chips and a shared northwest rim highlight.
    for route in paths:
        for a,b in zip(route,route[1:]):
            x,y=point(*a);u,v=point(*b)
            ds=math.hypot(u-x,v-y)
            for k in range(0,round(ds),8):
                m,n=round(x+(u-x)*k/ds),round(y+(v-y)*k/ds)
                if rng.random()<(.38 if cold else .73):continue
                m+=rng.randint(-8,8);n+=rng.randint(-5,5)
                w=rng.randint(3,7);h=rng.randint(2,5)
                c=rng.choice(lane[2:])
                c=tone(c,rng.randint(-18,22))
                d.rounded_rectangle((m-w,n-h,m+w,n+h),2,c,tone(c,-42))
                d.line((m-w+2,n-h+1,m+w-2,n-h+1),tone(c,33))
    if name in ('Vale','Stream'):
        town=name=='Vale'
        old=Image.open(MODELS/('town_ground_Meadow.png' if town else 'glen_Glen.png')).convert('RGB')
        z,x=np.mgrid[-768:768,-768:768]/16.
        dist=np.maximum(abs(x)-(13 if town else 4.4),abs(z)-(10 if town else 19))
        if town:dist=np.minimum(dist,np.maximum(abs(x)-4,abs(z+8)-8))
        # Pixel dither in seam only, never resample a single original pixel.
        mask=Image.fromarray((dist<np.random.default_rng(221).uniform(0,1.6,dist.shape)).astype('uint8')*255)
        im.paste(old,(256,256),mask)
    lo,hi=point(0,left)[1],point(0,right)[1]
    d.rectangle((0,lo,N,hi-1),stream[1])
    for i in range((hi-lo)*82):
        x,y=rng.randrange(N),rng.randrange(lo,hi)
        d.line((x,y,x+rng.randrange(2,24),y),rng.choice(stream))
    for y in [lo,hi-1]:
        for x in range(0,N,3):
            r=rng.randint(2,7)
            c=rng.choice(swatches('45606a 455956 746759 767963' if name!='Grotto' else '31435d 53638c 2a304c 425179'))
            d.ellipse((x-r,y-r,x+r,y+r),c,tone(c,-21))
            d.line((x-r+1,y-r+1,x+r-1,y-r+1),tone(c,19))
    im.save(OUT/('Frontier'+name+'.png'))

def make_mat(name,theme,mode):
    rng=random.Random(117+sum(map(ord,name)))
    colors=swatches(theme)
    im=Image.new('RGB',(64,64),colors[1]);d=ImageDraw.Draw(im)
    for y in range(64):
        row,v=divmod(y,8)
        for x in range(64):
            tile,u=divmod(x+(row%2)*8,16)
            if mode=='vertical':tile,u,row,v=y//16,y%16,x//8,x%8
            i=1+((row*17+tile*39)%7)%2
            if mode in ['rock','tiles']:
                if mode=='tiles':u%=8
                if v==0 or u==0 or ((v==1 or v==7) and (u==1 or u==(7 if mode=='tiles' else 15))):i=0
                elif v==1 or u==1:i=3
                elif v==7 and u%3:i=1
            elif mode in ['wood','vertical']:
                if v==0 or (u==0 and (tile+row)%3==0):i=0
                elif v==1 or ((u//5+v+row*3)%12==1):i=3
            elif mode=='stitch':
                if (x%16 in (0,1,14,15)) or y%16 in (0,1):i=0
                elif (x+y)%7 in (1,3):i=3
            elif mode=='metal':
                i=3 if y%8==0 else (1 if y%8>=5 else 2)
            else:i=rng.choice((1,1,2,1,2,2,0,3))
            d.point((x,y),tone(colors[i],rng.choice((-8,0,0,0,0,7))))
    if mode=='turf':
        for i in range(280):
            x,y=rng.randrange(64),rng.randrange(64)
            c=rng.choice(colors)
            d.line((x,y,x+3,y),c)
            if i%5==0:d.line((x+1,y,x+1,y-2),c)
    im.save(OUT/('Six'+name+'.png'))
PALETTE={
 'Chestnut':('4e2b25 955034 bb7142 d9915b','wood'),
 'Posts':('392733 613a2a 805033 a9683e','vertical'),
 'Larch':('7a3e2b c0753a d39147 f7c371','wood'),
 'Basalt':('373747 616172 817672 a49783','rock'),
 'Mist':('2b2d46 514c67 605d86 8186ad','rock'),
 'Sandstone':('644333 967050 af8264 d4aa7b','rock'),
 'Sun':('737034 949d3f b5b450 e0c662','turf'),
 'Clover':('335531 597539 689341 9cbe63','turf'),
 'Lichen':('22374c 22565c 337477 58a092','turf'),
 'Copper':('632d2c a85321 d08c3b f5ce79','metal'),
 'Glass':('57a699 84e2be b7f8d5 fff7b9','metal'),
 'Azure':('20587d 4599b1 7cd8e9 cef0ff','metal'),
 'Slate':('203b4b 2c5465 376b72 5a8c8a','tiles'),
 'Rufous':('431f38 943238 a74437 d97843','tiles'),
 'Plaster':('85604d dab983 e8cc9a f8deac','turf'),
 'Sail':('a55637 e6c58a efd7a6 ffebc6','stitch'),
 'Poppy':('891e24 d13824 e95729 f69346','metal'),
 'Sky':('535085 807bc7 9882d6 c6b2fa','metal'),
 'Wheat':('8e5b16 de8627 f7bb43 ffe996','metal'),
 'Ivory':('ba9074 ecdabc edd7ae ffe9c0','metal'),
 'Lamp':('e04e1b f8961a ffcc48 fff9ac','metal'),
}
def valley():
    # A second scale of farming below the observatory. The river has the
    # same winding centre line as the little wooden bridges in the world.
    rng=random.Random(4905)
    farm=swatches('688248 7c9c53 849753 c5a84c 92ac53 729748 909a3f bca153 879649')
    blue=swatches('367880 468996 4c8998 6fa6b6 72b4b2')
    im=Image.new('RGB',(1536,512),farm[0])
    d=ImageDraw.Draw(im)
    for row in range(-3,17):
        for i in range(-1,42):
            x=i*43+row%2*16+rng.randint(-4,4)
            y=row*43
            y+=int(13*math.sin(x/42))
            w,h=rng.randrange(37,60),rng.randrange(35,57)
            d.rectangle((x,y,x+w,y+h),rng.choice(farm))
            for n in range(0,w,4):
                d.line((x+n,y,x+n,y+h),tone(im.getpixel((min(1535,max(x+n,0)),min(511,max(0,y)))),11))
    for q in range(6900):
        x,y=rng.randrange(1536),rng.randrange(512)
        d.ellipse((x-3,y-2,x+3,y+2),tone(im.getpixel((x,y)),rng.choice((13,-19))))
    for x in range(1536):
        t=x/8-96
        y=512-round((16+4*math.sin(t*.22)+1.82*math.sin(t*.47+.76))*8)
        r=round(19+6*math.cos(t*.55)+4*math.sin(t*.31))
        d.line((x,y-r-8,x,y+r+8),rng.choice(farm[:3]))
        d.line((x,y-r-3,x,y+r+3),rng.choice(swatches('b7a977 97ac67 dac383')))
        d.line((x,y-r,x,y+r),blue[1])
        for q in range(6):
            v=rng.randint(-r,r)
            d.line((x-4,y+v,x,y+v),rng.choice(blue))
    im.save(OUT/'SixValley.png')
    for name,theme in [('Gneiss','253b42 405258 546164 647069 807f72 918b77'),
                       ('Shard','252649 312e53 414069 4d507b 5f5582 666895'),
                       ('Dune','694643 89594a 9e7259 b48261 c18d63 dbad6c')]:
        shades=swatches(theme)
        im=Image.new('RGB',(64,64),shades[2]);d=ImageDraw.Draw(im)
        for i in range(134):
            x,y=rng.randrange(64),rng.randrange(64)
            w,h=rng.randrange(4,26),rng.randint(2,10)
            k=rng.randrange(1,5)
            for a,b in ((x,y),(x-64,y),(x,y-64),(x-64,y-64)):
                d.polygon([(a,b),(a+w,b-2),(a+w-2,b+h-1),(a+1,b+h+1)],shades[k])
                d.line((a,b,a+w-3,b-2),shades[k+1])
                if i%3==0:d.line((a,b+h,a+w//2,b+h-1),shades[k-1])
        im.save(OUT/('Six'+name+'.png'))

if __name__=='__main__':
    valley()
    for key,info in LANDS.items():make_land(key,info)
    for name,pair in PALETTE.items():make_mat(name,*pair)
    print('Painted',len(LANDS),'landscapes and',len(PALETTE),'material textures')
