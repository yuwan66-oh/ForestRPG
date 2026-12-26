"""Standalone Blender 5.3 kit. The low-poly primitives share the v6 coordinate convention.
Run after paint_seven.py. Optional: -- beacon to export just one module.
"""
import bpy, sys, random, math, struct, json
from pathlib import Path
from mathutils import Euler, Vector
from math import sin, cos, pi, tau, atan2, hypot

B=Path(__file__).resolve().parent
DEST=B.parent/'assets/models'
DEST.mkdir(parents=True,exist_ok=True)
args=set(sys.argv[sys.argv.index('--')+1:]) if '--' in sys.argv else set()
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene
mats={}
for path in sorted((B/'seven_art').glob('*.png')):
    name=path.stem.removeprefix('VII')
    mat=bpy.data.materials.new('V7'+name)
    nodes=mat.node_tree
    p=nodes.nodes.get('Principled BSDF')
    p.inputs['Roughness'].default_value=1.
    p.inputs['Specular IOR Level'].default_value=0.
    p.inputs['Metallic'].default_value=0.
    t=nodes.nodes.new('ShaderNodeTexImage')
    t.image=bpy.data.images.load(str(path))
    t.interpolation='Closest'
    t.location=(-380,280)
    nodes.links.new(t.outputs[0],p.inputs['Base Color'])
    if name in ('Amber','Crystal'):
        mat.name='HoneySeven'+name
        nodes.links.new(t.outputs[0],p.inputs['Emission Color'])
        p.inputs['Emission Strength'].default_value=.68
    if name in ('Rime','Autumn'):
        mat.name='Canopy'+name
        # Attach the alpha channel for .blend after GLB export. One shared RGBA sampler.
    mats[name]=mat

verts=[];faces=[];uvs=[];ids=[]
def pixel_sampler(path, module):
    """Keep the GLB portable. A single RGBA image supplies cutout colour and alpha."""
    data=path.read_bytes()
    size=struct.unpack_from('<I',data,12)[0]
    doc=json.loads(data[20:20+size])
    for sampler in doc['samplers']:
        sampler.update(minFilter=9728,magFilter=9728)
    for mat in doc['materials']:
        if mat['name'].startswith('Canopy'):
            mat.update(doubleSided=True,alphaMode='MASK',alphaCutoff=.5)
        if module in ('cutter','lotus') and mat['name'] in ('V7Cream','V7Sea','V7Red'):
            mat.update(doubleSided=True)
    raw=json.dumps(doc,separators=(',',':')).encode()
    raw+=b' '*(-len(raw)%4)
    path.write_bytes(data[:8]+struct.pack('<II',len(data)-size+len(raw),len(raw))+b'JSON'+raw+data[20+size:])


def emit(name):
    if not args or name in args:
        mesh=bpy.data.meshes.new('seven_'+name)
        mesh.from_pydata(verts,[],faces)
        used=sorted(set(ids))
        for k in used:mesh.materials.append(mats[k])
        for poly,k in zip(mesh.polygons,ids):poly.material_index=used.index(k)
        if 'Rime' in used or 'Autumn' in used:
            normals=[]
            for face, key in zip(mesh.polygons, ids):
                for index in face.vertices:
                    x,y,_=mesh.vertices[index].co
                    normals.append(Vector((x*.28,y*.28,1.)).normalized() if key in ('Rime','Autumn') else face.normal)
            mesh.normals_split_custom_set(normals)
        layer=mesh.uv_layers.new()
        for loop,uv in zip(layer.data,uvs):loop.uv=uv
        obj=bpy.data.objects.new(mesh.name,mesh)
        scene.collection.objects.link(obj)
        obj.select_set(True)
        bpy.context.view_layer.objects.active=obj
        bpy.ops.export_scene.gltf(filepath=str(DEST/(mesh.name+'.glb')),use_selection=True,export_format='GLB',export_image_format='AUTO')
        pixel_sampler(DEST/(mesh.name+'.glb'),name)
        obj.select_set(False)
        print('MODULE',name,len(verts),len(faces))
    for q in [verts,faces,uvs,ids]:q.clear()
def geom(k,vs,fs,pos=(0,0,0),rot=(0,0,0),density=.40,tex=None):
    base=len(verts);R=Euler(rot).to_matrix()
    verts.extend(R@Vector(v)+Vector(pos) for v in vs)
    for f in fs:
        faces.append([base+i for i in f])
        ids.append(k)
        a,b,c=(Vector(vs[j]) for j in f[:3])
        norm=(b-a).cross(c-a)
        axis=max(range(3),key=lambda i:abs(norm[i]))
        for j in f:
            x,y,z=vs[j]
            u,v=[(y,z),(x,z),(x,y)][axis]
            uvs.append(tex[j] if tex else (u*density+.327,v*density+.17))
def box(k,x,y,z,w,d,h,tilt=0,yaw=0,pitch=0):
    geom(k,[(a*w*.5,b*d*.5,c*h*.5) for c in (-1,1) for a,b in [(-1,-1),(1,-1),(1,1),(-1,1)]],
         [(3,2,1,0),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)],(x,y,z),(pitch,tilt,yaw))
