"""Blender 5.3.1. Way lantern, hanging swallow pennant and firefly cage."""
from pathlib import Path
from math import cos, sin, tau, pi
from mathutils import Euler, Vector
import bpy
import sys
sys.path.insert(0, str(Path(__file__).resolve().parent))
from nine import B, material, save_glb, scene

mats = {}
for name in ['Schist', 'Spruce', 'Gold', 'Amber', 'Roof', 'Red', 'Cream', 'Sea']:
    m = material(('HoneyIX' if name == 'Amber' else 'IX')+name, B/'seven_art'/('VII'+name+'.png'))
    if name == 'Amber':
        graph = m.node_tree
        bsdf = graph.nodes.get('Principled BSDF')
        tex = next(node for node in graph.nodes if node.type == 'TEX_IMAGE')
        graph.links.new(tex.outputs[0], bsdf.inputs['Emission Color'])
        bsdf.inputs['Emission Strength'].default_value = .97
    mats[name] = m
verts, faces, texcoords, keys = [], [], [], []


def prism(key, bottom, width, depth, height, ratio=1., n=4, turn=0, tilt=0):
    base = len(verts)
    matrix = Euler((0, tilt, turn)).to_matrix()
    origin = Vector(bottom)
    for w, z in [(1., 0.), (ratio, height)]:
        for i in range(n):
            a = (i+.5)*tau/n
            t = .5*w/cos(pi/n)
            verts.append(origin+matrix @ Vector((width*t*cos(a), depth*t*sin(a), z)))
    quads = [list(reversed(range(n))), list(range(n, n*2))]
    quads += [(i, (i+1) % n, (i+1) % n+n, i+n) for i in range(n)]
    for face in quads:
        ids = [i+base for i in face]
        faces.append(ids)
        keys.append(key)
        a, b, c = [verts[i] for i in ids[:3]]
        normal = (b-a).cross(c-a)
        axis = max(range(3), key=lambda j: abs(normal[j]))
        for j in ids:
            x, y, z = verts[j]
            u, v = [(y, z), (x, z), (x, y)][axis]
            texcoords.append((.17+u*.71, .11+v*.71))


def emit(key, offset):
    mesh = bpy.data.meshes.new(key)
    mesh.from_pydata(verts, [], faces)
    names = sorted(set(keys))
    for k in names:
        mesh.materials.append(mats[k])
    for k, face in zip(keys, mesh.polygons):
        face.material_index = names.index(k)
    layer = mesh.uv_layers.new()
    layer.uv.foreach_set('vector', [a for uv in texcoords for a in uv])
    mesh.update()
    ob = bpy.data.objects.new(key, mesh)
    scene.collection.objects.link(ob)
    ob.select_set(True)
    bpy.context.view_layer.objects.active = ob
    save_glb(key)
    ob.select_set(False)
    ob.location.x = offset
    for seq in [verts, faces, texcoords, keys]:
        seq.clear()


def lantern(x, z, s):
    for k, bottom, w, h, r in [('Gold', 0, .49, .08, 1), ('Spruce', .08, .58, .12, .77),
                               ('Amber', .2, .47, .49, .9), ('Gold', .68, .58, .04, 1),
                               ('Roof', .72, .72, .24, .32), ('Gold', .96, .23, .12, .42)]:
        prism(k, (x, 0, z+s*bottom), s*w, s*w, s*h, r, n=8)
    for i in range(6):
        a = i*tau/6.
        prism('Spruce', (x+.227*s*cos(a), .227*s*sin(a), z+.18*s), .044*s, .044*s, s*.54, .89)


if __name__ == "__main__":
    # A stone base sunk into the hillside. A brass sun and two inset amber ribs.
    for k, z, w, h, r in [('Schist', -.32, 1.15, .51, .95), ('Gold', .19, .93, .06, 1.),
                          ('Schist', .25, .86, .12, .87), ('Schist', .37, .66, .66, .93),
                          ('Gold', 1.03, .79, .09, 1.), ('Schist', 1.12, .84, .11, .88)]:
        prism(k, (0, 0, z), w, w, h, r, 8)
    for side in [-1, 1]:
        prism('Amber', (side*.2, -.323, .51), .032, .041, .39)
    prism('Gold', (0, -.352, .51), .25, .061, .25, tilt=-pi/4.)
    lantern(0, 1.23, 1.05)
    emit('nine_cairn', 0)

    # A split swallowtail on a small wooden lintel. Individual strips curve in wind.
    prism('Schist', (0, 0, -.4), .63, .63, .82, .76, 8)
    prism('Spruce', (0, 0, .31), .197, .197, 3.23, .68, 8)
    for z in [.38, .66, 2.94, 3.29, 3.46]:
        prism('Gold', (0, 0, z), .23, .23, .072, 1., 8)
    prism('Spruce', (-.67, 0, 3.12), .131, .163, 2.12, tilt=pi/2.)
    prism('Gold', (0, 0, 3.55), .24, .24, .33, .13, 8)
    for side in [.28, 1.21]:
        prism('Gold', (side, 0, 2.89), .04, .04, .27)
    lantern(-.455, 2.29, .71)
    for j in range(11):
        x = .27+.094*j
        height = 1.22+.097*abs(j-5)
        prism('Gold' if j in (0, 10) else 'Red', (x, 0, 2.96-height), .097, .052, height)
        prism('Gold', (x, 0, 2.90-height), .097, .056, .069)
        for k in range(9):
            d = abs(j-5)+abs(k-4)
            if d == 4 or d == 0:
                prism('Cream', (x, -.035, 1.93+.093*k), .094, .031, .094)
    emit('nine_pennant', 3)
    bpy.ops.wm.save_as_mainfile(filepath=str(B/'nine_markers.blend'), compress=True, relative_remap=True)
