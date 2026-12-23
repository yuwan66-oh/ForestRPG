"""Run paint.py first. Blender -Y becomes Godot +Z."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from town_parts import *
from math import sin,cos,pi
def export(name,sx=1):
    data=bpy.data.meshes.new(name)
    data.from_pydata([(x*sx,y,z) for x,y,z in verts],[],faces)
    used=sorted(set(ids))
    for i in used:data.materials.append(list(mats.values())[i])
    for f,i in zip(data.polygons,ids):f.material_index=used.index(i)
    if name in ('oak','shrub'):
        normals=[]
        for f,mid in zip(data.polygons,ids):
            leaf=list(mats)[mid].startswith('Canopy')
            for j in f.vertices:
                x,y,z=data.vertices[j].co
                normals.append(Vector((.22*x,.22*y,1)).normalized() if leaf else f.normal)
        data.normals_split_custom_set(normals)
    layer=data.uv_layers.new()
    for loop,uv in zip(layer.data,uvs):loop.uv=uv
    ob=bpy.data.objects.new(name,data)
    scene.collection.objects.link(ob)
    ob.select_set(True)
    bpy.context.view_layer.objects.active=ob
    bpy.ops.export_scene.gltf(filepath=str(B.parent/'assets/models'/(name+'.glb')),use_selection=True,export_format='GLB')
    ob.select_set(False)
    for l in [verts,faces,uvs,ids]:l.clear()
def paint(name,alpha=False):
    m=mats['Wood'].copy()
    m.name=name
    n=m.node_tree
    t=next(t for t in n.nodes if t.type=='TEX_IMAGE')
    t.image=bpy.data.images.load(str(B/'textures'/(name+'.png')))
    if alpha:n.links.new(t.outputs[1],n.nodes.get('Principled BSDF').inputs['Alpha'])
    mats[name]=m
def rod(mat,a,b,r,tip=None,n=8):
    a,b=Vector(a),Vector(b)
    rot=(b-a).to_track_quat('Z','Y').to_euler()
    mesh([(rr*cos(i*2*pi/n),rr*sin(i*2*pi/n),z) for rr,z in [(r,0),(tip or r,(b-a).length)] for i in range(n)],
         [tuple(reversed(range(n))),tuple(range(n,n*2))]+[(i,(i+1)%n,(i+1)%n+n,i+n) for i in range(n)],mat,rot,a)
def pole(mat,x,y,z,h,r,tip=None,n=8):rod(mat,(x,y,z),(x,y,z+h),r,tip,n)
