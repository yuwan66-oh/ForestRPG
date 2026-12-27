extends Node3D
## Small wildlife stays clear of the collision layers. Ground animals travel
## along surveyed segments with both ends on soil, and return after the player leaves.
const ART={"chipmunk":preload("res://assets/characters/frontier/chipmunk.png"),
    "frog":preload("res://assets/characters/frontier/frog.png"),
    "butterfly":preload("res://assets/characters/frontier/butterfly.png")}
const SITES={
    "Main":[[3.12,8.97,1.5,11.57],[-8.1,10.2,-10.,11.53],[-30.5,4.28,-28.1,3.21],
        [16.31,-9.68,18.36,-11.53],[31.73,1.86,33.81,-.23],
        [-5.78,12.87,-8.48,12.64,1],[17.36,20.94,15.41,21.63,1],[-29.72,20.86,-31.89,21.42,1]],
    "ForestTrail":[[9.61,14.78,12.41,13.52],[-12.86,-9.41,-15.66,-11.23],[-20.86,15.23,-23.36,17.4],
        [19.,1.97,16.3,2.18,1],[-7.31,10.,-9.21,9.86,1],[24.,10.1,26.27,10.24,1]],
    "Windward":[[-30.72,5.74,-32.96,3.95],[-14.3,11.39,-12.1,13.1],[16.36,5.31,17.91,3.5],
        [26.3,2.76,28.53,.69],[-20.,-2.89,-22.,-2.19,1],[4.6,-11.24,2.11,-11.06,1]],
    "Harbor":[[-14,1.3,-12.67,-.43],[1.83,-18.4,3.95,-17.61],[18.25,-.4,16.,-1.38],[-8.12,23.8,-9.94,22.49]],
    "Ridge":[[-13.38,14.91,-15.8,16.3],[6.1,23.9,8.37,21.8],[-8.5,-6.19,-9.46,-8.7]],
    "Tidevault":[[-20.21,5.19,-17.9,5.49,1],[3.28,5.82,5.29,5.19,1],[14.46,-5.12,16.85,-5.16,1],[-7.31,-5.49,-9.31,-5.62,1]]
}
var wildlife=[]
var flock=[]
var clock=0.
var started=0
var cue_timer=0.
var field
var motes:MultiMesh
var mist=[]
var color
var kind
var tumble=[]
var zone
func spawn(ui):
    name="Wildlife"
    field=ui
    zone=field.place
    field.actors.add_child(self)
    var rand=RandomNumberGenerator.new()
    rand.seed=4523+field.world.frontier.plates.size()
    for row in SITES[zone]:
        var id="frog" if row.size()==5 else "chipmunk"
        var s=animal(id,.03125 if id=="chipmunk" else .023)
        var a=Vector3(row[0],0,row[1])
        var b=Vector3(row[2],0,row[3])
        s.position=a
        s.flip_h=rand.randf()>.5
        var pool=field.player.shadow(self,.67 if id=="chipmunk" else .53)
        pool.position=a+Vector3.UP*.018
        wildlife.append({"actor":s,"pool":pool,"origin":a,"to":b,"time":-1.,"idle":rand.randf()*6.,"type":id,"away":false})
    var extent=field.world.frontier.bounds
    for i in (0 if zone=="Ridge" else (6 if zone=="Harbor" else 25)):
        var s=animal("butterfly",rand.randf_range(.015,.023))
        var p=Vector3(rand.randf_range(-extent.x+.4,extent.x-.4),rand.randf_range(.84,1.97),rand.randf_range(-extent.y,extent.y))
        if i<3:p=Vector3(1.5+i,.92+i*.39,4.2+i*1.32)
        s.position=p
        s.modulate=[Color("fbffc4"),Color("f1ccff"),Color("b1f3ff")][i%3]*1.19
        flock.append([s,p,i*2.1])
    var shape=BoxMesh.new()
    shape.size=Vector3(.049,.042,.045)
    var mat=StandardMaterial3D.new()
    mat.roughness=1.
    mat.metallic_specular=0.
    mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
    mat.emission_enabled=true
    mat.emission=Color("88eaff" if zone in ["Tidevault","Ridge"] else "ffd87f")
    mat.emission_energy_multiplier=3.6
    shape.material=mat
    motes=MultiMesh.new()
    motes.transform_format=MultiMesh.TRANSFORM_3D
    motes.mesh=shape
    motes.instance_count=96
    for i in motes.instance_count:
        mist.append(Vector3(rand.randf()*28.,rand.randf()*5.6,rand.randf()*28.))
    var m=MultiMeshInstance3D.new()
    m.multimesh=motes
    m.name="FireflyDrift"
    m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(m)