def tube(k,points,pos=(0,0,0),rot=(0,0,0),density=.40):
    n=len(points)//2
    geom(k,points,[tuple(reversed(range(n))),tuple(range(n,2*n))]+[(i,(i+1)%n,(i+1)%n+n,i+n) for i in range(n)],pos,rot,density)
def rod(k,a,b,r,r2=None,n=8,turn=0):
    a,b=Vector(a),Vector(b)
    u=(b-a).to_track_quat('Z','Y').to_euler()
    tube(k,[(rr*cos(i*tau/n+turn),rr*sin(i*tau/n+turn),z) for rr,z in [(r,0),(r2 if r2!=None else r,(b-a).length)] for i in range(n)],a,u)
def pole(k,x,y,z,h,r,r2=None,n=8,turn=0):rod(k,(x,y,z),(x,y,z+h),r,r2,n,turn)
def beam(k,a,b,w,d=None):
    a,b=Vector(a),Vector(b)
    m=(a+b)/2
    geom(k,[(i*w*.5,j*(d or w)*.5,t*(b-a).length*.5) for t in (-1,1) for i,j in [(-1,-1),(1,-1),(1,1),(-1,1)]],
         [(3,2,1,0),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)],m,(b-a).to_track_quat('Z','Y').to_euler())
def octagon(k,w,d,z,h,cut=.14,shrink=0,density=.4):
    vs=[]
    for i,t in enumerate([z,z+h]):
        a=w/2-shrink*i;b=d/2-shrink*i;c=min(a*.4,b*.4,cut)
        vs.extend([(x,y,t) for x,y in [(-a+c,-b),(a-c,-b),(a,-b+c),(a,b-c),(a-c,b),(-a+c,b),(-a,b-c),(-a,-b+c)]])
    tube(k,vs,density=density)
def star(k,x,y,z,s):
    box(k,x,y,z,s,s*.22,s,pi/4)
    for i in (-1,1):box(k,x,y,z+i*s*.8,s*.32,s*.21,s*.32,pi/4)


def terrain(winter):
    key = 'Ridge' if winter else 'Harbor'
    a, b = (-3,11) if winter else (6,20)
    xs = [-172,-55,55,172]
    zs = [-172,-50,a,b,50,172]
    us = [0.,9/128,119/128,1.]
    vs = [1.,114/128,.5-a/128,.5-b/128,14/128,0.]
    for i,x in enumerate(xs[:-1]):
        r = xs[i+1]
        for j,z in enumerate(zs[:-1]):
            q=zs[j+1]
            h=-.32 if j==2 and not winter else 0
            geom(key, [(x,-q,h),(r,-q,h),(r,-z,h),(x,-z,h)], [(0,1,2,3)],
                 tex=[(us[i],vs[j+1]),(us[i+1],vs[j+1]),(us[i+1],vs[j]),(us[i],vs[j])])
        if not winter:
            for z in [a,b]:
                geom('Wall',[(x,-z,-1.6),(r,-z,-1.6),(r,-z,0),(x,-z,0)],
                     [(0,1,2,3) if z==a else (3,2,1,0)])
    emit(key.lower())


def tree(winter):
    """Bent leaf cards radiate from branch tips on staggered whorls."""
    rng=random.Random(144+int(winter))
    pole('Timber',0,0,-.31,6.31 if winter else 4.56,.37,.079,9)
    for j in range(6):
        a=j*tau/6
        rod('Timber',(.7*cos(a),.7*sin(a),-.19),(0,0,.69),.13,.218,5)

    def spray(pos,angle,span,length,drop):
        # Bending along both axes keeps the silhouette alive at -29 degrees.
        vs=[]; fs=[]; uv=[]
        for y in range(4):
            v=y/3
            for x in range(4):
                u=x/3-.5
                across=span*u*(.77+.48*v)
                along=v*length
                vs.append((along,across, .18*length*sin(v*pi)-v*v*drop + u*u*.43*span))
                uv.append((u+.5,1-v))
        for row in range(3):
            for col in range(3):
                a=row*4+col
                fs.append((a,a+4,a+5,a+1))
        geom('Rime' if winter else 'Autumn',vs,fs,pos,(0,0,angle),tex=uv)

    if winter:
        for i in range(7):
            count=11-i
            length=2.44-i*.279
            h=2.0+i*.695
            for j in range(count):
                a=j*tau/count+i*.64+rng.uniform(-.11,.11)
                dx=cos(a); dy=sin(a)
                r=length*rng.uniform(.81,1.14)
                z=h+rng.uniform(-.19,.13)
                rod('Timber',(0,0,z),(dx*r*.78,dy*r*.78,z-.26),.078,.02,5)
                spray((0,0,z+.07),a,r*1.02,r,.62 if i<5 else .43)
                for sign in (-1,1):
                    spray((dx*r*.33,dy*r*.33,z),a+sign*.39,r*.46,r*.57,.53)
        for j in range(6):
            spray((0,0,6.82),j*tau/6,.72,.55,.70)
    else:
        for j in range(9):
            a=j*2.4
            z=3.32+j*.278
            r=1.57 if j<6 else .57
            x=cos(a)*r; y=sin(a)*r
            rod('Timber',(0,0,1.4+j*.27),(x,y,z),.186,.073,6)
            for k in range(9):
                angle=k*tau/9+a
                for rise in [0,.61]:
                    spray((x,y,z+rise),angle+.63*rise,1.61,1.62-rise*.64,rng.uniform(.37,.66))
    emit('pine' if winter else 'maple')


