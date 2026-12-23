"""Build the wind / tide kit without re-running any earlier generators.
Blender 5.3 headless. +Z up, -Y faces the camera. All art lives in frontier_art.
"""
import bpy, sys, random, math
from pathlib import Path
from mathutils import Euler, Vector
from math import sin, cos, pi, tau, atan2, hypot

B=Path(__file__).resolve().parent
DEST=B.parent/'assets/models'
args=set(sys.argv[sys.argv.index('--')+1:]) if '--' in sys.argv else set()
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene
mats={}
for path in sorted((B/'frontier_art').glob('*.png')):
    name=path.stem.removeprefix('Six')
    mat=bpy.data.materials.new('F6'+name)
    mat.use_nodes=True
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
    if name in ('Glass','Azure','Lamp','Sky'):
        mat.name='HoneySix'+name
        nodes.links.new(t.outputs[0],p.inputs['Emission Color'])
        p.inputs['Emission Strength'].default_value=.68
    mats[name]=mat

verts=[];faces=[];uvs=[];ids=[]
def emit(name):
    if not args or name in args:
        mesh=bpy.data.meshes.new('six_'+name)
        mesh.from_pydata(verts,[],faces)
        used=sorted(set(ids))
        for k in used:mesh.materials.append(mats[k])
        for poly,k in zip(mesh.polygons,ids):poly.material_index=used.index(k)
        layer=mesh.uv_layers.new()
        for loop,uv in zip(layer.data,uvs):loop.uv=uv
        obj=bpy.data.objects.new(mesh.name,mesh)
        scene.collection.objects.link(obj)
        obj.select_set(True)
        bpy.context.view_layer.objects.active=obj
        bpy.ops.export_scene.gltf(filepath=str(DEST/(mesh.name+'.glb')),use_selection=True,export_format='GLB',export_image_format='AUTO')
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
def tuft(x,y,z,k,s=1.):
    for i in range(4):
        a=i*tau/4+x+y
        box(k,x+s*.07*cos(a),y+s*.07*sin(a),z+s*.071,s*.132,s*.076,s*(.19 if i==1 else .135),.43,a)
def build_terrain(name,z0,z1):
    # The outer fringe continues beyond the camera's far ground intersection.
    # Separate bands keep the visible river level below both real banks.
    xs=[-148,-53,53,148];us=[0,11/128,117/128,1]
    ys=[-148,-51,-z1,-z0,51,148];vs=[0,13/128,.5-z1/128,.5-z0/128,115/128,1]
    if name=='Breeze':
        ys.insert(4,34)
        vs.insert(4,.5+34/128)
    key='Frontier'+name
    for i,(x,u) in enumerate(zip(xs,us)):
        if i==3:break
        r=xs[i+1];v=us[i+1]
        for j,y in enumerate(ys[:-1]):
            q=ys[j+1];h=-.185 if j==2 else 0
            if name=='Breeze' and y>=34:h=-4.58
            geom(key,[(x,y,h),(r,y,h),(r,q,h),(x,q,h)],[(0,1,2,3)],tex=[(u,vs[j]),(v,vs[j]),(v,vs[j+1]),(u,vs[j+1])])
        for j,side in [(2,1),(3,-1)]:
            y=ys[j]
            geom('Basalt' if name!='Grotto' else 'Mist',[(x,y,-1.6),(r,y,-1.6),(r,y,.001),(x,y,.001)],[(0,1,2,3) if side<0 else (3,2,1,0)])
    if name=='Breeze':
        geom('Valley',[(-96,34,-3.65),(96,34,-3.65),(96,98,-3.65),(-96,98,-3.65)],
             [(0,1,2,3)],tex=[(0,0),(1,0),(1,1),(0,1)])
        geom('Dune',[(-96,34,0),(96,34,0),(96,34,-4.1),(-96,34,-4.1)],[(0,1,2,3)])
    emit(name.lower())
for zone,a,b in [('Vale',14,20),('Stream',3,9),('Breeze',-10,-4),('Grotto',-4,4)]:build_terrain(zone,a,b)

