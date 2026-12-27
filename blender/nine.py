"""Blender 5.3.1 --background --python blender/nine.py (after paint_nine.py).

Dry tiles share vertices along all four edges. Water has no collision faces,
including at the real ice hole. The world takes its slope collision directly
from the Soil meshes rather than trying to reproduce this height function.
"""
from pathlib import Path
import json
import struct
import sys
import bpy

sys.path.insert(0, str(Path(__file__).resolve().parent))
from continent import B, X, Z, W, D, survey, cell, cells

DEST = B.parent/'assets/models'
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version = 0
scene = bpy.context.scene


def material(name, file):
    m = bpy.data.materials.new(name)
    graph = m.node_tree
    shader = graph.nodes.get('Principled BSDF')
    shader.inputs['Roughness'].default_value = 1.
    shader.inputs['Specular IOR Level'].default_value = 0.
    shader.inputs['Metallic'].default_value = 0.
    t = graph.nodes.new('ShaderNodeTexImage')
    t.image = bpy.data.images.load(str(file))
    t.interpolation = 'Closest'
    t.location = (-380, 280)
    graph.links.new(t.outputs[0], shader.inputs['Base Color'])
    return m


def save_glb(name):
    path = DEST/(name+'.glb')
    bpy.ops.export_scene.gltf(filepath=str(path), use_selection=True, export_format='GLB',
                             export_image_format='AUTO', export_apply=False)
    data = path.read_bytes()
    size = struct.unpack_from('<I', data, 12)[0]
    doc = json.loads(data[20:20+size])
    for sampler in doc['samplers']:
        sampler.update(minFilter=9728, magFilter=9728)
    raw = json.dumps(doc, separators=(',', ':')).encode()
    raw += b' '*(-len(raw) % 4)
    path.write_bytes(data[:8]+struct.pack('<II', len(data)-size+len(raw), len(raw))+b'JSON'+raw+data[20+size:])
    print('EXPORTED', name, 'bytes', path.stat().st_size)


class Piece:
    def __init__(self):
        self.index = {}
        self.faces = []
        self.uv = []

    def quad(self, points, bank=False):
        ids = []
        for x, z, y in points:
            ids.append(self.index.setdefault((x, -z, y), len(self.index)))
            self.uv.append(((x+z)*.31, y*.35) if bank else ((x-X)/W, 1-(z-Z)/D))
        self.faces.append(ids)

    def link(self, name, mat, smooth):
        mesh = bpy.data.meshes.new(name)
        mesh.from_pydata(list(self.index), [], self.faces)
        mesh.materials.append(mat)
        mesh.polygons.foreach_set('use_smooth', [smooth]*len(mesh.polygons))
        layer = mesh.uv_layers.new()
        layer.uv.foreach_set('vector', [v for pair in self.uv for v in pair])
        mesh.update()
        obj = bpy.data.objects.new(name, mesh)
        scene.collection.objects.link(obj)
        obj.select_set(True)
        bpy.context.view_layer.objects.active = obj


def relief():
    earth = material('IXEarth', B/'nine_art/IXEarth.png')
    stone = material('IXBank', B/'frontier_art/SixBasalt.png')
    blocks = {}
    bank = Piece()
    for x, z, kind in cells():
        if kind == 'Sea':
            continue
        key = ('Soil' if kind == 'Earth' else 'Basin')+'_%02d_%02d' % ((x-X)//34, (z-Z)//32)
        if key not in blocks:
            blocks[key] = Piece()
        depth = (.32 if z >= 74 else .185) if kind == 'Bed' else 0.
        points = [(xx, zz, survey(xx, zz)[0]-depth) for xx, zz in
                  [(x, z), (x, z+1), (x+1, z+1), (x+1, z)]]
        blocks[key].quad(points)
        for k, (dx, dz) in enumerate([(-1, 0), (0, 1), (1, 0), (0, -1)]):
            other = cell(x+dx, z+dz)
            if other == 'Sea' or (other == 'Bed' and kind != 'Bed'):
                a, b = points[k], points[(k+1) % 4]
                y = -2. if other == 'Sea' else a[2]-1.
                bank.quad([b, a, (a[0], a[1], y), (b[0], b[1], y)], True)
    for name, chunk in sorted(blocks.items()):
        chunk.link(name, earth, True)
    bank.link('Escarpment', stone, False)
    print('BLOCKS', len(blocks), 'LAND', sum(len(b.faces) for k, b in blocks.items() if k.startswith('Soil')))
    save_glb('nine_land')


if __name__ == '__main__':
    relief()
    bpy.ops.wm.save_as_mainfile(filepath=str(B/'nine.blend'), compress=True, relative_remap=True)