def cliffs(winter):
    wall,top,accent=('Schist','Frost','Slate') if winter else ('Wall','Stucco','Brick')
    rng=random.Random(185231)
    for name,w,d,h in [('step',3.,2.6,1.24),('bank',5.6,4.2,2.8),('cliff',8.4,6.4,4.5)]:
        octagon(wall,w-.2,d-.2,-h,h-.086,.17)
        for j in range(math.ceil(h/.8)):
            z=-.16-j*.8
            for side in (-1,1):
                for turn in (False,True):
                    span=(d if turn else w)-.43
                    sidepos=((w if turn else d)*.5-.11)*side
                    start=-span*.5
                    while start < span*.5-.021:
                        length=min(span*.5-start,rng.uniform(.53,1.7))
                        mid=start+length*.5
                        start+=length
                        width=rng.uniform(.21,.32)
                        box(rng.choice([wall,wall,wall,accent]),sidepos if turn else mid,mid if turn else sidepos,
                            z-.39,width if turn else length-.01,length-.01 if turn else width,.79)
        octagon(accent,w+.053,d+.053,-.32,.164,.16)
        octagon(top,w,d,-.17,.17,.13)
        for side in (-1,1):
            for i in range(round(w*1.78)):
                dr=rng.uniform(.081,.36)
                if winter:
                    box('Frost',rng.uniform(-.45,.45)*w,side*d*.5,-dr*.51-.019,.284,.131,dr)
                elif i%2:
                    box('Gold',rng.uniform(-.46,.46)*w,side*d*.5,-.234,.11,.085,.11,pi/4)
        emit(('frost_' if winter else 'cape_')+name)
    for i in range(9):
        a=i*2.4
        x=cos(a)*(0 if not i else 2.38)
        y=sin(a)*(0 if not i else 1.43)
        h=rng.uniform(2.2,4.13) if i else 5.43
        r=rng.uniform(.83,1.76)
        pole(wall,x,y,-.38,h,r*1.17,r,7,a)
        pole(top,x,y,h-.54,.33,r*1.092,r*.88,7,a)
        if winter:
            for j in range(6):
                t=j*tau/6
                pole('Frost',x+.963*r*cos(t),y+.963*r*sin(t),h-.95,.59,.084,.29,5,t)
    emit('massif' if winter else 'bluff')


for cold in (False,True):
    terrain(cold)
    tree(cold)
    cliffs(cold)


def cabin(winter):
    wall = 'Pine' if winter else 'Stucco'
    trim = 'Timber' if winter else 'Sea'
    roof = 'Slate' if winter else 'Roof'
    octagon('Schist' if winter else 'Wall',6.,4.6,-.21,.76)
    box(wall,0,0,1.87,5.81,4.43,2.77)
    geom(wall,[(-2.905,y,3.24) for y in (-2.215,2.215)]+[(2.905,y,3.24) for y in (-2.215,2.215)]
         +[(0,y,5.35) for y in (-2.215,2.215)],[(0,2,4),(1,5,3)])
    for s in (-1,1):
        a=s*.631
        box(roof,1.69*s,0,4.12,4.25,5.46,.29,a)
        for y in (-2.73,2.73):
            box(trim,1.69*s,y,4.09,4.34,.18,.32,a)
        if winter:
            box('Frost',1.69*s,0,4.35,4.23,5.54,.229,a)
            for i in range(16):
                x=s*(i+.5)*.208
                z=5.53-abs(x)*.728
                h=.233+.17*sin(i*31.145)
                pole('Ice',x,-2.865,z-.25-h,h,.012,.077,5)
        for y in (-2.18,0,2.18):
            box(trim,2.88*s,y,1.93,.22,.24,3.15)
        box('Timber',s*3.34,0,2.82,.206,5.76,.22)
        box(trim,0,2.206*s,3.10,5.86,.23,.21)
        for z in [.83,2.54]:
            box(trim,2.9*s,0,z,.17,4.53,.16)
        for x in (1.06,2.51):
            box(trim,s*x,-2.27,1.83,.151,.18,2.62)
        for x in (1.75*s,):
            box('Timber',x,-2.297,1.71,1.34,.29,1.51)
            box('Amber',x,-2.45,1.71,1.11,.052,1.24)
            for k in (-.19,.19):
                box(trim,x+k,-2.49,1.71,.064,.062,1.26)
            box(trim,x,-2.49,1.84,1.17,.062,.069)
            box('Frost' if winter else 'Red',x,-2.52,1.027,1.41,.38,.116)
        for y in (-1.,1.):
            box(trim,s*2.98,y,1.76,.25,1.39,1.59)
            box('Amber',s*3.106,y,1.76,.038,1.19,1.39)
            box(trim,s*3.14,y,1.76,.054,.096,1.41)
            box(trim,s*3.14,y,1.86,.054,1.23,.096)
    box('Timber',0,-2.33,1.33,1.76,.24,2.72)
    box('Red' if not winter else 'Sea',0,-2.47,1.29,1.39,.12,2.59)
    for s in (-1,1):
        box('Gold',0,-2.55,1.32+s*.72,1.4,.06,.074)
    star('Amber',0,-2.59,1.54,.42)
    box(roof,0,-2.76,2.71,2.12,1.27,.22,pitch=.27)
    if winter:
        box('Frost',0,-2.76,2.87,2.2,1.27,.16,pitch=.27)
    for j in range(3):
        box('Pine',0,-2.69-j*.27,.128-j*.044,2.04,.336,.058)
    rod('Timber',(0,-2.87,5.41),(0,2.87,5.41),.18)
    box('Brick',1.66,.88,4.78,.83,.77,2.65)
    box('Frost' if winter else 'Wall',1.66,.88,6.05,.99,.88,.29)
    box('Ink',1.66,.88,6.199,.64,.56,.02)
    for r,colour,y in [(.74,trim,-2.29),(.65,'Gold',-2.365),(.55,'Night',-2.411)]:
        rod(colour,(0,-2.20,4.07),(0,y,4.07),r,n=12)
    star('Amber',0,-2.463,4.07,.41)
    if not winter:
        pole('Gold',0,0,5.41,1.85,.061)
        box('Red',.64,0,6.81,1.22,.079,.64)
        star('Cream',.46,-.062,6.81,.29)
    emit('lodge' if winter else 'keeper')