# Step kit. Origin always on the centre of the actual landing plane.
def ledge(name,stone,moss,w,d,h,seed):
    rng=random.Random(seed)
    octagon(stone,w-.075,d-.075,-h,h-.124,.24,.012)
    layers=math.ceil(h/.84)
    for i in range(layers):
        t=-.165-(h-.165)*(i+.5)/layers
        thick=(h-.165)/layers
        for side in [-1,1]:
            for turn in [False,True]:
                span=(d if turn else w)-.47
                off=((w if turn else d)*.5-.095)*side
                p=-span/2
                while p<span/2:
                    length=min(span/2-p,rng.uniform(.46,1.64))
                    if length<.09:break
                    q=p+length/2;p+=length
                    k=stone if rng.random()>.16 else ('Sandstone' if stone=='Basalt' else 'Basalt')
                    r=rng.uniform(.17,.3)
                    box(k,off if turn else q,q if turn else off,t,r if turn else length-.014,length-.014 if turn else r,thick-.014,.008 if i%2 else -.017)
    octagon(stone,w+.05,d+.05,-.27,.17,.22)
    octagon(moss,w,d,-.125,.125,.21)
    for side in [-1,1]:
        for turn in [False,True]:
            n=round((d if turn else w)*2.3)
            for i in range(n):
                a=rng.uniform(-.46,.46)*(d if turn else w)
                b=((w if turn else d)*.5-.068)*side
                x,y=(b,a) if turn else (a,b)
                if rng.random()<.68:
                    drop=rng.uniform(.026,.25)
                    box(moss,x,y,-drop*.5-.028,.21 if turn else .29,.29 if turn else .21,drop+.053)
                if rng.random()<.44:tuft(x*.96,y*.96,0,moss,rng.uniform(.46,1.12))
                if rng.random()<.14:
                    for m in range(rng.randint(2,5)):
                        box(moss,x+(rng.choice([-.054,.054]) if not turn else side*.14),y+(rng.choice([-.054,.054]) if turn else side*.14),-.14*m-.09,.154,.152,.156,.13*(-1)**m)
    emit(name)
for i,(s,rock,turf) in enumerate([('field','Basalt','Clover'),('sun','Sandstone','Sun'),('moss','Mist','Lichen')]):
    for j,(suffix,w,d,h) in enumerate([('step',3,2.6,1.24),('bank',5.6,4.2,2.8),('cliff',8.4,6.4,4.5)]):
        ledge(s+'_'+suffix,rock,turf,w,d,h,i*91+j)
    rng=random.Random(612+i)
    pole(rock,0,0,-2,1.82,.84,.949,12)
    pole(rock,0,0,-.21,.135,1.,1.02,12)
    pole(rock,0,0,-.075,.075,1.,.977,12)
    for j in range(9):
        a=rng.uniform(0,tau)
        x,y=.87*cos(a),.87*sin(a)
        box(turf,x,y,-.035,.18,.15,.092,.08,a)
        if j%2==1:tuft(x,y,0,turf,.79)
    emit(s+'_stone')

box('Chestnut',0,0,-.67,1.42,1.42,1.30)
for side in [-1,1]:
    for other in [-1,1]:
        box('Posts',side*.65,other*.65,-.664,.175,.175,1.326)
        for h in [-.107,-1.219]:
            for x,y in [(side*.616,other*.76),(side*.76,other*.616)]:
                box('Copper',x,y,h,.064,.064,.064)
    for h in [-.102,-1.222]:
        box('Larch',0,side*.688,h,1.48,.116,.18)
        box('Larch',side*.688,0,h,.116,1.48,.18)
    box('Larch',0,side*.712,-.66,1.45,.087,.128,.71*side)
    box('Larch',side*.712,0,-.66,.087,1.45,.128,0,0,.71*side)
    box('Larch',0,0,-.033,1.49,.117,.062,0,side*pi/4)
emit('crate')
pole('Posts',0,0,-1.58,1.51,.71,.59,11)
pole('Chestnut',0,0,-.12,.125,.64,.632,11)
for i,r in enumerate([.542,.456,.401,.33,.272,.18,.112]):
    pole('Larch' if i%2==0 else 'Chestnut',-.047,.021,.004+i*.002,.0023,r,None,11)
for i in range(6):
    a=i*tau/6
    rod('Posts',(.43*cos(a),.43*sin(a),-.32),(.83*cos(a),.83*sin(a),-1.49),.135,.302,5)
    if i%2:tuft(.55*cos(a),.55*sin(a),.014,'Clover')
