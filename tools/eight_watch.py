"""Regional guardians. Draw six loops from the project's original critter primitives."""
from math import sin, tau, cos
from pathlib import Path

from PIL import Image

import paint_critters as forest
from draw_folk import p, l, gem, outline, brass, ice, cream, leaf, teal, oak, blue, plum
from paint_fishing import start, berry, azure, frost

ROOT = Path(__file__).resolve().parents[1]
RUBY = '351a36 741f46 c23c56 f16950 ffd680'.split()
SUN = '562a34 b64b26 ee862b ffd854 fff4bd'.split()
JADE = '132638 165759 238480 5be6a5 eaffc7'.split()
MOON = '1e183f 3e276a 8443be d291f5 ffe8ff'.split()
DAWN = '151f44 213479 3266be 6edff6 e2ffff'.split()
BRIAR = '301c33 582346 9a2554 fa5787 ffaeab'.split()
DYE = {
    'Main': (forest.acorn, RUBY, [(leaf, SUN), (teal, RUBY), (oak, RUBY)]),
    'ForestTrail': (forest.bee, JADE, [(frost, JADE), (berry, MOON), (brass, JADE), (ice, SUN)]),
    'Windward': (forest.acorn, DAWN, [(leaf, DAWN), (oak, blue), (teal, DAWN), (brass, cream)]),
    'Harbor': (forest.crab, SUN, [(berry, SUN), (ice, RUBY), (azure, BRIAR), (plum, SUN)]),
    'Tidevault': (forest.fox, MOON, [(azure, MOON), (blue, BRIAR), (frost, BRIAR), (ice, MOON)]),
    'Ridge': (forest.fox, ice, [(frost, DAWN), (blue, MOON), (ice, DAWN), (azure, JADE)]),
}


def crest(x, y, ramp, m):
    # Beaten gold tiara inset with a regional cabochon.
    for d in [-1, 1]:
        def half(c, *points):
            p(c, *(x + d*v if j%2 == 0 else y+v for j, v in enumerate(points)))
        half(SUN[0], 0,-24, 8,-9, 18,-20, 14,1, 0,4)
        half(SUN[3], 0,-22, 8,-7, 16,-16, 12,0, 0,2)
        half(ramp[2], 0,-17, 6,-5, 12,-10, 10,-3, 0,1)
        l(SUN[4], x,y-21, x+7*d,y-7, x+15*d,y-16)
        gem(x+17*d, y-19, 3, SUN)
    l(SUN[4],x-12,y-3,x,y,x+12,y-3,w=2)
    gem(x, y-7, 7, SUN)
    gem(x, y-7, 5, ramp)
    gem(x, y-27+m, 3, ramp)


def draw(region, i):
    paint, ramp, swaps = DYE[region]
    im = start(128, 128, 64, 26)
    t = tau*i/6
    m = round(3*sin(t))
    # Capes, embroidered pennants, fins or long feathered tails in silhouette.
    for d in [-1, 1]:
        for j in range(3):
            ex, ey = d*(51-6*j), 30-13*j+m*d
            if region in ['Ridge', 'Tidevault']:
                ex = d*(54-j*4)
                ey = 40-j*9+round(8*cos(t+j*.9))
            if region in ['Main', 'Windward']:
                ex = -52+j*4
                ey = 71-16*j+round(5*cos(t+.62*j))
                if d>0:continue
            p(ramp[0],-d*3,58, ex-12*d,ey+22, ex,ey, ex-18*d,ey+8, 0,25)
            p(ramp[2],0,56, ex-13*d,ey+20, ex-2*d,ey+3, ex-17*d,ey+10, 0,28)
            l(ramp[3],ex-d*2,ey+3,ex-d*18,ey+11,0,34,w=2)
            l(brass[3],ex-d*4,ey+6,ex-d*13,ey+19,0,56)
            gem(ex-d*4,ey+1,3,SUN)
    back = im
    body = start(128,128,64,26)
    paint(i)
    lut = {tuple(bytes.fromhex(a))+(255,):tuple(bytes.fromhex(b))+(255,) for x,y in swaps for a,b in zip(x,y)}
    pixels = body.get_flattened_data() if hasattr(body, "get_flattened_data") else body.getdata()
    body.putdata([lut.get(q,q) for q in pixels])
    back.alpha_composite(body)
    im = start(128,128,64,26)
    if paint == forest.acorn:
        y = [0,1,3,2,1,0][i]
        crest(-1,21-y,ramp,m)
        gem(-17,60-y,10,ramp)
        gem(-17,60-y,7,SUN)
        gem(-17,60-y,5,ramp)
    elif paint == forest.bee:
        crest(20,31+m,ramp,m)
    elif paint == forest.fox:
        crest(15,18+m//2,ramp,m)
    else:
        crest(0,15+[1,0,-1,-2,-1,0][i],ramp,m)
    for d in [-1,1]:
        x = d*53
        y = 36+round(13*cos(t+2*d))
        gem(x,y,6,SUN)
        gem(x,y,4,ramp)
        gem(x,y-11,2,cream)
        gem(x,y+11,2,ramp)
        for j in range(3):
            gem(d*(54-4*j),70+(j*9+i*4)%24,1+(i+j)%2,ramp)
    back.alpha_composite(im)
    return outline(back)


def render():
    for region in DYE:
        sheet = Image.new('RGBA',(128*6,128))
        for i in range(6):
            im = draw(region,i)
            assert all(1<=v<128 for v in im.getbbox()),(region,i,im.getbbox())
            sheet.alpha_composite(im,(128*i,0))
        sheet.save(ROOT/'assets/characters/folk'/f'eight_{region}.png')


if __name__ == '__main__':
    render()