for cold in (False, True):
    cabin(cold)

# The beacon and the balcony are separate. Their top lies exactly on the landing.
for z,h,r1,r2,k in [(0,.51,2.26,2.16,'Wall'),(.51,1.44,2.16,2.02,'Stucco'),(1.95,1.23,2.02,1.88,'Brick'),
                    (3.18,1.29,1.88,1.78,'Stucco'),(4.47,1.13,1.78,1.66,'Brick'),(5.60,.17,2.48,2.48,'Timber')]:
    pole(k,0,0,z,h,r1,r2,16,pi/16)
for i in range(12):
    a=i*tau/12
    x=cos(a); y=sin(a)
    rod('Timber',(x*1.56,y*1.56,4.57),(x*2.3,y*2.3,5.64),.093)
for h,r in [(1.23,2.09),(3.87,1.78)]:
    for j in range(4):
        a=j*pi*.5
        box('Roof',r*cos(a),r*sin(a),h,.24,.64,.93,yaw=a)
        box('Amber',(r+.129)*cos(a),(r+.129)*sin(a),h,.045,.45,.69,yaw=a)
emit('beacon_base')
pole('Brick',0,0,.002,1.35,1.59,1.27,16,pi/16)
pole('Timber',0,0,1.33,.19,1.39,1.38,16,pi/16)
pole('Amber',0,0,1.52,1.89,1.13,1.13,12)
for j in range(12):
    a=j*tau/12
    pole('Roof',1.16*cos(a),1.16*sin(a),1.5,1.94,.095,n=6)
for h in [1.76,2.97,3.4]:
    pole('Gold',0,0,h,.085,1.24,n=12)
pole('Roof',0,0,3.41,.33,1.73,1.53,12)
pole('Red',0,0,3.74,1.27,1.53,.31,12)
pole('Gold',0,0,5.,.21,.38,.19)
pole('Ink',0,0,5.15,1.32,.046)
star('Gold',0,0,6.4,.39)
box('Cream',.66,0,5.87,1.32,.036,.43)
emit('beacon')

# Clock, moving hands, a broken pair of buttresses and a bronze tuning fork.
box('Schist',0,0,2.94,5.57,2.432,5.91)
for y in [-1.25,1.25]:
    for s in [-1,1]:
        x=s*2.49
        box('Slate',x,y,3.38,.72,.64,6.94)
        box('Gold',x,y,1.44,.78,.71,.16)
        for z in [.26,5.79,6.46]:
            box('Frost',x,y,z,.85,.81,.21)
        pole('Slate',x,y,6.91,1.51,.54,.06,6)
        pole('Gold',x,y,8.39,.25,.095)
        star('Crystal',x,y-.044,3.1,.49)
for z in [.24,1.01,5.68]:
    box('Slate',0,0,z,5.75,2.64,.33)
    box('Frost',0,0,z+.19,5.87,2.79,.19)
for s in [-1,1]:
    box('Slate',1.39*s,0,6.81,3.58,3.26,.29,.59*s)
    box('Frost',1.39*s,0,7.,3.58,3.23,.197,.59*s)
    # Frozen pendulum weights.
    pole('Gold',s*1.49,-1.44,1.58,1.51,.063)
    star('Amber',s*1.49,-1.51,1.47,.26)
for level,r,k in [(-1.485,2.36,'Ink'),(-1.545,2.234,'Gold'),(-1.62,2.156,'Night'),(-1.66,1.756,'Sea'),(-1.696,1.704,'Night')]:
    rod(k,(0,-1.21,3.59),(0,level,3.59),r,n=40)
