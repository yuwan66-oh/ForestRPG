"""Blender 5.3.1 | Forge, outcrops and celestial dial. Run paint_eight.py first.
blender --background --python-exit-code 1 --python blender/eight.py
Provide an optional list of module IDs after -- to export only those GLBs.
"""
import bpy
from mathutils import Vector, Euler
from math import pi, tau, sin, cos
import struct
import sys
import json
from pathlib import Path

BASE=Path(__file__).resolve().parent
OUT=BASE.parent/'assets/models'
ONLY=set(sys.argv[sys.argv.index('--')+1:]) if '--' in sys.argv else set()
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene
mats={}
for path in sorted((BASE/'eight_art').glob('*.png')):
    key=path.stem[4:]
    glow=key in ['Star','Ember']
    mat=bpy.data.materials.new(('Honey' if glow else '')+'Eight'+key)
    tree=mat.node_tree
    shader=tree.nodes.get('Principled BSDF')
    for k,v in [('Metallic',0.),('Specular IOR Level',0.),('Roughness',1.)]:
        shader.inputs[k].default_value=v
    sampler=tree.nodes.new('ShaderNodeTexImage')
    sampler.image=bpy.data.images.load(str(path))
    sampler.interpolation='Closest'
    sampler.location=(-410,250)
    tree.links.new(sampler.outputs[0],shader.inputs['Base Color'])
    if glow:
        tree.links.new(sampler.outputs[0],shader.inputs['Emission Color'])
        shader.inputs['Emission Strength'].default_value=.55
    mats[key]=mat

vertices=[]
faces=[]
paint=[]
uv=[]


def skin(key, bottom, top, xyz, rot=(0,0,0)):
    points=bottom+top
    n=len(bottom)
    quads=[tuple(reversed(range(n))),tuple(range(n,2*n))]
    quads.extend((j,(j+1)%n,n+(j+1)%n,n+j) for j in range(n))
    offset=len(vertices)
    mat=Euler(rot).to_matrix()
    vertices.extend(Vector(xyz)+mat@Vector(p) for p in points)
    for face in quads:
        faces.append(tuple(offset+i for i in face))
        paint.append(key)
        a,b,c=[Vector(points[i]) for i in face[:3]]
        normal=(b-a).cross(c-a)
        axis=max(range(3),key=lambda i:abs(normal[i]))
        for i in face:
            x,y,z=points[i]
            u,v=[(y,z),(x,z),(x,y)][axis]
            uv.append((.18+u*.67+offset%23*.024,.31+v*.67+offset%19*.043))


def block(key,x,y,z,w,d,h,angle=0,yaw=0,taper=1.):
    def ring(f,s):
        return [(a*w*f/2,b*d*f/2,s*h/2) for a,b in [(-1,-1),(1,-1),(1,1),(-1,1)]]
    skin(key,ring(1,-1),ring(taper,1),(x,y,z),(0,angle,yaw))


def rod(key,a,b,r,end=None,n=8):
    v=Vector(b)-Vector(a)
    def ring(w,h):
        return [(cos(tau*i/n+pi/8)*w,sin(tau*i/n+pi/8)*w,h) for i in range(n)]
    skin(key,ring(r,0),ring(r if end is None else end,v.length),a,v.to_track_quat('Z','Y').to_euler())


def pole(key,x,y,z,h,r,end=None,n=8):
    rod(key,(x,y,z),(x,y,z+h),r,end,n)


def gem(key,a,b,r):
    middle=Vector(a).lerp(Vector(b),.68)
    rod(key,a,middle,r*.72,r,5)
    rod(key,middle,b,r,.012,5)


