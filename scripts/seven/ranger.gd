extends Node3D
const Guide=preload("res://scripts/seven/bestiary.gd")
const Walker=preload("res://scripts/player.gd")
var field
var id:=""
var kind:=""
var route:Array
var theta:=0.
var clock:=0.
var sprite:Sprite3D
var shadow:MeshInstance3D
var glow:OmniLight3D
var dazed:=0.
var grace:=.9
var armed:=false
var distance:=INF
var sleeping:=0.
var data:Dictionary
var sentinel:=false
var rank:=1
var crest

func setup(f,i):
    field=f
    sentinel=i==2
    if sentinel:
        data=Guide.WATCH[f.place]
        kind=data.kind
        position=data.at
        name="Sentinel"
        crest=preload("res://scripts/growth/corona.gd").place(self,Color(data.tint),3.46)
        field.record("watch",position,"守望精英",2.85,3.58,self)
    else:
        route=Guide.ROUTES[f.place][i]
        kind=route[0]
        data=Guide.SPECIES[kind]
        name="Patrol_"+kind
        theta=i*3.4+.54
        position=Guide.path_point(route,theta)
    rank=Guide.RANKS[f.place][i]
    id=f.place+"_"+("watch" if sentinel else kind)
    f.actors.add_child(self)
    sprite=Sprite3D.new()
    sprite.texture=load(Guide.skin(f.place,kind,sentinel))
    sprite.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
    sprite.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
    sprite.hframes=6
    sprite.offset=Vector2(0,45 if sentinel else 37)
    sprite.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
    sprite.pixel_size=.0278 if sentinel else .0224
    sprite.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(sprite)
    shadow=Walker.shadow(self,1.95 if sentinel else 1.22)
    glow=f.world.frontier.illum(position+Vector3.UP*.88,data.tint,.82,2.97)
    sleeping=maxf(0.,Journey.sleep_until.get(id,0.)-Journey.clock)
    if sleeping>0:
        hide()
        glow.hide()

func close_enough()->bool:
    return visible and distance<(8.2 if sentinel else 6.6) and field.nearby=="" and not field.bells.active

func daze():
    dazed=4.
    glow.light_color=Color("ffe273")

func _physics_process(dt):
    if Travel.busy or field.mode!="free" or Score.ending:return
    var p=field.here()
    if not visible:
        sleeping-=dt
        if sleeping>0. or position.distance_to(p)<4.:return
        show()
        glow.show()
        Journey.sleep_until.erase(id)
    clock+=dt
    if sentinel:
        crest.roll(clock)
        field.objects.watch.label="Lv.%d   %s   ·   "%[rank,data.name]+("偷袭" if dazed>0. else "挑战")
    grace=maxf(0.,grace-dt)
    if dazed>0.:
        dazed=maxf(0.,dazed-dt)
        sprite.modulate=Color(1.58,1.42,.44) if dazed>0 else Color.WHITE
        if dazed<=0.:glow.light_color=Color(data.tint)
        glow.light_energy=1.61+.48*sin(clock*14.)
    else:
        theta+=dt*(1.43 if kind=="bee" else .92)
        if not sentinel:position=Guide.path_point(route,theta)
        sprite.flip_h=p.x<position.x if sentinel else sin(theta)>.0
        sprite.frame=int(clock*(10 if kind=="bee" else 6))%6
        sprite.position.y=.04+(.22+.09*sin(clock*4.) if kind=="bee" else 0.)
        glow.position=position+Vector3.UP
        glow.light_energy=.72+.19*cos(clock*4.)
    distance=position.distance_to(p)
    if sentinel:return
    if distance>1.75:armed=true
    if grace>0 or not armed or not field.player.can_act() or field.bells.active:return
    if distance<=.94 and absf(p.y-position.y)<.42:engage()

func engage():
    if not visible or field.bells.active or field.mode!="free":return
    field.mode="travel"
    field.lock(true)
    Journey.encounter=kind
    Journey.sentinel=sentinel
    Journey.ambush=dazed>0.
    dazed=0.
    sprite.modulate=Color.WHITE
    glow.light_color=Color(data.tint)
    Journey.wild_region=field.place
    Journey.respawn=field.world.to_local(field.player.safe_spot)
    Score.cue("parry",-6.)
    Travel.change(Travel.ARENA)

func banner():
    if not close_enough():return
    var p=field.project(position+Vector3.UP*(3.65 if sentinel else 2.34))
    var c=field.GOLD if dazed>0 else Guide.threat(rank,Journey.hero.rank)
    var msg="守望精英" if sentinel else "触碰迎战"
    if dazed>0:msg="偷袭  %.1fs"%dazed
    var text="Lv.%d   %s   ·   %s"%[rank,data.name,msg]
    if absf(p.x-640)<98 and field.here().z<position.z:p.y-=92
    if p.x<0 or p.x>1280 or p.y>685:return
    var top=85 if p.x<409 else (142 if p.x>741 else 15)
    var rect=Rect2(clampf(round(p.x)-119,12,1030),clampf(round(p.y)-28,top,601),238,33)
    field.cut_panel(rect,Color("0c202be6"),c,7)
    field.text(text,rect.get_center().x,rect.position.y+22,15,c,field.ui,1)
    field.rhomb(rect.get_center()+Vector2(0,20),4,c)
    if dazed>0:
        for k in 3:
            var a=clock*4.+k*TAU/3.
            field.rhomb(field.project(position+Vector3.UP*1.98)+Vector2(cos(a)*43,sin(a)*11),5.,field.GOLD)