for j in range(48):
    a=j*tau/48
    x,z=sin(a),cos(a)
    large=j%4==0
    box('Amber' if large else 'Frost',1.937*x,-1.673,3.59+1.937*z,.116 if large else .037,.11,.413 if large else .138,a)
    if j%6==0:
        star('Crystal',1.45*x,-1.76,3.59+1.45*z,.19)
        beam('Sea',(.37*x,-1.74,3.59+.37*z),(.98*x,-1.74,3.59+.98*z),.044)
pole('Gold',0,0,7.9,1.42,.067)
star('Amber',0,0,9.18,.41)
emit('clock')
for length,id in [(1.27,'hour'), (1.73,'minute')]:
    box('Gold',0,0,length*.36,.085,.072,length*1.19)
    star('Amber',0,-.056,length*.84,.195)
    rod('Gold',(0,0,0),(0,-.123,0),.211,n=12)
    emit(id)
for s in (-1,1):
    h=4.51 if s>0 else 2.91
    box('Schist',s*1.96,0,h*.5,1.07,1.45,h)
    for level in (0.,h-1.,h-.26):
        box('Slate',s*1.96,0,level,1.27,1.57,.29)
        box('Frost',s*1.96,0,level+.18,1.31,1.59,.09)
    star('Gold',s*1.96,-.761,1.21,.367)
    for i in range(4 if s>0 else 2):
        x=(1.66-.373*i)*s
        box('Schist',x,0,h+.09+i*.216,.593,1.37,.546,.439*s)
        box('Frost',x,0,h+.36+i*.216,.589,1.41,.186,.439*s)
emit('ruin')
pole('Schist',0,0,0,.23,.88,.793,8)
pole('Gold',0,0,.23,.11,.73,.73)
for s in [-1,1]:
    box('Slate',s*.57,0,1.38,.179,.36,2.28)
    star('Crystal',s*.57,-.18,2.55,.215)
box('Gold',0,0,2.27,1.44,.37,.163)
pole('Gold',0,0,1.13,.215,.48,.364,12)
pole('Gold',0,0,1.345,.53,.364,.29,12)
pole('Gold',0,0,1.87,.21,.29,.097,12)
pole('Timber',0,0,2.07,.26,.079)
pole('Amber',0,0,.955,.28,.106)
emit('toll')
for i in range(10):
    a=i*2.4
    x=cos(a)*1.79
    y=sin(a)*.36
    h=2.6+1.13*sin(a*2)
    pole('Ice',x,y,-.06,h,.64,.33,6)
    pole('Crystal',x,y,h-.06,.63,.33,.021,6)
emit('seal')

# Quay modules. Leave the deck level clear and attach bollards separately.
for i in range(12):
    y=(i-5.5)*.33333333
    box('Dock' if i%3 else 'Pine',0,y,-.084,3.96,.322,.168)
    for s in [-1,1]:
        box('Ink',s*1.49,y,.0007,.068,.068,.012)
for s in [-1,1]:
    box('Timber',s*1.53,0,-.23,.29,4.,.21)
    for j in [-1,1]:
        pole('Timber',s*1.72,j*1.58,-1.31,1.29,.146)
emit('jetty')
pole('Timber',0,0,-1.,1.9,.174)
for h in [.618,.71,.813]:
    pole('Cream',0,0,h,.086,.194)
emit('post')
for i in range(3):
    a=i*tau/3
    x=cos(a)*.46; y=sin(a)*.46
    pole('Dock',x,y,0,.88,.436,.428,10)
    for z in (.119,.715):
        pole('Ink',x,y,z,.091,.456,.456,10)
    pole('Timber',x,y,.878,.04,.366,.366,10)
emit('barrels')
for k,col in enumerate(['Red','Sea']):
    for s in [-1,1]:
        for v in [-1,1]:
            pole('Pine',2.*s,1.02*v,0,2.93,.097)
        box('Timber',2.*s,0,2.62,.19,2.61,.19)
        for i in range(11):
            mat=col if i%2==0 else 'Cream'
            box(mat,(i-5)*.419,s*.76,2.96,.418,1.81,.097,pitch=-.51*s)
            box(mat,(i-5)*.419,s*1.535,2.414,.418,.089,.293)
            box(mat,(i-5)*.419,s*1.535,2.273,.24,.074,.24,pi/4)
        for h,m,r in [(1.74,'Timber',.17),(1.82,'Amber',.216),(2.2,'Timber',.17)]:
            pole(m,s*1.985,-1.32,h,.38 if m=='Amber' else .081,r)
    box('Pine',0,-.8,.48,3.81,.71,.96)
    box('Timber',0,-.8,.99,4.01,.84,.116)
    for i in range(5):
        x=(i-2)*.744
        box('Cream',x,-.86,1.098,.723,.698,.098)
        for j in range(8):
            v=-1.031+j//3*.203
            u=x+(j%3-1)*.203
            pole(['Cherry','Gold','Leaf','Sea','Red'][(i+k)%5],u,v,1.149,.147,.104,.079,6)
        star('Gold',x,-1.21,.66,.134)
    for i in range(3):
        box('Timber',0,1.04,.42+.602*i,3.97,.629,.083)
        for j in range(9):
            x=(j-4)*.408
            pole(['Sea','Red','Gold','Pine'][(j+i)%4],x,.97,.465+.602*i,.327,.169,.084,8)
            pole('Amber',x,.97,.731+.602*i,.071,.086)
    emit('market_'+col.lower())

