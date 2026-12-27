"""Surveyor's grid shared by CPython, Blender and the runtime (all units in metres).

North is negative Z. Read the GDScript constants rather than maintaining a second
copy of the quest coordinates. The shore, dry surface and stream beds are disjoint.
"""
from pathlib import Path
from math import hypot, sin, cos
from functools import lru_cache
import re

B = Path(__file__).resolve().parent
GEO = (B.parent/'scripts/overworld/geography.gd').read_text('utf8')
ATLAS = (B.parent/'scripts/overland/atlas.gd').read_text('utf8')
X, Z, W, D = map(int, re.search(r'BOUNDS=Rect2\((.+?)\)', GEO)[1].split(','))
TEXELS = 16


def points(text):
    return {k: tuple(map(float, p.split(','))) for k, p in re.findall(r'"(\w+)":Vector[23]\((.*?)\)', text)}


CENTRES = points(GEO.split('const HOME=')[1].split('}')[0])
EXTENT, WATER = [points(ATLAS.split('const '+k+'=')[1].split('}')[0]) for k in ('EXTENT', 'WATER')]
assert len(CENTRES) == len(EXTENT) == len(WATER) == 6

# Curves tie the actual ends of the old lanes together. The overworld chart is
# drawn from these same polylines. They never replace an authored water crossing.
ROADS = [
    [(0, 21), (0, 26), (1, 29), (0, 34), (-1, 37), (0, 43)],
    [(0, -13), (0, -22), (-1, -27), (-2, -31), (0, -36), (1, -42), (0, -49)],
    [(34, 3), (40, 2), (44, 3), (49, 4), (55, 4)],
    [(128, 4), (134, 3), (138, 4), (142, 5), (149, 5)],
    [(73, -18), (82, -18), (84, -22), (88, -23), (88, -30), (85, -36),
     (79, -36), (86, -42), (88, -48)],
    [(29, -75), (35, -75), (39, -78), (44, -82), (50, -84), (58, -83)],
    [(35, -75), (34, -70), (34, -55), (37, -51), (40, -43), (45, -38),
     (48, -33), (51, -29), (52, -22), (59, -19), (63, -13)],
    [(28, -51), (33, -52), (37, -51)],
    # Fern pass, a sheltered traverse across the divide to the east.
    [(45, -38), (55, -39), (66, -41), (79, -36), (93, -38), (101, -39),
     (116, -36), (124, -40), (134, -42), (141, -44), (148, -42), (153, -37.38),
     (158, -37), (164, -35), (174, -36), (174, -29), (173, -22)],
    [(141, -44), (135, -50), (130, -53), (126, -53), (119, -55), (115, -60), (110, -60), (99, -54)],
    [(135, -50), (143, -60), (147, -66), (146, -73), (138, -78), (123, -81), (114, -83)],
    [(141, -44), (136, -35), (136, -22), (137, -16), (137, -6), (138, 4)],
    # Old orchard road now curves back north along a continuous western bank.
    [(-35, -3), (-41, -4), (-43, -10), (-42, -23), (-39, -27), (-39, -31),
     (-41, -41), (-38, -47), (-34, -51), (-28, -50)],
    [(-28, -19), (-34, -25), (-39, -31)],
    [(-39, -31), (-32, -33), (-23, -35), (-14, -34), (-5, -33), (-1, -34)],
    # Amber overlook to the flower fields. The northern return spans the foothills.
    [(0, 34), (10, 35), (19, 37), (30, 36), (42, 34), (50, 34), (60, 30),
     (62, 28), (60, 24), (63, 20), (72, 19), (76, 17)],
    [(42, 34), (46, 42), (55, 48), (61, 52), (68, 56), (78, 53), (87, 47),
     (97, 40), (107, 36), (117, 32), (122, 31), (127, 30), (133, 29), (141, 25),
     (152, 25), (166, 26), (177, 23), (176, 14)],
    [(61, 52), (54, 56), (42, 60), (33, 63), (31, 68)],
    [(44, 3), (44, 15), (42, 25), (42, 34)],
    [(44, 3), (43, -6), (42, -14), (44, -23), (45, -38)],
    [(44, -23), (32, -27), (20, -31), (11, -34), (0, -36)],
]


@lru_cache(maxsize=None)
def survey(x, z):
    distances = []
    for key, (ox, h, oz) in CENTRES.items():
        w, d = EXTENT[key]
        a, b = abs(ox-x)-w, abs(oz-z)-d
        dist = hypot(max(0., a), max(0., b))
        if not dist:
            return h, min(0., max(a, b)), key
        distances.append((dist, key, h))
    distances.sort()
    closest, key, _ = distances[0]
    heights = k = 0.
    for dist, _, h in distances:
        weight = max(0., 1.-(dist-closest)/38.)**2 / dist**1.28
        heights += weight*h
        k += weight
    # A little roll across the outer moors without changing any old step height.
    wave = sin(x*.285+z*.096)*.79 + sin(z*.392-x*.08)*.41
    return round(heights/k+wave*min(1., closest*.071)**2, 5), closest, key


@lru_cache(maxsize=None)
def cell(x, z):
    if not (X <= x < X+W and Z <= z < Z+D):
        return 'Sea'
    x += .5
    z += .5
    _, depth, key = survey(x, z)
    ox, _, oz = CENTRES[key]
    a, b = WATER[key]
    if depth <= 0 and a <= z-oz < b:
        if key == 'Ridge':
            return 'Ice'
        # Broken, stepped shorelines at the ends of each reach.
        rim = abs(x-ox)-EXTENT[key][0]
        dz = abs(z-oz-(a+b)*.5)/((b-a)*.5)
        cut = max(0, dz*dz*min(5, (b-a)*.45) + .69*sin(z*1.6) - .8)
        if rim < -cut or key == 'ForestTrail' and abs(x-34) < 1.7:
            return 'Bed'
    # Break up the four cut edges of the survey without taking a single
    # square from the original playable areas. Leave the western lane above water.
    rim = min(x-X, X+W-x, z-Z, Z+D-z)
    shoal = 1.6 + 1.1*sin(x*.32+z*.46) + .55*cos(z*.97-x*.62) + .37*sin(x*1.55-z*1.23)
    if depth > 0 and rim < shoal:
        return 'Sea'
    # Capes, an alpine saddle and two bays. Old authored boxes stay fully walkable.
    edge = 7.5 + 2.6*sin(x*.43+z*.13) + 1.43*cos(z*.39-x*.12) + 0.63*sin(1.21*z+x*.58)
    capes = ((x-42)**2/12**2+(z+40)**2/14**2 < 1. or
             (x+38)**2/8**2+(z+30)**2/29**2 < 1. or
             (x-53)**2/29**2+(z-45)**2/23**2 < 1. or
             (x-80)**2/42**2+(z-36)**2/23**2 < 1. or
             (x-117)**2/50**2+(z-26)**2/15**2 < 1. or
             (x-133)**2/19**2+(z+61)**2/33**2 < 1. or
             (x-151)**2/28**2+(z+42)**2/12**2 < 1.)
    return 'Earth' if depth < edge or capes else 'Sea'


def cells():
    for z in range(Z, Z+D):
        for x in range(X, X+W):
            yield x, z, cell(x, z)