func animal(id:String,unit):
    var s=Sprite3D.new()
    s.texture=ART[id]
    s.hframes=6
    s.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
    s.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
    s.offset=Vector2(0,13 if id!="butterfly" else 2)
    s.pixel_size=unit
    s.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
    s.shaded=false
    s.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    s.name=id.capitalize()
    add_child(s,true)
    return s

func _process(dt):
    if not field or Travel.busy:return
    clock+=dt
    cue_timer=maxf(0.,cue_timer-dt)
    var center=field.here()
    var weight_here=field.world.continent.climate.weights[zone] if field.joined else 1.
    for info in wildlife:
        var actor=info.actor
        var dst=actor.position.distance_squared_to(center)
        var frog=info.type=="frog"
        if info.time<0.:
            actor.frame=int(clock*2.+info.idle)%3
            if field.mode!="free":continue
            if (not info.away and dst<4.4) or (info.away and dst>39. and info.origin.distance_squared_to(center)>28.):
                info.time=0.
                actor.flip_h=(info.to.x<info.origin.x)!=info.away
                if not info.away:
                    started+=1
                    if cue_timer==0.:
                        Score.cue("six_"+info.type,-10.,1.02)
                        cue_timer=.61
        else:
            info.time+=dt
            var u=clampf(info.time/(.67 if frog else .81),0.,1.)
            var p:Vector3=info.origin.lerp(info.to,1.-u if info.away else u)
            var t=fposmod(u*(1. if frog else 3.),1.)
            var height=(.81 if frog else .34)*4*t*(1.-t)
            actor.position=p+Vector3.UP*height
            info.pool.position=p+Vector3.UP*.017
            info.pool.scale=Vector3.ONE*(1.-height*.62)
            actor.frame=3+mini(2,int(t*3))
            if u>=1.:
                info.away=not info.away
                info.time=-1.
    for pair in flock:
        var s=pair[0]
        var at=pair[1]
        if at.distance_squared_to(center)>556.:
            s.visible=false
            continue
        s.visible=weight_here>.02
        s.modulate.a=minf(1.,weight_here*1.38)
        var a=pair[2]+clock
        var lift=0.
        var turn=1.-smoothstep(.6,3.1,at.distance_to(center))
        if turn>.03:lift=1.3*turn
        s.position=at+Vector3(1.83*sin(a*1.19),lift+.38*sin(a*2.12),.93*cos(a*1.84))
        s.frame=int(a*16)%6
    var count=96 if zone in ["Tidevault","ForestTrail"] else 59
    if Score.quality==0:count=33
    count=roundi(count*weight_here)
    motes.visible_instance_count=count
    for i in count:
        var t=clock*(.66 if Score.motion else .23)+i*17.45
        var p=mist[i]
        var dx=fposmod(p.x-center.x+t*.188+14.,28.)-14.
        var dz=fposmod(p.z-center.z+14.,28.)-14.
        var y=(p.y+.47*sin(t*.87))+.33
        var weight=smoothstep(0.,.7,sin(t*2.6))*smoothstep(0.,4.,14.-maxf(absf(dx),absf(dz)))
        var tr=Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*maxf(.001,weight)),Vector3(center.x+dx,y,center.z+dz+.4*sin(t)))
        motes.set_instance_transform(i,tr)