# Sharp bows, painted gunwales, bright sail with a sewn diamond and tied rigging.
for tall in [False,True]:
    plan=[(-2.79,0),(-1.63,-.824),(.12,-.987),(2.11,-.789),(2.36,0),
          (2.11,.789),(.12,.987),(-1.63,.824)]
    for z,h,r,k in [(-.39,.57,.78,'Timber'),(.18,.237,1.,'Sea'),(.417,.093,1.04,'Gold')]:
        tube(k,[(x*sc,y*sc,b) for b,sc in [(z,r),(z+h,min(1.05,r+.22))] for x,y in plan])
    for j in range(8):
        a,b=plan[j],plan[(j+1)%8]
        beam('Red',(a[0],a[1],.629),(b[0],b[1],.629),.131,.24)
    for x in (-1.633,-.72,.22,1.3):
        box('Pine',x,0,.61,.36,1.407,.178)
    box('Timber',0,0,.528,3.21,1.32,.03)
    pole('Timber',-.54,0,.516,5.22 if tall else 2.1,.09,.056)
    if tall:
        beam('Pine',(-.57,0,1.558),(1.96,0,1.558),.091)
        for j in range(16):
            for row in range(2):
                z=1.59+j*.21
                vs=[]
                for edge in (j,j+1):
                    f=edge/16
                    w=(1.-f)*2.36+.088
                    xs=(-.418,-.418+w*.5,-.418+w)
                    for x in xs[row:row+2]:
                        vs.append((x,-.17*sin(f*pi)-.073*sin((x+.42)*1.26),1.59+edge*.21))
                geom('Red' if j in (0,1,12,13) else 'Cream',vs,[(0,1,3,2)])
        star('Sea',.29,-.31,2.59,.61)
        star('Red',.29,-.392,2.59,.26)
        box('Red',-.07,0,5.53,.983,.07,.413)
        for x in [-2.72,2.14]:
            rod('Timber',(-.54,0,5.21),(x,0,.649),.02,n=4)
        geom('Sea',[(-.79,0,4.78),(-2.36,0,1.14),(-.79,0,1.51)],[(0,1,2)])
    else:
        for s in [-1,1]:
            rod('Dock',(-.61,0,.852),(1.18,s*1.77,.44),.061)
            box('Red',1.124,s*1.67,.461,.65,.164,.114,yaw=s*.747)
    pole('Amber',-2.23,0,.687,.41,.147)
    pole('Timber',-2.23,0,1.09,.094,.184)
    emit('cutter' if tall else 'dory')

# Ground detail, batched by material in Godot.
for wild in [False, True]:
    for i in range(9):
        a=i*2.4
        x=.36*cos(a); y=.36*sin(a)
        h=.29+.23*(1+sin(i*21.41))
        rod('Leaf' if wild else 'Spruce',(x,y,0),(x+.12*cos(a),y+.14*sin(a),h),.034,n=4)
        rod('Gold' if wild else 'Frost',(x+.11*cos(a),y+.11*sin(a),h*.81),(x+.17*cos(a),y+.16*sin(a),h+.17),.064,.037,n=4)
    emit('reeds' if wild else 'cotton')
for i in range(6):
    a=i*2.4
    h=.21+.26*abs(sin(a*4))
    x=.33*cos(a); y=.29*sin(a)
    pole('Ice',x,y,-.024,h,.16,.125,5)
    pole('Crystal',x,y,h-.024,.22,.125,.006,5)
emit('crystal')
for s in [-1,1]:
    box('Cream',.261*s,0,.124,.584,.149,.064,-.35*s)
    box('Night',.638*s,0,.148,.309,.119,.045,.461*s)
box('Frost',0,0,.032,.135,.29,.12)
box('Gold',0,-.178,.04,.057,.1,.062)
emit('gull')

# Keeper's chart table, a mounted fish, hearth bench and a resonating sky-tile.
for x in (-1.45,1.45):
    for y in (-.62,.62):
        box('Timber',x,y,.56,.189,.184,1.12)
box('Pine',0,0,1.154,3.38,1.592,.146)
box('Cream',0,0,1.239,2.377,1.22,.02,yaw=.071)
for i in range(8):
    a=i*2.4
    box('Sea',cos(a)*.56,sin(a)*.299,1.26,.47,.287,.025,yaw=a)
for x in (-1.15,1.15):
    rod('Cream',(x,-.586,1.334),(x,.591,1.334),.098)
pole('Amber',1.45,.31,1.223,.548,.096)
rod('Gold',(-1.34,-.78,1.32),(-.26,-.63,1.39),.064)
emit('chart')
box('Timber',0,0,.83,2.37,.26,1.256)
for i in range(13):
    x=(i-6)*.121
    h=.093+.536*sin(i*pi/13)
    box('Sea',x,-.181,.883,.122,.151,h)
    box('Cream',x,-.189,.88-h*.31,.123,.157,h*.37)
