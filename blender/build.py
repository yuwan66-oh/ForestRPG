"""Rebuild the cottage from Blender factory defaults. Front is -Y (+Z in Godot)."""
import bpy, math, random
from pathlib import Path
from mathutils import Vector
B = Path(__file__).resolve().parent
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
rng = random.Random(47)
mats = {}
def material(name, colors):
    palette = [bytes.fromhex(c) for c in colors.split()]
    pixels = []
    for y in range(32):
        for x in range(32):
            row, v = divmod(y,8)
            u = (x + 8*(row%2))%16
            i = 1
            if name in ('Wood','Beam','Door'):
                i = (row+x//24)%2+1 if name != 'Beam' else 1
                if v==0 or (name=='Wood' and (x+13*row)%32==0): i=0
                elif v==1 or (x//5+3*y)%13==1: i=3
            elif name in ('Stone','Tile'):
                if name=='Tile':
                    u %= 8
                    i = 1+((x+4*(row%2))//8+row)%2
                    if v==0 or u==0 or (v==1 and u in (1,7)): i=0
                    elif v==2 or u==1: i=3
                else:
                    i=1+((x+row*8)//16+row)%2
                    if not u or not v or (v in (1,7) and u in (1,15)): i=0
                    elif v==7 or u==1: i=3
            elif name=='Honey': i=min(3,y//8)
            delta = rng.choice([0,0,0,0,-9,7])
            pixels.extend([max(0,min(255,c+delta))/255 for c in palette[i]]+[1])
    img=bpy.data.images.new(name,32,32,alpha=False)
    img.pixels[:]=pixels
    img.filepath_raw=str(B/(name+'.png'))
    img.file_format='PNG'
    img.save()
    img.pack()
    m=bpy.data.materials.new(name)
    m.use_nodes=True
    n=m.node_tree
    p=n.nodes.get('Principled BSDF')
    p.inputs['Roughness'].default_value=1
    p.inputs['Specular IOR Level'].default_value=0
    t=n.nodes.new('ShaderNodeTexImage')
    t.image=img
    t.interpolation='Closest'
    t.location=(-350,250)
    n.links.new(t.outputs[0],p.inputs['Base Color'])
    if name=='Honey':
        n.links.new(t.outputs[0],p.inputs['Emission Color'])
        p.inputs['Emission Strength'].default_value=0.8
    mats[name]=m
material('Wood','633827 b46b3c c98149 e7a463')
material('Beam','341e23 593127 774332 8b5031')
material('Door','402329 804129 99532d c48846')
material('Stone','41383e 847270 9e8a79 bfa78e')
material('Tile','162c35 205158 28666a 488985')
material('Honey','ff9525 ffb733 ffd256 fff09b')
material('Leaf','243729 518035')
material('Bloom','942e1f f45b34')
verts,faces,uvs,ids=[],[],[],[]
def mesh(points,polys,mat,rot=(0,0,0),pos=(0,0,0)):
    from mathutils import Euler
    R=Euler(rot).to_matrix()
    start=len(verts)
    verts.extend(R@Vector(v)+Vector(pos) for v in points)
    for f in polys:
        faces.append([start+j for j in f])
        ids.append(list(mats).index(mat))
        a,b,c=[Vector(points[j]) for j in f[:3]]
        normal=(b-a).cross(c-a)
        axis=max(range(3),key=lambda j:abs(normal[j]))
        for j in f:
            x,y,z=points[j]
            u,v=[(y,z),(x,z),(x,y)][axis]
            if mat=='Tile': u,v=v,u
            if mat=='Door': u,v=v,u
            if mat=='Honey': v=z+.5
            uvs.append((u,v))
def box(mat,x,y,z,w,d,h,angle=0):
    mesh([(i*w/2,j*d/2,k*h/2) for k in (-1,1) for i,j in [(-1,-1),(1,-1),(1,1),(-1,1)]],
         [(3,2,1,0),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)],mat,(0,angle,0),(x,y,z))
box('Stone',0,0,.26,5.6,4.2,.52)
box('Wood',0,0,1.73,5.36,4,2.46)
mesh([(x,y,z) for y in (-2,2) for x,z in [(-2.68,2.96),(2.68,2.96),(0,5.12)]],
     [(0,1,2),(5,4,3),(0,3,4,1),(1,4,5,2),(2,5,3,0)],'Wood')
for z in (.54,2.93):
    box('Beam',0,0,z,5.62,4.22,.18)
angle=math.atan(.81)
for s in (-1,1):
    for y in (-2,0,2):
        box('Beam',s*2.66,y,1.73,.22,.23,2.55)
    box('Tile',s*1.59,0,5.23-1.59*.81,3.2/math.cos(angle),5.1,.22,s*angle)
    box('Beam',s*3.14,0,2.59,.19,5.26,.24)
    for y in (-2.56,2.56):
        box('Beam',s*1.59,y,5.22-1.59*.81,4.23,.19,.25,s*angle)
        box('Door',s*1.59,y*1.04,5.23-1.59*.81,4.22,.04,.085,s*angle)
    for x in (.69,1.22,2.16):
        box('Beam',s*x,-2.05,3.99-x*.405,.115,.15,2.12-x*.81)
    box('Beam',s*.70,-2.09,1.53,.17,.22,2.22)
    box('Beam',s*2.25,-2.14,2.59,1.0,.15,.15,-s*.72)
box('Tile',0,0,5.33,.34,5.4,.26)
box('Stone',1.63,.94,4.72,.72,.8,2.04)
box('Beam',1.63,.94,5.68,.85,.93,.15)
box('Stone',1.63,.94,5.85,.94,1,.24)
box('Beam',1.63,.94,5.98,.61,.67,.035)
box('Door',0,-2.115,1.5,1.26,.11,2.06)
box('Beam',0,-2.14,2.61,1.75,.32,.21)
for z in (.75,2.24): box('Beam',0,-2.19,z,1.24,.08,.11)
box('Honey',.41,-2.25,1.45,.12,.10,.12)
for i in range(3): box('Stone',0,-2.36-.32*i,.08*(3-i),1.82+.14*i,.48,.16*(3-i))
def window(x,y,z,w,h,side=0):
    def part(mat,u,v,t,a,b,c):
        if side: box(mat,x+side*t,y+u,z+v,c,a,b)
        else: box(mat,x+u,y-t,z+v,a,c,b)
    part('Beam',0,0,.09,w+.21,h+.22,.17)
    part('Honey',0,0,.19,w,h,.06)
    part('Beam',0,0,.24,.068,h,.07)
    part('Beam',0,.04,.24,w,.066,.07)
    part('Door',0,-h/2-.1,.16,w+.35,.135,.38)
    if z<3 and not side:
        part('Door',0,-.81,.22,w+.14,.27,.34)
        for j in range(10):
            u=(j-4.5)*.105
            v=-.57+rng.uniform(-.08,.05)
            part('Leaf',u,v,.26,.16,.19,.24)
            if j%3: part('Bloom',u,v+.08,.38,.09,.1,.09)
for s in (-1,1):
    window(1.72*s,-2,1.76,1.02,1.04)
    for y in (-1,1): window(2.68*s,y,1.73,.84,1, s)
window(0,-2,3.84,.78,.76)
data=bpy.data.meshes.new('Cottage')
data.from_pydata(verts,[],faces)
for m in mats.values(): data.materials.append(m)
for f,i in zip(data.polygons,ids): f.material_index=i
layer=data.uv_layers.new()
for loop,uv in zip(layer.data,uvs): loop.uv=uv
obj=bpy.data.objects.new('Cottage',data)
scene.collection.objects.link(obj)
obj.select_set(True)
bpy.context.view_layer.objects.active=obj
bpy.ops.export_scene.gltf(filepath=str(B.parent/'assets/models/cottage_sample.glb'),use_selection=True,export_format='GLB')
scene.world=bpy.data.worlds.new('Studio')
scene.world.color=(.34,.42,.52)
bpy.ops.object.camera_add(location=(8,-15,10))
cam=scene.camera=bpy.context.object
cam.rotation_euler=(Vector((0,0,2.6))-cam.location).to_track_quat('-Z','Y').to_euler()
cam.data.type='ORTHO'
cam.data.ortho_scale=11
bpy.ops.object.light_add(type='SUN',location=(4,-6,9))
sun=bpy.context.object
sun.rotation_euler=(-sun.location).to_track_quat('-Z','Y').to_euler()
sun.data.energy=2.6
scene.render.engine='CYCLES'
scene.cycles.samples=5
scene.cycles.use_denoising=True
scene.render.resolution_x=1000
scene.render.resolution_y=800
scene.render.resolution_percentage=100
scene.view_settings.view_transform='Standard'
scene.render.filepath=str(B/'overview.png')
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(B/'cottage_sample.blend'))
bpy.ops.render.render(write_still=True)
