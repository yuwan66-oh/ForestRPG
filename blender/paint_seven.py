"""Paint the Sunset and Frost kits at their final pixel resolution.
Run in CPython before Blender. Everything here is generated from a palette and seed.
"""
from math import cos, hypot, sin
from pathlib import Path
from random import Random
from PIL import Image, ImageDraw

OUT = Path(__file__).parent/'seven_art'
OUT.mkdir(exist_ok=True)
rng = Random(70037)


def palette(row):
    return [tuple(bytes.fromhex(key)) for key in row.split()]


def tint(colour, step):
    return tuple(min(255, max(0, c+step)) for c in colour)


# Tileable 32-texel patches. Position the plank joints and rims on exact pixels.
def sample(key, colours, mode='dot'):
    p = palette(colours)
    tile = Image.new('RGB', (32, 32), p[2])
    draw = ImageDraw.Draw(tile)
    if mode in ('brick', 'tile'):
        for row in range(4 if mode == 'brick' else 8):
            y = row * (8 if mode == 'brick' else 4)
            for x in range(-8 if row%2 else 0, 32, 16 if mode == 'brick' else 8):
                w, h = (16, 8) if mode == 'brick' else (8, 4)
                base = rng.choice(p[1:4])
                draw.rectangle((x, y, x+w-1, y+h-1), p[0])
                draw.rectangle((x+1, y, x+w-1, y+h-2), base)
                draw.line((x+2, y, x+w-2, y), tint(base, 21))
                draw.point((x+w-2, y+h-3), tint(base, -20))
    if mode == 'wood':
        for y in range(0, 32, 8):
            draw.line((0, y, 31, y), p[0])
            draw.line((0, y+1, 31, y+1), p[4])
            for _ in range(19):
                x, v = rng.randrange(32), y+rng.randrange(2, 8)
                draw.line((x, v, x+rng.randrange(1, 10), v), rng.choice(p[1:4]))
    for i in range(126 if mode == 'dot' else 36):
        x, y = rng.randrange(32), rng.randrange(32)
        if mode == 'dot':
            draw.line((x, y, x+rng.randrange(4), y), rng.choice(p))
        else:
            draw.point((x, y), tint(tile.getpixel((x, y)), rng.choice([-10, 15, 26])))
    tile.save(OUT/('VII'+key+'.png'))


def leaves(snow):
    # Five forks per spray; transparency is binary, including at the tips.
    tile = Image.new('RGBA', (64, 64))
    draw = ImageDraw.Draw(tile)
    p = palette('173349 20465a 28576e 407790 73a0ae 9dc3df c8ddf5 e7f3ff f7fbff'
                if snow else '7d2c2e 9e372b b64725 d35d22 e7781a f4951f f6af37 ffcc53 ffe875')
    for i in range(220):
        x, y = rng.randint(3, 60), rng.randint(3, 55)
        if abs(x-32) > 30-(y*.32) or y < 2+abs(x-32)*.31:
            continue
        c = rng.choice(p[:5])
        draw.rectangle((x-2, y-2, x+2, y+2), c)
    for j in range(7, -1, -1):
        for u in range(-3, 4):
            x, y = 32+u*(7-j*.4)+rng.randint(-1, 1), j*6+rng.randrange(6)
            vx = u*1.2
            for n in range(10):
                m = int(x+vx*n*.2)
                v = int(y+n*1.29)
                for s in (-1, 1):
                    k = rng.randrange(1, 6) if n < 8 else 1
                    a = rng.choice([0, 1, 2, 3] if snow else [1, 2, 3, 4, 5])
                    draw.line((m, v, m+s*k, v+3), p[a], 2)
                    draw.point((m+s*k, v+4), p[min(8, a+2)])
            if rng.random() > .1:
                k = rng.randrange(4, 9)
                for n in range(k):
                    mx = x+rng.randint(-4, 3)
                    my = y+rng.randint(-2, 5)
                    r = rng.randrange(1, 4)
                    draw.rectangle((mx-r, my-1, mx+r, my+1), p[rng.choice([5, 6, 7])])
                    draw.line((mx-r+1, my-2, mx+r-1, my-2), p[8])
    tile.save(OUT/('VIIRime.png' if snow else 'VIIAutumn.png'))