box('Ink',-.41,-.287,.971,.073,.071,.073)
for s in (-1,1):
    box('Red',.792,-.16,.86+s*.139,.335,.183,.264,-s*.36)
emit('trophy')
octagon('Sea',2.69,2.41,-.253,.211,.47,.041)
octagon('Gold',2.721,2.433,-.127,.067,.473)
octagon('Night',2.65,2.36,-.053,.053,.433)
for j in range(8):
    a=j*tau/8
    b=(j+1)*tau/8
    rod('Crystal',(cos(a)*1.166,sin(a)*1.049,0),(cos(b)*1.166,sin(b)*1.049,0),.029,n=4)
    rod('Amber',(.071*cos(a),.071*sin(a),.002),((.41 if j%2 else .76)*cos(a),(.41 if j%2 else .76)*sin(a),.002),.059,.014,n=4)
pole('Crystal',0,0,-.621,.419,.013,.369,6)
emit('starstep')
# Two raised reliefs set in the shore. The picture becomes visible with G.
for cold in (False,True):
    face='Crystal' if cold else 'Amber'
    frame='Frost' if cold else 'Gold'
    octagon('Schist' if cold else 'Wall',3.27,.72,0,.29)
    box('Slate' if cold else 'Roof',0,0,1.22,2.91,.397,2.21)
    box('Night',0,-.21,1.19,2.67,.074,1.69)
    for s in [-1,1]:
        box(frame,1.31*s,-.259,1.21,.07,.099,1.74)
        box(frame,0,-.265,1.21+.861*s,2.66,.086,.062)
        star(face,s*1.31,-.33,2.071,.196)
    if cold:
        for s in [-1,1]:
            rod(frame,(.35*s,-.24,1.4),(.35*s,-.29,1.4),.396,n=8)
            rod('Night',(.35*s,-.31,1.4),(.35*s,-.326,1.4),.31,n=8)
            star(face,.35*s,-.35,1.4,.216)
            for i in range(3):
                box('Ice',(1.+.051*i)*s,-.31,1.09+.204*i,.412,.061,.098,-.411*s)
        star(face,0,-.311,1.,.23)
    else:
        box('Red',0,-.284,.96,1.89,.076,.15)
        box(face,-.269,-.293,1.35,.065,.07,1.)
        for k in range(7):
            w=.74-k*.088
            box('Cream',-.15+w/2,-.27,1.14+.101*k,w,.08,.097)
        star(face,.918,-.31,1.62,.32)
        for i in range(5):
            box('Crystal',i*.475-.95,-.28,.642+.039*sin(5*i),.421,.064,.048)
    emit('relief_owl' if cold else 'relief_sail')
# Clock roof, viewed in the round by the battle camera. The three rings
# are solid segments with actual relief. Dark channels separate the inlay.
for k,z,h,r in [('Schist',-4.9,3.78,9.08),('Gold',-1.15,.29,9.26),('Schist',-.89,.79,9.41),('Night',-.124,.072,9.53)]:
    pole(k,0,0,z,h,r,n=48)
for ring,(lo,hi,n,mat) in enumerate([(.01,1.64,12,'Night'),(1.69,3.12,24,'Slate'),(3.18,4.33,24,'Schist'),(4.39,5.94,36,'Slate'),(6.,7.55,48,'Schist'),(7.61,8.63,48,'Night'),(8.7,9.43,48,'Slate')]):
    for j in range(n):
        a=(j+ring*.5)*tau/n+.003
        b=a+tau/n-.006
        tile=[(r*cos(t),r*sin(t),h) for h in [-.06,-.005] for r,t in [(lo,a),(hi,a),(hi,b),(lo,b)]]
        tube(mat,tile)
    for j in range(72):
        a,b=j*tau/72,(j+1)*tau/72
        r=hi+.021
        beam('Gold' if ring%2 else 'Frost',(cos(a)*r,sin(a)*r,-.016),(cos(b)*r,sin(b)*r,-.016),.043)
for j in range(60):
    a=j*tau/60
    u,v=cos(a),sin(a)
    if j%5:
        box('Frost',u*8.2,v*8.2,.003,.47,.063,.022,yaw=a)
    else:
        box('Gold',u*8.16,v*8.16,.013,.75,.75,.039,yaw=a+pi/4)
        box('Crystal',u*8.16,v*8.16,.039,.42,.42,.029,yaw=a+pi/4)
        for q in [-1,1]:
            beam('Gold',(u*6.06,v*6.06,.002),(u*7.48-q*v*.68,v*7.48+q*u*.68,.002),.054)
for j in range(8):
    a=j*tau/8
    u,v=cos(a),sin(a)
    for s in [-1,1]:
        beam('Frost' if s==1 else 'Gold',(u*.27-v*.36*s,v*.27+u*.36*s,.004),(u*(1.54 if j%2==0 else 1.17),v*(1.54 if j%2==0 else 1.17),.004),.074)
pole('Crystal',0,0,0,.038,.24,n=8)
emit('zodiac')

