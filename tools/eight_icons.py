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

    def poly(self, points, c):
        self.d.polygon(points,c)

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


if __name__ == '__main__':
    atlas('stars',[talent(i) for i in range(18)])