emit('stump')
# Plank deck 3.2 x 6.45 m, plus a matching broken pier for the ravine.
for n,name in [(20,'span'),(8,'pier')]:
    rng=random.Random(9240+n)
    half=n*.162
    for side in [-1,1]:
        box('Posts',side*1.11,0,-.22,.22,half*2,.23)
        for y in [-half+.082,half-.082]:
            x=side*1.52
            pole('Posts',x,y,-1.35,2.15,.139,.123)
            pole('Copper',x,y,.68,.167,.154,.161)
            pole('Larch',x,y,.853,.113,.176,.087)
            for h in [.09,.14,.19]:pole('Sail',x,y,h,.037,.152)
        for z in [.24,.58]:
            for i in range(10):
                def rope(j):
                    return (side*1.53,(j-5)*(half-.086)/5,z-.163*sin(pi*j/10))
                rod('Larch',rope(i),rope(i+1),.034,n=5)
    for i in range(n):
        y=(i+.5)*.324-half
        box('Chestnut' if i%3 else 'Larch',0,y,-.071,3.19+rng.uniform(-.12,.096),.316,.14,0,rng.uniform(-.006,.006))
        for s in [-1,1]:box('Basalt',s*1.12,y,0,.058,.045,.014)
    emit(name)
# Survey post, trail markers, ancient beacons.
pole('Basalt',0,0,0,.215,.51,.46)
pole('Posts',0,0,.146,2.397,.138,.116)
for i in [-1,1]:
    box('Larch',i*.19,i*.075,1.54+.185*i,1.27,.12,.287,.0)
    box('Chestnut',i*.858,i*.075,1.54+.185*i,.23,.116,.23,pi/4)
    for m in range(3):box('Sail',(m*.13+.235)*i,i*.075-.07,1.54+.185*i,.07,.041,.116,i*.24)
pole('Copper',0,0,2.02,.128,.339,.248)
pole('Glass',0,0,2.126,.413,.188,.175,6)
for i in range(4):
    a=i*pi/2+.37
    pole('Copper',.176*cos(a),.176*sin(a),2.136,.435,.031)
pole('Slate',0,0,2.527,.263,.382,.063)
pole('Copper',0,0,2.79,.138,.102,.024)
emit('sign')
for i,(z,h,r,b) in enumerate([(0,.15,.69,.66),(.15,.26,.53,.47),(.41,.085,.51,.57),(.495,.59,.431,.34),(1.08,.071,.449,.41),(1.143,.292,.46,.658),(1.435,.112,.694,.71)]):
    pole('Copper' if i in (2,4,6) else 'Basalt',0,0,z,h,r,b)
for i in range(4):
    a=i*tau/4+pi/4
    pole('Copper',.56*cos(a),.56*sin(a),1.436,.352,.11,.012,5)
star('Copper',0,-.425,.81,.21)
emit('beacon')
pole('Basalt',0,0,0,.145,.971,.97,12)
pole('Copper',0,0,.145,.035,.891,.93,12)
pole('Mist',0,0,.18,.026,.81,.81,12)
for i in range(8):
    a=i*tau/8
    box('Glass',.51*cos(a),.51*sin(a),.212,.32 if i%2==0 else .16,.09,.025,0,a)
box('Azure',0,0,.213,.286,.286,.031,0,pi/4)
emit('rune')
for j in range(2):
    for i in range(4):
        a=i*tau/4+j*pi/4
        x,y=.34*cos(a),.34*sin(a)
        rod('Copper' if i%2 else 'Wheat',(0,0,(-.691 if j else .691)),(x,y,0),.014,.069,4)
pole('Lamp',0,0,-.492,.471,.037,.25,6)
pole('Glass',0,0,-.021,.488,.25,.03,6)
emit('ember')
# Windmill shell and four independent sail quadrants share a hub at y=-2.08,z=5.49.
pole('Basalt',0,0,-.05,.75,2.0,1.88,12,pi/12)
pole('Plaster',0,0,.65,5.22,1.82,1.14,12,pi/12)
for j in range(12):
    a=j*tau/12+pi/12
    rod('Posts',(1.82*cos(a),1.82*sin(a),.55),(1.14*cos(a),1.14*sin(a),5.81),.104,.076,5)
for h,r in [(.616,1.987),(3.17,1.58),(3.35,1.55),(5.66,1.39)]:
    pole('Posts',0,0,h,.17,r,r-.02,12,pi/12)
for j in range(7):
    h=5.82+j*.26
    r=1.78-.209*j
    pole('Rufous' if j%3!=0 else 'Chestnut',0,0,h,.291,r,r-.286,12,pi/12)
pole('Copper',0,0,7.662,.52,.247,.035)
for k in [-1,1]:
    box('Posts',k*.581,-1.839,1.014,.162,.23,2.028)
    box('Copper',k*.447,-1.938,.941,.115,.072,.102)