def emit(name):
    if not ONLY or name in ONLY:
        mesh=bpy.data.meshes.new('eight_'+name)
        mesh.from_pydata(vertices,[],faces)
        keys=sorted(set(paint))
        for k in keys:mesh.materials.append(mats[k])
        for i,p in enumerate(mesh.polygons):p.material_index=keys.index(paint[i])
        layer=mesh.uv_layers.new()
        assert len(layer.data)==len(uv)
        for v,q in zip(layer.data,uv):v.uv=q
        mesh.update()
        obj=bpy.data.objects.new(mesh.name,mesh)
        scene.collection.objects.link(obj)
        obj.select_set(True)
        bpy.context.view_layer.objects.active=obj
        path=OUT/(obj.name+'.glb')
        bpy.ops.export_scene.gltf(filepath=str(path),use_selection=True,export_format='GLB',export_image_format='AUTO')
        obj.select_set(False)
        blob=path.read_bytes()
        length=struct.unpack_from('<I',blob,12)[0]
        doc=json.loads(blob[20:20+length])
        for s in doc['samplers']:s.update(magFilter=9728,minFilter=9728)
        for m in doc['materials']:
            pbr=m['pbrMetallicRoughness']
            pbr.update(metallicFactor=0,roughnessFactor=1)
            m.setdefault('extensions',{})['KHR_materials_specular']={'specularFactor':0}
        if 'KHR_materials_specular' not in doc.setdefault('extensionsUsed',[]):
            doc['extensionsUsed'].append('KHR_materials_specular')
        raw=json.dumps(doc,separators=(',',':')).encode()
        raw+=b' '*(-len(raw)%4)
        path.write_bytes(blob[:8]+struct.pack('<II',len(blob)+len(raw)-length,len(raw))+b'JSON'+raw+blob[20+length:])
        print('MODULE',name,len(vertices),len(faces),path.stat().st_size)
    for entries in [vertices,faces,paint,uv]:entries.clear()


# The coal bed is a separate lower chamber. The brass chimney narrows in
# steps so the hot face remains visible at the exploration camera angle.
for layer in range(3):
    block('Basalt',-.53,.22,.124+layer*.233,1.54-.1*layer,1.14-.06*layer,.231)
block('Steel',-.53,.20,.74,1.58,1.24,.12)
block('Ash',-.53,.37,1.10,1.32,.67,.67)
for side in [-1,1]:
    block('Basalt',-.53+side*.583,-.09,1.1,.22,.66,.67)
    block('Brass',-.53+side*.583,-.436,1.1,.063,.035,.65)
    for z in [.89,1.32]:block('Brass',-.53+side*.583,-.465,z,.12,.045,.078)
