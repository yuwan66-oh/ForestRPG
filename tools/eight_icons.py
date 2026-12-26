"""Indexed, grid-drawn 32 px UI emblems. No external art or image API."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageColor, ImageFilter

OUT = Path(__file__).resolve().parents[1] / 'assets/ui/eight'
OUT.mkdir(parents=True, exist_ok=True)
PALETTES = [
    ('46212a','973736','ee7441','ffc463','fff6cc','bdffff'),
    ('271d52','463f92','617be7','68dffe','f8ffff','ffc18e'),
    ('14293a','16605b','16a482','76e3a3','ffffcc','ffb04e'),
    ('432447','813760','d15482','ffa497','fffae6','fee86d'),
    ('263146','545e80','8da6bf','d0e9ef','ffffff','ffc463'),
    ('572438','ab5535','e9952b','ffe169','ffffe6','8cfff7')
]


class Tile:
    def __init__(self, palette):
        self.i = Image.new('L',(32,32))
        self.d = ImageDraw.Draw(self.i)
        self.colors = PALETTES[palette]

    def finish(self):
        im = Image.new('RGBA', self.i.size)
        for shade, color in enumerate(self.colors,1):
            mask = self.i.point(lambda v: 255 if v==shade else 0)
            im.paste(ImageColor.getrgb('#'+color)+(255,), (0,0,32,32), mask)
        outline = self.i.filter(ImageFilter.MaxFilter(3)).point(lambda v: 255 if v else 0)
        bg = Image.new('RGBA', (32,32), (8,13,29,0))
        bg.putalpha(outline)
        return Image.alpha_composite(bg,im)

    def line(self, points, c, w=1):
        self.d.line(points, c, width=w)

    def poly(self, points, c, edge=None):
        self.d.polygon(points,c,edge)

    def box(self, x,y,w,h,c):
        self.d.rectangle((x,y,x+w-1,y+h-1),c)

    def orb(self,x,y,r,c=3):
        self.d.ellipse((x-r,y-r,x+r,y+r), c)
        self.d.ellipse((x-r+1,y-r+1,x+r-1,y+r-2), c+1)
        self.box(x-1,y-2,2,2,5)

    def star(self,x,y,r,c=4):
        self.poly([(x,y-r),(x+r//3,y-1),(x+r,y),(x+1,y+1),
                   (x,y+r),(x-1,y+1),(x-r,y),(x-r//3,y-1)],c)
        self.box(x-1,y-1,3,3,5)

    def blade(self,x,y,n):
        self.line([(x-5,y+5),(x,y)],2,4)
        self.line([(x-6,y+5),(x-1,y)],4,1)
        self.poly([(x-2,y-2),(x+n-5,y-n+1),(x+n,y-n),(x+n-1,y-n+5),(x+2,y+2)],3)
        self.line([(x-2,y-2),(x+n-5,y-n+1),(x+n,y-n)],5)
        self.line([(x,y),(x+n-2,y-n+2)],4,2)
        self.line([(x-5,y-4),(x+4,y+5)],2,3)
        self.line([(x-5,y-5),(x+5,y+5)],4,2)
        self.box(x-1,y-1,3,3,6)

    def shield(self):
        self.poly([(4,7),(16,3),(27,7),(24,21),(16,29),(7,21)],3)
        self.poly([(7,9),(16,5),(24,9),(22,19),(16,26),(9,19)],1)
        self.poly([(16,6),(24,9),(22,19),(16,26)],2)
        self.line([(4,7),(16,3),(27,7)],5,2)
        self.line([(7,21),(16,29),(24,21)],4,2)

    def leaf(self,x,y,n):
        self.poly([(x,y),(x-1,y-6),(x+3,y-n+3),(x+n,y-n),(x+n-3,y-2),(x+6,y+1)],3)
        self.line([(x,y),(x-1,y-6),(x+3,y-n+3),(x+n,y-n)],4)
        self.line([(x-3,y+4),(x+n-3,y-n+3)],5,2)

    def flame(self,x=0,y=0,c=4):
        self.poly([(x+7,y+13),(x+10,y+16),(x+14,y+9),(x+15,y+2),
                   (x+21,y+9),(x+21,y+15),(x+25,y+12),(x+26,y+22),
                   (x+21,y+27),(x+10,y+27),(x+5,y+21)],2)
        self.poly([(x+11,y+21),(x+17,y+10),(x+19,y+21),(x+22,y+18),
                   (x+21,y+24),(x+15,y+28),(x+9,y+23)],c)
        self.poly([(x+12,y+25),(x+16,y+19),(x+19,y+25),(x+16,y+27)],5)


def talent(n):
    t=Tile(n//6)
    if n==0:
        t.blade(10,21,18)
        t.star(8,8,4)
    if n==1:
        t.blade(9,16,13)
        t.blade(17,21,12)
    if n==2:
        t.shield()
        t.line([(19,2),(12,14),(20,14),(13,27)],1,5)
        t.line([(19,2),(12,14),(20,14),(13,27)],5,2)
    if n==3:
        for j in range(3):
            t.poly([(3,18+j*5),(17,12+j*5),(28,2+j*5),(24,11+j*5),(12,17+j*5)],2+j)
        t.star(8,10,5,6)
    if n==4:
        t.poly([(6,9),(11,11),(15,2),(21,11),(26,9),(22,23),(16,28),(9,23)],3)
        t.line([(5,8),(9,21),(16,26),(22,21),(27,8)],4,2)
        t.star(16,15,7,5)
    if n==5:
        for i in [4,11,17]:
            t.line([(i,30-i),(i+10,5)],3,2)
        t.blade(11,21,17)
        t.star(21,21,7,6)
        t.star(6,6,4)
    if n==6:t.flame()
    if n==7:
        t.poly([(15,3),(25,16),(25,22),(21,27),(11,27),(6,22),(6,16)],2)
        t.poly([(15,5),(17,18),(24,19),(19,26),(12,25),(9,19)],4)
        t.line([(14,9),(9,17),(9,21)],5,2)
        t.star(23,11,5,6)
    if n==8:
        for i in range(3):
            t.line([(3,20+i*4),(10,19+i*4),(19,22+i*4),(28,19+i*4)],2+i,2)
        t.star(16,10,8)
        t.star(25,13,3)
    if n==9:
        t.poly([(3,24),(16,4),(28,24)],3)
        t.poly([(16,4),(16,19),(3,24)],4)
        t.line([(3,24),(16,4),(28,24),(3,24)],5)
        for i in range(3):
            t.line([(16,18),(29,8+i*5)],(6,5,4)[i],2)
    if n==10:
        t.flame(-2,0,6)
        t.star(23,7,5)
        t.star(8,7,3,5)
    if n==11:
        t.d.ellipse((5,5,26,26),2,4,2)
        for dx,dy in [(0,0),(-4,4),(4,-4)]:
            t.line([(7+dx,24+dy),(25+dx,6+dy)],3 if dx else 5,2)
        t.star(16,16,13)
        t.star(26,23,4,6)
    if n==12:
        t.shield()
        t.leaf(12,18,9)
    if n==13:
        for x,y in [(3,11),(11,15)]:
            t.d.ellipse((x,y,x+12,y+13),2,6,2)
            t.box(x+5,y+4,3,6,5)
        t.star(21,9,7,4)
    if n==14:
        t.poly([(4,12),(12,5),(23,5),(28,12),(15,28)],2)
        t.poly([(4,12),(12,5),(10,12),(15,28)],4)
        t.poly([(11,12),(19,6),(23,13),(15,28)],3)
        t.line([(4,12),(28,12),(23,5),(12,5),(4,12)],5)
        t.star(24,9,6,6)
    if n==15:
        for j in range(3):t.leaf(6+5*j,20+j*3,15-j*3)
        t.line([(4,27),(14,15)],5,2)
    if n==16:
        for r in (13,9):
            t.d.arc((16-r,16-r,16+r,16+r),27,157,4,2)
            t.d.arc((16-r,16-r,16+r,16+r),207,337,3,2)
        t.star(16,15,7,6)
    if n==17:
        t.poly([(3,9),(9,5),(16,10),(23,5),(29,9),(29,17),(16,29),(3,17)],2)
        t.line([(4,9),(9,5),(16,10),(23,5),(28,9)],4,2)
        t.flame(0,-1,6)
    return t.finish()


def atlas(name, tiles):
    out=Image.new('RGBA',(32*len(tiles),32))
    for i, tile in enumerate(tiles):
        assert tile.getbbox() and set(tile.getchannel('A').getdata()).issubset({0,255})
        out.paste(tile,(32*i,0))
    out.save(OUT/(name+'.png'),optimize=True)


def staff(tier):
    t=Tile([4,2,0,1,5][tier])
    t.line([(4,28),(20,11)],1,4)
    t.line([(3,28),(19,11)],3,3)
    t.line([(3,27),(18,11)],4)
    for i in range(3):t.line([(5+3*i,23-3*i),(8+3*i,26-3*i)],2,2)
    t.orb(4,27,2)
    t.line([(12,13),(14,6),(23,4),(28,10),(25,14)],4,2)
    if tier>0:
        t.leaf(13,11,8)
        t.star(20,6,4)
    if tier>=2:
        t.poly([(13,8),(5,8),(3,3),(8,5),(12,4)],4)
        t.line([(12,12),(4,11),(1,8)],3)
    if tier>=3:
        t.poly([(15,13),(9,16),(3,14),(8,13)],5)
        t.star(26,5,4,6)
    if tier==4:
        t.star(22,23,7,6)
        t.star(9,5,4)
        t.star(5,20,3)
    t.line([(23,8),(23,13)],3,2)
    t.poly([(16,15),(22,10),(29,15),(27,24),(18,24)],2)
    t.poly([(18,16),(22,13),(27,16),(25,22),(20,22)],6)
    t.box(21,15,3,6,5)
    t.line([(17,15),(28,15)],4)
    t.line([(18,24),(27,24)],4,2)
    if tier>=2:t.star(23,26,3)
    return t.finish()


def cloak(tier):
    t=Tile([2,0,1,4,5][tier])
    t.poly([(8,7),(22,7),(26,13),(29,26),(20,30),(14,29),(11,27),(8,30),(2,26),(5,13)],1)
    t.poly([(9,8),(23,8),(26,18),(28,25),(22,27),(20,15),(21,28),(11,26),(6,28),(9,15),(6,20)],3)
    t.poly([(14,14),(19,13),(22,28),(17,26),(14,28)],2)
    t.poly([(8,8),(12,3),(20,3),(24,7),(19,11),(13,11)],2)
    t.line([(8,7),(12,3),(20,3),(24,7)],4,2)
    t.line([(11,7),(21,7)],1,3)
    t.line([(6,11),(14,15),(25,10)],4,2)
    t.line([(4,25),(8,28),(12,25),(20,28),(27,25)],4 if tier>0 else 2,2)
    if tier==1:
        for i in (4,22):t.box(i,8,6,5,2);t.box(i+1,8,4,2,4)
    if tier==2:t.line([(5,21),(10,19),(14,21),(21,18),(26,20)],4,2)
    if tier>=3:
        for x in [5,8,11,21,24,27]:t.orb(x,9+(x%3),3,4)
    if tier==4:
        t.poly([(11,12),(19,12),(24,25),(16,26),(10,23)],1)
        t.star(17,20,6)
        t.star(27,5,4,6)
        t.star(7,21,3)
    t.orb(15,12,3,3)
    return t.finish()


def material(i):
    t=Tile([0,2,0,4,4,5,2,1,4,5,3][i])
    if i==0:
        t.poly([(6,12),(25,12),(23,24),(15,29),(9,25)],3)
        t.line([(10,14),(12,23)],4,2)
        t.line([(15,9),(20,3)],2,3)
        t.d.ellipse((4,7,27,17),2,4,2)
        for x in (9,15,21):t.box(x,10,2,3,3)
    if i==1:
        t.box(12,16,7,10,5)
        t.d.ellipse((3,6,28,21),3,4,2)
        t.d.ellipse((4,15,27,22),2,4)
        for x,y in [(15,10),(9,12),(21,12)]:t.box(x,y,3,2,5)
        t.star(18,22,5,6)
    if i==2:
        t.poly([(4,24),(10,9),(21,3),(19,12),(27,7),(28,18),(20,26),(10,28)],3)
        t.line([(5,23),(13,10),(19,5)],4,3)
        t.line([(22,14),(26,12),(24,20)],2,3)
        t.star(17,19,4)
    if i==3:
        t.poly([(4,25),(10,14),(16,15),(16,7),(23,9),(27,4),(26,21),(16,26),(8,26)],3)
        t.line([(4,25),(17,20),(21,13),(27,5)],5,3)
        t.line([(12,25),(20,24),(27,17)],4,2)
    if i==4:
        for x,y in [(3,18),(13,17),(8,9)]:
            t.poly([(x,y+7),(x+3,y),(x+9,y-1),(x+14,y+5),(x+9,y+9)],2)
            t.poly([(x+3,y),(x+9,y-1),(x+6,y+6),(x,y+7)],4)
        t.star(24,8,5)
    if i==5:
        t.poly([(5,25),(10,9),(18,4),(21,11),(19,15),(25,23),(13,27)],3)
        t.line([(6,21),(14,22),(23,19)],4,2)
        t.line([(16,6),(13,14),(17,15),(15,19)],1,2)
        t.star(21,10,5)
    if i==6:
        t.orb(11,21,7)
        t.line([(12,17),(20,9),(25,9),(27,6)],4,2)
        t.line([(20,11),(18,3)],5,2)
        t.line([(13,15),(10,9),(4,8)],4,2)
        t.star(10,20,4,6)
    if i==7:
        t.d.ellipse((6,4,25,27),3,4,2)
        t.d.ellipse((10,5,25,21),2)
        t.star(16,14,7)
        t.line([(10,23),(16,26),(22,21)],5,2)
    if i==8:
        t.leaf(10,20,16)
        t.line([(6,27),(26,3)],4,2)
        for n in (0,5,10):t.line([(11+n,21-n),(18+n,21-n)],4)
        t.star(9,14,4,6)
    if i==9:
        for x,y in [(9,10),(20,10),(14,20)]:
            t.poly([(x-6,y),(x-3,y-6),(x+3,y-6),(x+6,y),(x+3,y+6),(x-3,y+6)],3,4)
            t.box(x-3,y-3,3,2,5)
    if i==10:
        t.poly([(3,16),(16,2),(29,16),(16,29)],3)
        t.poly([(16,3),(16,27),(7,16)],4)
        t.star(16,16,10,6)
    return t.finish()


if __name__=='__main__':
    atlas('stars',[talent(i) for i in range(18)])
    atlas('equipment', [staff(i) for i in range(5)]+[cloak(i) for i in range(5)])
    atlas('materials', [material(i) for i in range(11)])