box('Posts',0,-1.83,2.084,1.36,.235,.187)
box('Chestnut',0,-1.818,1.02,1.099,.15,2.04)
star('Lamp',0,-1.928,1.482,.236)
for yaw in [0,pi/2,pi,-pi/2]:
    for k,size,z in [('Posts',.791,4.381),('Lamp',.583,4.381),('Posts',.062,4.381)]:
        d=1.358 if size>.7 else (1.417 if size>.1 else 1.49)
        box(k,d*sin(yaw),-d*cos(yaw),z,size,.124,.932 if k=='Lamp' else 1.119,0,yaw)
    box('Posts',1.49*sin(yaw),-1.49*cos(yaw),4.581,.714,.117,.061,0,yaw)
    box('Posts',1.49*sin(yaw),-1.49*cos(yaw),3.838,.942,.289,.112,0,yaw)
box('Posts',0,-1.52,5.49,.32,1.14,.32)
emit('mill')
for i in range(4):
    a=i*pi/2
    def sail(k,r,s,w,h,d,y):
        box(k,r*cos(a)-s*sin(a),y,r*sin(a)+s*cos(a),w,d,h,-a)
    sail('Posts',2.03,0.,4.06,.142,.13,0)
    sail('Sail',2.634,.506,2.73,.813,.079,.018)
    sail('Poppy',3.68,.506,.408,.82,.089,.0)
    sail('Posts',2.63,.965,2.883,.079,.107,0)
    for j in range(7):sail('Larch',1.247+j*.462,.459,.072,1.138,.079,-.046)
rod('Copper',(0,.26,0),(0,-.219,0),.427,.368,12)
rod('Posts',(0,-.22,0),(0,-.281,0),.28,n=8)
star('Wheat',0,-.307,0,.252)
emit('rotor')
# Split, weathered rock faces. Vary both the length of the facets and the
# strata. Their footprints remain inside a 6.6 by 4.6 metre elliptic outline.
for idx,(name,rock) in enumerate([('crag','Gneiss'),('scar','Shard'),('butte','Dune')]):
    rng=random.Random(815+idx)
    moss=['Clover','Lichen','Sun'][idx]
    for j in range(11):
        base=j==0
        a=j*tau/10
        x,y=(0,0) if base else (2.22*cos(a),1.57*sin(a))
        rx,ry=(3.23,2.23) if base else (rng.uniform(.78,1.29),rng.uniform(.49,.91))
        h=6.1 if base else rng.uniform(2.4,5.37)
        n=13 if base else 7
        offset=rng.uniform(0,tau)
        tilt=rng.uniform(-.24,.36)
        points=[]
        rows=[(-.75,1),(h*.38,.95),(h*.4,1.02),(h*.84,.78),(h,.52 if idx==1 else .61),(h+.096,.57)]
        for k,(level,fac) in enumerate(rows):
            for i in range(n):
                angle=i*tau/n+offset
                f=rng.uniform(.89,1.105)*fac
                points.append((x+rx*f*cos(angle)+tilt*k*.24,y+ry*f*sin(angle)-k*.032,level+sin(angle)*.21))
        for k in range(5):
            fs=[]
            for i in range(n):
                u=k*n+i;v=k*n+(i+1)%n
                fs.extend([(u,v,v+n),(u,v+n,u+n)])
            geom(rock if k!=4 else moss,points,fs,density=.21)
        geom(moss,points,[tuple(range(5*n,6*n))])
        for _ in range(3):
            u,v,w=rng.choice(points[5*n:])
            tuft(u,v,w,moss,.98)
    emit(name)
# White-tipped swifts above the river. Two articulated wings use the same mesh.
beam('Gneiss',(-.28,0,.018),(.22,0,0),.118,.113)
for side in [-1,1]:
    beam('Gneiss',(-.23,0,.03),(-.453,side*.096,.06),.051,.047)
box('Dune',.25,0,0,.127,.061,.04)
emit('swift')
beam('Gneiss',(.045,0,0),(-.088,.38,.02),.234,.063)
beam('Ivory',(-.097,.347,.02),(-.186,.49,.005),.188,.052)
beam('Gneiss',(-.198,.474,0),(-.311,.681,-.067),.131,.035)
emit('wing')
# Forked larch post and three suspended bronze bells with vermilion streamers.
octagon('Gneiss',.59,.59,0,.19,.11,.052)
box('Posts',0,0,1.15,.15,.17,2.1)
box('Chestnut',0,0,2.15,1.43,.203,.14)
for side in [-1,1]:
    beam('Larch',(0,0,1.84),(.47*side,0,2.14),.116)
    pole('Copper',.687*side,0,2.11,.16,.104,.084)
    beam('Poppy',(0,-.03,2.3),(.81*side,-.03,2.14),.104,.374)