block('Ember',-.53,-.04,1.05,.92,.285,.51)
for i in range(15):
    block('Ember' if i%3 else 'Flag',-.94+.196*(i%5),-.16-.083*(i//5),.857+.037*(i%3),.19,.17,.13,.45*i,i*.34)
for i in range(6):block('Ash',-.925+.158*i,-.415,.947,.036,.045,.35)
block('Steel',-.53,-.419,.865,1.012,.078,.061)
block('Steel',-.53,.17,1.45,1.55,1.19,.123)
block('Brass',-.53,.17,1.74,1.51,1.13,.49,taper=.53)
for i in range(4):block('Basalt',-.53,.17,2.094+i*.19,.77,.59,.18)
for z in [1.99,2.59,2.83]:block('Steel',-.53,.17,z,.86,.69,.09)
block('Ash',-.53,.17,2.88,.67,.51,.012)
for j in range(3):
    block('Brass',-.53,-.19,2.202+j*.177,.13,.055,.13,pi/4)
# Hand tools, a strapped stump and an anvil with a tapered horn.
block('Birch',.91,.52,1.14,.13,.14,2.33)
block('Birch',.66,.51,2.28,1.28,.15,.14)
block('Brass',.91,.51,2.47,.15,.16,.156,pi/4)
for i in [-1,1]:block('Brass',.44+i*.215,.427,2.12,.04,.055,.26)
block('Flag',.44,.44,1.818,.619,.051,.594)
for i in range(-3,4):block('Flag',.44+.087*i,.44,1.52,.083,.051,.075+.065*(3-abs(i)))
block('Brass',.44,.4,1.811,.059,.041,.39,-.36)
block('Star',.383,.4,1.958,.317,.049,.116,-.36)
pole('Birch',.578,-.258,-.017,.60,.447,.397,11)
for z in [.098,.475]:pole('Steel',.578,-.258,z,.065,.448 if z<.3 else .422,n=11)
block('Steel',.578,-.258,.686,.694,.484,.23,taper=.64)
block('Steel',.578,-.258,.866,.43,.273,.19,taper=1.72)
block('Ash',.578,-.258,1.019,.899,.462,.14)
block('Steel',.578,-.258,1.108,.915,.479,.05)
rod('Steel',(.98,-.258,1.02),(1.45,-.258,1.13),.18,.032,6)
rod('Birch',(.14,-.532,1.135),(.731,-.174,1.178),.031)
block('Steel',.711,-.198,1.223,.181,.311,.174,yaw=.61)
for x in [-1.134,-.92,-.7,-.46,-.24]:
    rod('Birch',(x,-.55,.161),(x+.049,-.455,.51),.089)
emit('smith')

pole('Basalt',0,0,-.058,.203,.61,.51,9)
for i in range(8):
    x=.423*cos(tau*i/8)
    y=.321*sin(tau*i/8)
    block('Steel' if i%3==0 else 'Basalt',x,y,.137,.295,.243,.191,.37*i,.71*i)
for i in range(5):
    a=2.4*i
    x=.201*cos(a)
    y=.171*sin(a)
    gem('Star' if i%2==0 else 'Aster',(x,y,.058),(x*2.1,y*1.64,.57+.052*i),.117)
gem('Star',(0,0,.113),(.088,.028,.902),.194)
emit('seam')

# West bank. A pierced astrolabe held by two reliquaries. The rotating
# star chart is a live spatial shader inside the empty circular aperture.
for i, side in enumerate([-1,1]):
    x=side*1.31
    for z,w,h,ink in [(.16,.88,.32,'Basalt'),(.38,.73,.15,'Brass'),(.91,.63,.97,'Steel'),
                       (1.42,.71,.13,'Brass'),(1.58,.78,.2,'Basalt'),(1.75,.52,.18,'Brass')]:
        block(ink,x,0,z,w,w,h,taper=.86 if z<1. else 1.)
    block('Aster',x,-.33,.91,.28,.048,.77)
    for h in [.63,1.16]:block('Brass',x,-.364,h,.24,.041,.11)
    block('Star',x,-.375,.91,.183,.057,.183,pi*.25)
    gem('Star',(x,0,1.8),(x+.09*side,0,2.44),.21)
    for j in range(4):
        dx=x+side*(.26+.142*j)
        z=.47-.09*j
        block('Basalt',dx,.065,z*.5,.213,.642,z,.04*side)
        block('Brass',dx,.065,z,.212,.658,.071)
block('Basalt',0,0,.116,2.06,.72,.23)
block('Steel',0,0,.27,1.92,.59,.1)
for s in range(24):
    rad=tau*s/24
    for r,size,offset,ink in [(1.18,.105,.0,'Basalt'),(1.18,.043,-.165,'Brass'),(1.041,.044,-.061,'Aster')]:
        def at(t):
            return (r*sin(t),offset,1.445+r*cos(t))
        rod(ink,at(rad-.135),at(rad+.135),size,n=6)
    x,z=1.19*sin(rad),1.445+1.19*cos(rad)
    if s%3==0:
        block('Brass',x,-.18,z,.265,.21,.265,rad+pi*.25)
        block('Ember' if s%2 else 'Star',x,-.298,z,.156,.062,.156,rad+pi*.25)
    else:
        block('Star',x,-.225,z,.051,.05,.113,rad)
for j in range(-2,3):
    z=2.54-.026*j*j
    gem('Brass',(j*.167,0,z),(j*.226,0,z+.62-.115*abs(j)),.116)
block('Star',0,-.242,2.76,.286,.12,.286,pi*.25)
emit('dial')

if not ONLY:
    for i,obj in enumerate(scene.objects):obj.location.x=i*4.1
    for image in bpy.data.images:
        if image.source=='FILE':
            image.pack()
            image.filepath_raw='//eight_art/'+Path(image.filepath).name
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.wm.save_as_mainfile(filepath=str(BASE/'eight.blend'),compress=True)
