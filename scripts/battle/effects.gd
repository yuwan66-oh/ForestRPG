extends Node3D
## Transient 3D effects have scene-local lifetimes, including on retry.
var rng := RandomNumberGenerator.new()
var crystal_count := 0
var burst_serial := 0
var sounds := {}
var voices := []
var voice := 0
var last_sound := ""
var crystal: ArrayMesh
var loop_mesh: ArrayMesh
var gust_mesh: ArrayMesh
const CUES = ["select","boost1","boost2","boost3","impact","flame","radiance",
    "reveal","shatter","heal","hurt","charge","awaken","victory","defeat"]

func _ready():
    rng.seed=931
    crystal=make_mesh(false)
    loop_mesh=make_mesh(true)
    gust_mesh=make_gust()
    for n in CUES:
        sounds[n]=load("res://assets/audio/"+n+".wav")
    for i in 10:
        var audio=AudioStreamPlayer.new()
        add_child(audio)
        audio.bus="Foley"
        voices.append(audio)

func sound(id:String):
    var v=voices[voice]
    voice=(voice+1)%voices.size()
    v.stream=sounds[id]
    v.volume_db=-8 if id=="select" else -4
    if Score.audible:v.play()
    last_sound=id

func make_mesh(is_ring:bool) -> ArrayMesh:
    var st=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    var n=80 if is_ring else 5
    for j in n:
        var p=Vector3(cos(TAU*j/n),0,sin(TAU*j/n))
        var q=Vector3(cos(TAU*(j+1)/n),0,sin(TAU*(j+1)/n))
        var points=[p,q,q*.945,p,q*.945,p*.945] if is_ring else [p,q,Vector3.UP*2.9,q,p,Vector3.DOWN*1.6]
        for v in points: st.add_vertex(v)
    st.generate_normals()
    return st.commit()

func jewel(mesh:Mesh,where:Vector3,tint:Color,power:float) -> MeshInstance3D:
    var obj=MeshInstance3D.new()
    obj.mesh=mesh
    obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    var m=StandardMaterial3D.new()
    m.albedo_color=tint
    m.roughness=1.0
    m.metallic_specular=0
    m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
    m.emission_enabled=true
    m.emission=tint
    m.emission_energy_multiplier=power
    m.cull_mode=BaseMaterial3D.CULL_DISABLED
    obj.material_override=m
    add_child(obj)
    obj.position=where
    return obj