star('Lamp',0,-.147,2.27,.162)
for side in [-1,0,1]:
    x=side*.465
    z=1.81-.26*(side==0)
    box('Larch',x,-.14,(2.14+z)*.5,.028,.024,2.14-z)
    pole('Copper',x,-.14,z-.21,.211,.162,.077,8)
    pole('Wheat',x,-.14,z-.224,.065,.184,.18,8)
    pole('Lamp',x,-.14,z-.287,.066,.058,.056,8)
    box('Poppy',x,-.174,z-.474,.098,.019,.392,.12*side)
    box('Wheat',x+.019*side,-.201,z-.58,.087,.017,.041,.12*side)
emit('chimes')
for k,label in [('Larch','corn'),('Ivory','daisy'),('Poppy','poppy'),('Sky','bells'),('Wheat','sunny')]:
    rng=random.Random(418)
    for j in range(24 if label=='corn' else 12):
        x,y=rng.uniform(-.71,.731),rng.uniform(-.593,.631)
        h=rng.uniform(.397,.777) if label in ('sunny','corn') else rng.uniform(.14,.45)
        box('Sun' if label=='corn' else 'Clover',x,y,h/2,.048,.052,h,.054)
        if label=='corn':
            for i in (-1,1):
                box(k,x+i*.078,y,h*.75,.06,.064,h*.52,i*.571)
            box('Wheat',x+.024,y,h,.103,.106,.244,.15)
        else:
            box('Lichen' if label=='bells' else 'Clover',x-.064,y,h*.479,.149,.091,.067,.39)
            if label=='sunny':
                for j in range(4):box(k,x,y,h,.105,.085,.312,j*pi/4)
                box('Posts',x,y-.048,h,.131,.101,.139)
            else:
                box(k,x,y,h,.157,.109,.073)
                box(k,x,y,h,.086,.105,.145,.092)
                box('Wheat',x,y-.064,h,.057,.064,.061)
    emit(label)
rng=random.Random(209)
for j in range(31):
    a=tau*j/31
    r=rng.uniform(1.7,2.54)
    x,y=r*cos(a),r*sin(a)
    z=rng.uniform(2.6,4.47)
    pole('Poppy' if j%3 else 'Wheat',x,y,z,.162,.119,.124)
    pole('Posts',x,y,z+.157,.078,.016)
    box('Clover',x+.057,y,z+.21,.177,.086,.074,-.371)
emit('orchard')
# The cavern is edged with faceted beryl, luminous fungi and old pointed vaults.
for i,k in enumerate(['Azure','Sky']):
    rng=random.Random(494+i)
    for j in range(8):
        a=j*2.4
        s=rng.uniform(.186,.612) if j else 1.
        x,y=(cos(a)*.76,sin(a)*.66) if j else (0,0)
        def tip(v):return (x*(1+v*.68),y*(1+v*.68),s*v*2.41)
        rod('Mist',tip(-.10),tip(.23),.414*s,.51*s,5)
        rod(k,tip(.21),tip(.84),.385*s,.321*s,5)
        rod('Glass' if not i else 'Azure',tip(.84),tip(1.12),.325*s,.019*s,5)
    emit('beryl' if i==0 else 'amethyst')
for i in range(4):
    x,y,h=[(0,0,2.6),(.68,-.58,1.16),(-1,-.4,1.36),(.3,-1,.53)][i];r=h*.52
    pole('Mist',x,y,0,h,r*.242,r*.138)
    for j,(k,a,b,t,depth) in enumerate([('Glass',.24,.97,-.15,.134),('Azure',.975,.89,-.022,.134),('Slate',.923,.697,.119,.199),('Sky',.723,.259,.314,.157),('Azure',.26,.178,.47,.036)]):
        pole(k,x,y,h+r*t,r*depth,a*r,b*r,12)
    for m in range(9):
        a=m*tau/9
        box('Glass',x+.793*r*cos(a),y+.793*r*sin(a),h+.252*r,.108*r,.117*r,.097*r,0,a)