# Escapement wheels and hollow rings, their open centres are important.
for j in range(48):
    a=j*tau/48
    b=(j+1)*tau/48
    for r,kind,w in [(1.98,'Gold',.142),(1.85,'Frost',.051),(.39,'Gold',.137)]:
        beam(kind,(cos(a)*r,sin(a)*r,0),(cos(b)*r,sin(b)*r,0),w)
    if not j%2:box('Gold',cos(a)*2.107,sin(a)*2.107,0,.27,.208,.13,yaw=a)
    if not j%6:
        box('Crystal',cos(a)*1.94,sin(a)*1.94,.129,.249,.249,.09,yaw=a+pi/4)
        beam('Gold',(cos(a)*.413,sin(a)*.413,0),(cos(a)*1.97,sin(a)*1.97,0),.112)
        for d in [-1,1]:
            v=a+d*.16
            beam('Gold',(cos(a)*1.18,sin(a)*1.18,0),(cos(v)*1.93,sin(v)*1.93,0),.074)
pole('Night',0,0,-.14,.24,.32,n=12)
pole('Amber',0,0,.09,.19,.24,.013,8)
emit('escapement')

# Lake festival. The translucent impression comes from lit folds, all surfaces opaque.
for i in range(8):
    a=i*pi/4
    for r,h,u,v in [(.184,.024,.241,.159),(.241,.159,.281,.47),(.281,.47,.223,.571)]:
        beam('Red',(cos(a)*r,sin(a)*r,h),(cos(a)*u,sin(a)*u,v),.016)
for mat,z,h,r,r2 in [('Gold',.015,.056,.2,.2),('Amber',.066,.093,.192,.234),('Amber',.159,.31,.234,.277),
                     ('Amber',.469,.098,.277,.216),('Red',.566,.042,.222,.23),('Amber',.608,.02,.213,.187)]:
    pole(mat,0,0,z,h,r,r2,8)
for side in [-1,1]:
    beam('Gold',(side*.17,0,.03),(0,0,-.094),.024)
pole('Amber',0,0,-.106,.119,.037,.042,6)
emit('lantern')

# Water lilies folded from red and cream paper around a small brazier.
pole('Timber',0,0,-.079,.153,.419,.492,8)
pole('Gold',0,0,.066,.037,.501,n=8)
for j in range(2):
    for i in range(8):
        a=(i+j*.5)*pi/4
        def fold(r,h,theta=0):
            return (cos(a+theta)*r,sin(a+theta)*r,h)
        points=[fold(.1,.09),fold(.504-j*.114,.188+j*.197,-.35),fold(.722-j*.24,.41+j*.24),
                fold(.504-j*.114,.188+j*.197,.35),fold(.419-j*.111,.096+j*.206)]
        fs=[(0,4,1),(4,2,1),(4,3,2),(4,0,3)]
        geom('Cream' if j else 'Red',points,fs)
        beam('Gold',points[1],points[2],.022)
        beam('Gold',points[2],points[3],.022)
pole('Gold',0,0,.091,.32,.14,.197,8)
emit('lotus')

if not args:
    for key in ['Rime','Autumn']:
        nodes=mats[key].node_tree
        rgba=next(n for n in nodes.nodes if n.type=='TEX_IMAGE')
        nodes.links.new(rgba.outputs[1],nodes.nodes.get('Principled BSDF').inputs['Alpha'])
    # An editable library, arranged *after* export. The runtime meshes all
    # retain their feet at the origin. Oversized land and sky parts are parked
    # in their own far row so that the workshop opens on the two villages.
    groups=[
        ('01 Port', ['keeper','market_red','market_sea','cutter','dory','beacon_base','beacon','maple']),
        ('02 Clock', ['lodge','pine','ruin','toll','clock','hour','minute','seal']),
        ('03 Shore', ['jetty','post','barrels','gull','reeds','cotton','lantern','lotus']),
        ('04 Terraces', [z+'_'+part for z in ['cape','frost'] for part in ['step','bank','cliff']]+['bluff','massif']),
        ('05 Lantern', ['starstep','crystal','chart','trophy','relief_sail','relief_owl','escapement','zodiac']),
        ('06 Terrain', ['harbor','ridge'])]
    arranged=set()
    for row,(label,modules) in enumerate(groups):
        coll=bpy.data.collections.new(label)
        scene.collection.children.link(coll)
        for column,key in enumerate(modules):
            obj=bpy.data.objects['seven_'+key]
            assert key not in arranged
            arranged.add(key)
            coll.objects.link(obj)
            scene.collection.objects.unlink(obj)
            if key in ('harbor','ridge'):
                obj.location=(420*column-210,470,0)
            else:
                obj.location=((column-3.5)*13.,row*18.,0)
    assert len(arranged)==len(scene.objects)
    for image in bpy.data.images:
        if image.source!='FILE':continue
        image.pack()
        image.filepath_raw='//seven_art/'+Path(image.filepath).name
    for area in bpy.context.screen.areas:
        if area.type=='VIEW_3D':
            space=area.spaces.active
            space.region_3d.view_location=Vector((0,12,1.5))
            space.region_3d.view_distance=66
            space.clip_end=2000
            space.shading.color_type='TEXTURE'
            space.shading.light='STUDIO'
    bpy.context.view_layer.objects.active=bpy.data.objects['seven_clock']
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.wm.save_as_mainfile(filepath=str(B/'seven.blend'),compress=True)