def roads(cold):
    paths = [
        [(0, 36), (0, 26), (-1, 19), (-3, 13), (0, 10)],
        [(-7, 19), (1, 20), (13, 22), (24, 19), (31, 13)],
        [(-3, 13), (-11, 15), (-23, 19), (-30, 26), (-37, 23)],
        [(11, 11), (11, 18), (13, 22), (18, 26)],
        [(0, -3), (0, -25)], [(-22, -4), (-22, -15)],
        [(22, -3), (22, -16)], [(-34, -12), (-28, -7), (-16, -6), (0, -5), (11, -6), (22, -6), (30, -9), (34, -20)],
        [(-24, -8), (-15, -12), (-11, -22), (-7, -28), (5, -29), (15, -23), (21, -19)],
    ] if cold else [
        [(0, -35), (0, -24), (-2, -17), (0, -8), (0, 6)],
        [(-31, -11), (-19, -10), (-10, -10), (-2, -12), (10, -14), (21, -11), (32, -19)],
        [(-33, -7), (-27, -2), (-18, 1), (-8, -3), (0, -2), (11, -4), (22, -1), (32, 1)],
        [(-19, -12), (-18, -4), (-18, 7)], [(24, -13), (25, -8), (26, 7)],
        [(-18, 20), (-18, 25), (-8, 26), (2, 25), (14, 26), (27, 26), (36, 25)],
        [(-18, 25), (-30, 24), (-34, 28)], [(26, 20), (33, 22), (35, 26)],
    ]
    return paths