func ring(where:Vector3,tint:Color,radius:float,duration:float):
    var o=jewel(loop_mesh,where,tint,1.75)
    o.scale=Vector3.ONE*.2
    var t=o.create_tween().set_parallel()
    t.tween_property(o,"scale",Vector3.ONE*radius,duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
    t.tween_property(o,"transparency",1.0,duration*.65).set_delay(duration*.35)
    t.chain().tween_callback(o.queue_free)

func make_gust() -> ArrayMesh:
    # Three tapered crescents, open in the centre so the roaring face and
    # runes stay legible through the surge.
    var st=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    for k in 3:
        for i in 20:
            var points=[]
            for j in [i,i+1]:
                var f=j/20.
                var angle=k*TAU/3.+f*1.47
                var p=Vector3(cos(angle),.115*sin(angle*3.),sin(angle))
                points.append(p)
                points.append(p*(.997-.057*sin(f*PI)))
            for index in [0,1,2,2,1,3]:st.add_vertex(points[index])
    st.generate_normals()
    return st.commit()

func gale(origin:Vector3,awakening:bool):
    var teal=Color("48fada")
    var lilac=Color("bc9bff")
    for i in 3:
        var wave=jewel(gust_mesh,origin+Vector3.UP*(.11+i*.36),teal if i!=1 else lilac,1.42)
        wave.name="WindArc"+str(i)
        wave.scale=Vector3.ONE*.65
        wave.rotation.y=i*1.97
        var t=wave.create_tween().set_parallel()
        var delay=i*(.29 if awakening else .14)
        var life=1.29 if awakening else .84
        t.tween_property(wave,"scale",Vector3.ONE*(5.42 if awakening else 4.2),life).set_delay(delay).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
        t.tween_property(wave,"position:y",origin.y+.46+i*.93,life).set_delay(delay)
        t.tween_property(wave,"rotation:y",wave.rotation.y+1.98,life).set_delay(delay)
        t.tween_property(wave,"transparency",1.,life*.69).set_delay(delay+life*.31)
        t.chain().tween_callback(wave.queue_free)
    for i in 36:
        var a=TAU*i/36.
        var axis=Vector3(cos(a),0,sin(a))
        var fleck=jewel(crystal,origin+axis*.76+Vector3.UP*.34,teal if i%3 else lilac,1.7)
        fleck.scale=Vector3(.024,.072,.024)
        fleck.rotation=Vector3(.32,-a,-1.17)
        var flight=.68+.036*(i%9)
        var dir=axis*(3.1+i%5*.64)+Vector3.UP*(.58+(i*7)%9*.43)
        var t=fleck.create_tween().set_parallel()
        var delay=(i%6)*(.13 if awakening else .046)
        t.tween_property(fleck,"position",origin+dir,flight).set_delay(delay).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
        t.tween_property(fleck,"scale",Vector3.ONE*.001,flight*.6).set_delay(delay+flight*.4)
        t.chain().tween_callback(fleck.queue_free)

func antler_sparks(origin:Vector3):
    for s in [-1,1]:
        var crown=origin+Vector3(s*1.13,4.49,.06)
        flash(crown,Color("47ffe0"),3.1,.59)
        for j in 11:
            var angle=TAU*j/11.
            var away=Vector3(cos(angle)*1.34,sin(angle),.38)
            var mote=jewel(crystal,crown+away,Color("7affed"),2.34)
            mote.scale=Vector3(.021,.047,.021)
            mote.rotation.z=angle-PI/2
            var t=mote.create_tween().set_parallel()
            t.tween_property(mote,"position",crown,.42).set_delay(.014*j).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
            t.tween_property(mote,"scale",Vector3.ONE*.001,.18).set_delay(.24+.014*j)
            t.chain().tween_callback(mote.queue_free)

func flash(where:Vector3,tint:Color,power:float,duration:float):
    var l=OmniLight3D.new()
    add_child(l)
    l.position=where
    l.light_specular=0
    l.omni_range=5
    l.light_color=tint
    l.light_energy=power
    var t=l.create_tween()
    t.tween_property(l,"light_energy",0.0,duration)
    t.tween_callback(l.queue_free)

func scatter(where:Vector3,tint:Color,count:int,size:float,radius:float,life:float):
    for i in count:
        var a=TAU*i/count
        var axis=Vector3(cos(a),sin(a),rng.randf_range(-.36,.84))
        var v=jewel(crystal,where+axis*.3,tint,1.9)
        v.rotation.z=a-PI/2
        v.scale=Vector3.ONE*size*rng.randf_range(.48,1.22)
        var t=v.create_tween().set_parallel()
        t.tween_property(v,"position",where+axis*radius*rng.randf_range(.43,1.15),life).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
        t.tween_property(v,"scale",Vector3.ONE*.001,life*.75).set_delay(life*.25)
        t.chain().tween_callback(v.queue_free)

func bolt(start:Vector3,finish:Vector3,tint:Color,duration:float,curve:float):
    var tip=jewel(crystal,start,tint,3)
    tip.scale=Vector3(.12,.26,.12)
    tip.rotation.z=PI/2 if start.x>finish.x else -PI/2
    for j in 9:
        var o=tip if j==0 else jewel(crystal,start,tint.lerp(Color.WHITE,.45),2.3)
        if j!=0:
            o.scale=Vector3.ONE*.065*(1.0-j/12.0)
            o.rotation.z=tip.rotation.z
        var tween=o.create_tween()
        tween.tween_method(func(f): o.position=start.lerp(finish,f)+Vector3.UP*sin(f*PI)*curve,0.0,1.0,duration).set_delay(.009*j)
        tween.tween_callback(o.queue_free)

func bless(where:Vector3,tint:Color,soft:=false):
    ring(where+Vector3.UP*.065,tint,1.45,.55)
    flash(where+Vector3.UP,tint,1.0 if soft else 3.2,.65)
    var count=8 if soft else 18
    for i in count:
        var a=i*TAU/count
        var p=where+Vector3(cos(a)*.78,.11,sin(a)*.78)
        var o=jewel(crystal,p,tint,2)
        o.scale=Vector3(.035,.068,.035)
        var t=o.create_tween().set_parallel()
        t.tween_property(o,"position:y",rng.randf_range(1.3,2.6),.66).set_delay(.01*i)
        t.tween_property(o,"scale",Vector3.ONE*.001,.49).set_delay(.31)
        t.chain().tween_callback(o.queue_free)

func shatter(where:Vector3):
    burst_serial+=1
    sound("shatter")
    flash(where,Color("7feeff"),6.2,.62)
    ring(Vector3(where.x,.09,where.z),Color("7fdfff"),3.96,.76)
    for i in 62:
        var a=TAU*i/62+rng.randf_range(-.07,.07)
        var dir=Vector3(cos(a),sin(a)*.8,rng.randf_range(-.55,.95))
        var v=jewel(crystal,where+dir*.98,[Color("5ec9ff"),Color("1d7aba"),Color("a6fff9"),Color("f7ffff")][i%4],rng.randf_range(.54,1.86))
        v.name="Shard"+str(burst_serial)+"_"+str(i)
        crystal_count+=1
        v.tree_exited.connect(func(): crystal_count-=1,CONNECT_ONE_SHOT)
        v.scale=Vector3(rng.randf_range(.06,.18),rng.randf_range(.092,.265),rng.randf_range(.05,.13))
        v.rotation=Vector3(rng.randf(),rng.randf(),a)
        var reach=rng.randf_range(1.48,4.96)
        var duration=rng.randf_range(.79,1.32)
        var t=v.create_tween().set_parallel()
        t.tween_method(func(f):
            v.position=where+dir*(.98+reach*(1-pow(1-f,3)))+Vector3.UP*(1.62*f-4.6*f*f)
            v.position.y=max(.065,v.position.y)
            ,0.0,1.0,duration)
        t.tween_property(v,"rotation",v.rotation+Vector3(3.3,4.2,rng.randf_range(-5,5)),duration)
        t.tween_property(v,"scale",Vector3.ONE*.001,duration*.46).set_delay(duration*.54)
        t.chain().tween_callback(v.queue_free)

# Different contact silhouettes distinguish each element even without HUD text.
func skill_impact(which:int, center:Vector3, index:int):
    if which==0:
        for s in [-1,1]:
            var stroke=jewel(crystal,center+Vector3(0,0,.27),Color("ffe6b1"),1.7)
            stroke.scale=Vector3(.109,.64,.09)
            stroke.rotation.z=s*.92
            var fade=stroke.create_tween()
            fade.tween_property(stroke,"scale",Vector3.ONE*.001,.27)
            fade.tween_callback(stroke.queue_free)
    elif which==1:
        for j in 14:
            var a=j*TAU/14+index
            var spark=jewel(crystal,center+Vector3(cos(a),-1.36,sin(a)),Color("ff6527") if j%2 else Color("ffb632"),2.5)
            spark.scale=Vector3(.17,.31,.16)
            var tween=spark.create_tween().set_parallel()
            tween.tween_property(spark,"position:y",rng.randf_range(2.1,4.5),.42)
            tween.tween_property(spark,"scale",Vector3.ONE*.001,.32).set_delay(.10)
            tween.chain().tween_callback(spark.queue_free)
    else:
        var halo=jewel(loop_mesh,center+Vector3(0,.24,.45),Color("ffe399"),2.0)
        halo.rotation.x=PI/2
        halo.scale=Vector3.ONE*.83
        var t=halo.create_tween().set_parallel()
        t.tween_property(halo,"scale",Vector3.ONE*1.91,.35)
        t.tween_property(halo,"transparency",1.0,.31).set_delay(.04)
        t.chain().tween_callback(halo.queue_free)
        for i in 8:
            var dir=Vector3(cos(i*PI/4),sin(i*PI/4),0)
            var star=jewel(crystal,center+dir*1.16,Color("fff2b0"),2.3)
            star.rotation.z=i*PI/4-PI/2
            star.scale=Vector3(.10,.29 if i%2==0 else .15,.08)
            var fade=star.create_tween().set_parallel()
            fade.tween_property(star,"position",center+dir*2.27,.36)
            fade.tween_property(star,"scale",Vector3.ONE*.001,.25).set_delay(.11)
            fade.chain().tween_callback(star.queue_free)

func starfall(where:Vector3,tint:Color):
    for i in 14:
        var a=i*TAU/14
        var point=where+Vector3(1.42*cos(a),0,1.42*sin(a))
        var ray=jewel(crystal,point+Vector3.UP*6,tint,2.1)
        ray.scale=Vector3(.10,.92,.11)
        var t=ray.create_tween()
        t.tween_interval(.013*i)
        t.tween_property(ray,"position:y",.45,.18)
        t.tween_property(ray,"scale",Vector3.ONE*.001,.16)
        t.tween_callback(ray.queue_free)


func lightning(center:Vector3,index:int):
    # Bolt segments meet exactly at a shared point. A thin, blue second arc
    # runs off the main branch and fades half a beat earlier.
    for j in 3:
        var st=SurfaceTool.new()
        st.begin(Mesh.PRIMITIVE_TRIANGLES)
        var p=Vector3(0,-1.75,.33)
        var lean=Vector3([-1.4,1.3,.2][(j+index)%3],4.3,.36)
        for i in 14:
            var q=Vector3(0,-1.75,.33).lerp(lean,(i+1)/14.)
            q.x+=rng.randf_range(-.37,.37)
            var side=Vector3.RIGHT*(.059 if j==0 else .027)
            for v in [p-side,p+side,q-side,q-side,p+side,q+side]:st.add_vertex(v)
            p=q
        st.generate_normals()
        var ray=jewel(st.commit(),center,Color("bfedff") if not j else Color("8771ff"),2.58)
        var fade=ray.create_tween()
        fade.tween_property(ray,"transparency",1.,.21-j*.03)
        fade.tween_callback(ray.queue_free)
    ring(Vector3(center.x,.18,center.z),Color("81bfff"),2.85,.34)

func ward(at:Vector3):
    for i in 3:
        var k=jewel(loop_mesh,at+Vector3(-.61,1.,.25),Color("70f4d8"),1.94)
        k.rotation=Vector3(PI/2.,-.8+i*.14,0)
        k.scale=Vector3.ONE*.09
        var t=k.create_tween().set_parallel()
        t.tween_property(k,"scale",Vector3.ONE*(.8+i*.24),.37).set_delay(i*.062)
        t.tween_property(k,"transparency",.98,.69).set_delay(.92)
        t.chain().tween_callback(k.queue_free)

func meteor(center:Vector3,index:int):
    for i in 3:
        var at=center+Vector3((i-1)*.36,.35,.34)
        var ray=jewel(crystal,at,Color("ffb859") if i!=1 else Color("ffedbb"),1.85)
        ray.rotation.z=(.81 if index%2 else -.81)+.18*(i-1)
        ray.scale=Vector3(.094,2.35 if i==1 else 1.68,.09)
        var t=ray.create_tween()
        t.tween_property(ray,"scale",Vector3.ONE*.001,.25)
        t.tween_callback(ray.queue_free)