emit('parasols')
for s in (-1,1):
    x=s*2.25
    for k,h,r,t,b in [('Mist',0,.998,.325,.93),('Basalt',.32,.767,.44,.73),('Copper',.731,.791,.11,.812),('Mist',.83,.632,2.948,.535),('Basalt',3.74,.793,.322,.77),('Copper',4.05,.654,.196,.67)]:
        pole(k,x,0,h,t,r,b,8,pi/8)
    box('Basalt',x,-.58,2.44,.52,.186,2.36)
    for i in range(3):star('Glass' if i==1 else 'Azure',x,-.707,1.5+i*.707,.251 if i!=1 else .369)
    for j in range(5):
        a=j*pi/10
        b=(j+1)*pi/10
        beam('Mist',(s*2.25*cos(a),0,4.18+2.25*sin(a)),(s*2.25*cos(b),0,4.18+2.25*sin(b)),.779,.931)
        rod('Basalt',(s*2.58*cos(a),0,4.18+2.58*sin(a)),(s*2.58*cos(b),0,4.18+2.58*sin(b)),.214,.243,6)
        rod('Copper',(s*1.899*cos(a),-.373,4.18+1.899*sin(a)),(s*1.899*cos(b),-.373,4.18+1.899*sin(b)),.064,.064,5)
box('Basalt',0,-.19,6.283,1.073,1.17,1.073,pi/4)
star('Azure',0,-.81,6.283,.547)
emit('vault')
pole('Basalt',0,0,0,.25,.998,.93,12)
pole('Copper',0,0,.247,.132,.916,.82,12)
pole('Basalt',0,0,.346,.665,.643,.421,12)
pole('Copper',0,0,.992,.149,.477,.551,12)
for j in range(16):
    a=j*pi/8;b=(j+1)*pi/8
    rod('Copper',(cos(a)*1.06,0,2.22+sin(a)*1.06),(cos(b)*1.06,0,2.22+sin(b)*1.06),.082,.082,6)
    rod('Larch',(cos(a)*.71,.39*sin(a),2.22+sin(a)*.81),(cos(b)*.71,.39*sin(b),2.22+sin(b)*.81),.053,.053,6)
    if j%4==0:star('Lamp',cos(a)*1.054,-.055,2.22+sin(a)*1.054,.215)
    if j%2==1:box('Azure',cos(a)*.969,0,2.22+sin(a)*.969,.11,.129,.11,pi/4)
pole('Glass',0,0,1.625,.595,.018,.425,6)
pole('Azure',0,0,2.22,.653,.425,.018,6)
emit('orrery')
# Oven, proofing rack and round loaves for the bakery.
octagon('Basalt',3.12,1.78,0,.72)
octagon('Rufous',2.96,1.71,.72,1.093)
octagon('Rufous',2.98,1.75,1.809,.253,.18,.061)
octagon('Rufous',2.84,1.48,2.062,.512,.21,.445)
octagon('Basalt',1.13,.964,2.571,2.84)
box('Posts',0,-.873,1.232,1.72,.093,.914)
box('Lamp',0,-.927,1.129,1.458,.071,.611)
for side in [-1,1]:box('Sandstone',side*.893,-.947,1.174,.259,.264,.91)
for j in range(9):
    a=j*pi/8
    box('Sandstone',.881*cos(a),-.943,1.565+.412*sin(a),.361,.33,.235,-a)
box('Basalt',0,-.91,.755,2.903,.813,.163)
for j in range(3):
    rod('Posts',(-.68,-1.035,.885+j*.124),(.62,-1.062,.881+(2-j)*.113),.085,n=6)
emit('oven')
def loaf(x,y,z,w=.31):
    pole('Chestnut',x,y,z,.094,w,w*1.06)
    pole('Larch',x,y,z+.09,.117,w*1.06,w*.79)
    pole('Wheat',x,y,z+.201,.059,w*.789,w*.56)
    for s in [-1,0,1]:box('Sail',x+.084*s,y,z+.264,.03,w*.893,.019,0,-.39)
for x in [-1.318,1.318]:
    for y in [-.368,.368]:box('Posts',x,y,1.38,.154,.145,2.76)
for i in range(4):
    z=.23+i*.644
    box('Chestnut',0,0,z,2.8,.798,.118)
    for j in range(4):loaf(-.97+j*.64,0,z+.059,.275)
box('Larch',0,0,2.772,2.973,.949,.155)
emit('bread')
for i in range(3):loaf((i-1)*.462,.214 if i==1 else -.19,0)
emit('loaves')
if not args:
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.wm.save_as_mainfile(filepath=str(B/'frontier.blend'),compress=True)