def ground(cold):
    # North is up on both the game terrain and the illustrated journal.
    width = 2048
    bank = (-3, 11) if cold else (6, 20)
    base, road, rim, petals = map(palette, (
        ('abc1de b9cce5 c3d6eb d6e6f3 e5edf5', '727f9e 8c99af 9faec5 b5c0cf c2cfde',
         'd9eafd b6d6ee a5cae2 7192b2', 'e4fbff 94b2e0 6b94c2')
        if cold else
        ('a5693a b9833a b39537 b7a348 b68945', '8e4d37 af6a41 c38652 dcae6c e6bd80',
         'e8b66f f3cd85 e8b06b cc8e56', 'bd3f27 ffda75 fcf1b2 e08a29')))
    paths = roads(cold)
    im = Image.new('RGB', (width, width), base[2])
    d = ImageDraw.Draw(im)

    def pt(x, z):
        return round(width/2+x*16), round(width/2+z*16)

    for count, size in [(7600, 76), (24000, 18)]:
        for _ in range(count):
            x, y = rng.randrange(width), rng.randrange(width)
            w = rng.randint(4, size)
            d.ellipse((x-w, y-w//2, x+w, y+w//2), rng.choice(base[1:] if cold else base))
    for i in range(76000):
        x, y = rng.randrange(width), rng.randrange(width)
        d.line((x, y, x+rng.randrange(1, 6), y), rng.choice(base if i%7 else petals))
        if i%17 == 0:
            d.line((x+1, y, x+1, y-2), rng.choice(petals))
    for z in bank:
        for _ in range(6200):
            x, y = pt(rng.uniform(-64, 64), z+rng.gauss(0, 1.61))
            r = rng.randint(3, 15)
            d.ellipse((x-r, y-r//2, x+r, y+r//2), rng.choice(rim))
    for route in paths:
        for a, b in zip(route, route[1:]):
            x, y = pt(*a)
            u, v = pt(*b)
            n = max(1, round(hypot(u-x, v-y)))
            for k in range(n):
                xx, yy = round(x+(u-x)*k/n), round(y+(v-y)*k/n)
                for _ in range(8):
                    ox, oy = round(rng.gauss(0, 9)), round(rng.gauss(0, 9))
                    q, t = xx+ox, yy+oy
                    w = rng.randint(1, 6)
                    d.ellipse((q-w, t-w//2, q+w, t+w//2), rng.choice(road[1:]))
                if k%8 == 0:
                    q, t = xx+rng.randint(-9, 9), yy+rng.randint(-7, 7)
                    w = rng.randint(3, 7)
                    c = rng.choice(road[1:])
                    d.rounded_rectangle((q-w, t-3, q+w, t+3), 2, c, tint(c, -33))
                    d.line((q-w+2, t-2, q+w-1, t-2), tint(c, 24))
    if not cold:
        for i in range(11):
            for j in range(23):
                x, y = pt((j-11)*.72+.36*(i%2), -1+(i-5)*.56)
                if hypot((x-1024)/2, y-1008) < 47:
                    c = rng.choice(road[2:])
                    d.rounded_rectangle((x-5, y-4, x+5, y+3), 1, c, tint(c, -24))
    lo, hi = (pt(0, z)[1] for z in bank)
    ice = palette('658cc2 77a9d2 88c4df 99cfe9 a6deeb b8e6fc edfbff')
    d.rectangle((0, lo, width, hi-1), ice[2] if cold else (66, 97, 117))
    if cold:
        for _ in range(5700):
            x, y = rng.randrange(width), rng.randrange(lo+3, hi-3)
            d.line((x, y, x+rng.randrange(1, 38), y-2), rng.choice(ice[1:5]), rng.randint(1, 3))
        for _ in range(116):
            x, y = rng.randrange(width), rng.choice([lo, hi-2])
            t = 1 if y == lo else -1
            for j in range(rng.randint(3, 13)):
                a, b = x+rng.randint(-16, 16), y+t*rng.randint(2, 11)
                d.line((x, y, a, b), ice[0])
                d.line((x, y+t, a, b+t), ice[5 if j%2 else 6])
                if j == 2:
                    d.line((x, y, x+rng.randint(-15, 15), y+18*t), ice[5])
                x, y = a, b
    for y in [lo, hi-1]:
        for x in range(0, width, 2):
            w = rng.randint(1, 5)
            d.ellipse((x-w, y-w, x+w, y+w), rng.choice(rim))
    im.save(OUT/('VIIRidge.png' if cold else 'VIIHarbor.png'))


if __name__ == '__main__':
    for row in [
        ('Timber', '392336 553342 663b39 78493d 945b43', 'wood'),
        ('Pine', '5d3939 8c5043 aa6246 c28354 dea258', 'wood'),
        ('Dock', '6c4140 9b5444 b96e4d c9885f dd9f71', 'wood'),
        ('Brick', '743837 a1473e b64037 ce6042 e1664a', 'brick'),
        ('Stucco', 'bb947f ceb592 e6cba7 ecdab8 f6dcb5', 'brick'),
        ('Wall', '493946 795553 876966 957567 b79b86', 'brick'),
        ('Roof', '1e2434 273747 275b65 377879 6b9b8d', 'tile'),
        ('Red', '962e32 b83a37 d64b33 dd6237 f08245'),
        ('Cream', 'dab781 efce92 f2dca9 f4e3bf ffe7b5'),
        ('Sea', '195056 216366 287c7c 409482 6abe99'),
        ('Ink', '181a2c 1a2034 23263b 2c314c 374062'),
        ('Gold', 'ac5830 cf7934 e6a049 ffc75a ffdf89'),
        ('Amber', 'ff873b ffb652 ffd968 ffe997 fff5be'),
        ('Frost', 'afd4e8 dce6ef e6ecfc f1fafa f5faff'),
        ('Schist', '2a304f 384563 464c72 54688a 68799b', 'brick'),
        ('Slate', '252742 2f3557 3c4364 4d5682 61618c', 'tile'),
        ('Ice', '4779b0 5499c5 69c7de 91def5 b0f7ff'),
        ('Crystal', '53d9f8 72f3ff 99ffff caffff e1ffff'),
        ('Night', '161730 1b2149 202859 27346d 354789'),
        ('Cherry', '7a223c 9e2346 b33344 dd5042 f06348'),
        ('Leaf', '314442 386052 587253 909238 989c41'),
        ('Spruce', '183c56 254b61 355976 387589 54858c'),
    ]:
        sample(*row)
    for winter in (False, True):
        leaves(winter)
        ground(winter)
