"""Bake land in strips. Nearest source texels, dithered ecotones, no runtime seams."""
from math import hypot, sin, cos
from random import Random
import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import distance_transform_edt
from continent import B, X, Z, W, D, CENTRES, EXTENT, WATER, TEXELS, cells, ROADS

ART = B/'nine_art'
ART.mkdir(exist_ok=True)
OUTPUT = ART/'IXEarth.png'
T = TEXELS
SOURCES = ['FrontierVale', 'FrontierStream', 'FrontierBreeze', 'FrontierGrotto', 'VIIHarbor', 'VIIRidge']
SAND = ['d7b467', '66838a', 'ceb568', '637299', 'f3b973', 'cddce9']


def point(x, z):
    return (round((x-X)*T), round((z-Z)*T))


def palette(row):
    return [tuple(bytes.fromhex(x)) for x in row.split()]


def get_surface():
    mask = np.zeros((D, W), dtype=np.uint8)
    for x, z, key in cells():
        mask[z-Z, x-X] = ['Sea', 'Earth', 'Bed', 'Ice'].index(key)
    return mask


def bake():
    fields = [np.asarray(Image.open(B/('seven_art' if s.startswith('VII') else 'frontier_art') /
                                    (s+'.png')).convert('RGB')) for s in SOURCES]
    random = np.random.default_rng(91332)
    out = np.zeros((D*T, W*T, 3), dtype=np.uint8)
    mask = get_surface()
    sand = np.array(palette(' '.join(SAND)), dtype='f')
    sea = distance_transform_edt(np.repeat(np.repeat(mask != 0, T, 0), T, 1)).astype('f')/T
    for base in range(0, D*T, T*6):
        size = min(6*T, D*T-base)
        row = out[base:base+size]
        j, i = np.indices(row.shape[:2], dtype=np.int32)
        x = (i+.5).astype('f')/T + X
        z = (base+j+.5).astype('f')/T + Z
        ground = mask[(base+j)//T, i//T]
        # Warp only the *weights*, not the lane, step or bank coordinates.
        wobble = (1.79*np.sin(x*.64+z*.31)+1.19*np.cos(z*1.41-x*.19)+
                  .65*np.sin(x*3.5+z*2.76)+.33*np.sin(x*8.2-z*4.8))
        scores = []
        for k, (key, (cx, _, cz)) in enumerate(CENTRES.items()):
            w, d = EXTENT[key]
            dx, dz = abs(x-cx)-w, abs(z-cz)-d
            sdf = np.hypot(np.maximum(dx, 0), np.maximum(dz, 0))+np.minimum(0, np.maximum(dx, dz))
            # Force true ice and water pixels from their original tiles.
            score = sdf + wobble*np.cos(k*1.76) + np.sin(k*1.3+x*.25-z*.39)*2.5
            scores.append(np.where((ground >= 2) & (sdf < 0), -90, score))
        scores = np.stack(scores)
        first = np.argmin(scores, axis=0)
        contrast = scores-np.min(scores, axis=0)
        value = np.maximum(0, 1-contrast/18)**1.89
        value /= value.sum(axis=0)
        # Clustered granules give crisp ragged patches at the palette boundary.
        grain = .49*random.random(j.shape, dtype='f')+.51*random.random((size//4, W*T//4), dtype='f')[j//4, i//4]
        pick = np.sum(np.cumsum(value, axis=0) < grain, axis=0)
        result = np.zeros(row.shape, dtype='f')
        for k, (key, (cx, _, cz)) in enumerate(CENTRES.items()):
            active = value[k] > 0
            if not np.any(active):
                continue
            a, b = WATER[key]
            u = (i[active]+int(1024+(X-cx)*T)) % 2048
            v = (j[active]+int(1024+(Z-cz)*T)+base) % 2048
            # Do not bleed dry sea/river imitations into neighbouring meadows.
            on_dry = (ground[active] == 1) & (v >= 1024+a*T) & (v < 1024+b*T)
            v[on_dry] = (v[on_dry]+29*T) % 2048
            c = fields[k][v, u]
            amount = .68*value[k][active] + .32*(pick[active] == k)
            result[active] += c*amount[:, None]
        coast = sea[base:base+size]
        rim = np.clip((1.82+.34*wobble+.7*grain-coast)*.83, 0, .83) * (ground == 1)
        result += (sand[first]-result)*rim[:, :, None]
        result[ground == 0] = (33, 62, 84)
        # Quantise only the blended colour. Keep every original sprite-sized detail.
        transition = np.max(value, axis=0) < .988
        result[transition] = np.rint(result[transition]/5)*5
        row[:] = np.clip(result+.5, 0, 255)
    image = Image.fromarray(out)
    roads(image, mask)
    image.save(OUTPUT, compress_level=7)
    print('RELIEF', image.size, OUTPUT.stat().st_size)


def roads(image, mask):
    rng = Random(16031)
    lanes = [palette(s) for s in ['92724d ad8357 c5955f d9ab73 e4bd84', '72584b 785f50 8d725c 96846d a09a7d',
             'a56541 b57949 d89856 dda96e eab979', '434964 524c70 5b5576 756f94 8692bc',
             'a15c3d bb7540 ca8c53 d89b62 f0c681', '72779c 8495b2 94acc9 a4bfd9 c9dbef']]
    draw = ImageDraw.Draw(image)

    def tint(c, delta):
        return tuple(max(0, min(255, x+delta)) for x in c)

    for road in ROADS:
        for a, b in zip(road, road[1:]):
            x, y = point(*a)
            u, v = point(*b)
            n = max(1, round(hypot(u-x, v-y)))
            for j in range(n):
                px, pz = round(x+(u-x)*j/n), round(y+(v-y)*j/n)
                if mask[pz//T, px//T] != 1:
                    continue
                weights = []
                for name, (cx, _, cz) in CENTRES.items():
                    w, d = EXTENT[name]
                    dx, dz = abs(X+px/T-cx)-w, abs(Z+pz/T-cz)-d
                    dist = hypot(max(0., dx), max(0., dz))+min(0., max(dx, dz))
                    weights.append(1/(1+max(0., 6+dist)*.21)**3)
                # A warm stone carries a little of the next valley's colour.
                # Keep variation between chips but avoid alternating stripes
                # of pure orange and violet along a descending road.
                pigment = rng.choices(lanes, weights=weights)[0]
                total = sum(weights)
                lane = [tuple(round(.27*c + .73*sum(w*zone[k][s] for zone, w in zip(lanes, weights))/total)
                              for s, c in enumerate(tone)) for k, tone in enumerate(pigment)]
                for h in range(9):
                    m, q = px+round(rng.gauss(0, 10)), pz+round(rng.gauss(0, 9))
                    if mask[q//T, m//T] != 1:
                        continue
                    width = rng.randint(2, 6)
                    draw.ellipse((m-width, q-2, m+width, q+2), rng.choice(lane[:4]))
                if j % 7 == 0:
                    m, q = px+rng.randint(-10, 10), pz+rng.randint(-7, 7)
                    w = rng.randint(3, 7)
                    c = rng.choice(lane[1:])
                    draw.rounded_rectangle((m-w, q-3, m+w, q+3), 2, c, tint(c, -32))
                    draw.line((m-w+2, q-2, m+w-2, q-2), tint(c, 31))
    # Maple confetti and flecks of frost on the three passes.
    for cx, cz, sx, sz, colours in [(0, 34, 4, 5, 'e99936 fbb846 b34528 ac6026 f8d47b'),
           (82, -39, 6, 4, 'eafcff c9d7fb c7edfb f9ecd4'), (40, -77, 4, 7, 'a0d8fa 84afcf dbfff3')]:
        for _ in range(850):
            x, z = point(rng.gauss(cx, sx), rng.gauss(cz, sz))
            col = rng.choice(palette(colours))
            draw.line((x, z, x+2, z), col)
            draw.point((x+1, z-1), col)


if __name__ == '__main__':
    bake()
