extends Node3D
## A stroll along a surveyed, flat path. Travellers step off the lane to let
## the player pass. Their shadows, names and interaction targets walk with them.
const Company=preload("res://scripts/post/company.gd")
const Roads=preload("res://scripts/post/roads.gd")
const Folk=preload("res://scripts/folk.gd")
var f
var m
var seat:int
var musician
var center:Vector3
var destination:Vector3
var target:Vector3
var scorestand
var scorelight
var curtain_mural:Node3D
var note
var pulse_age=0.
var time=0.
var stride=0.
var rest=1.07
var entered=false
var joint
var seats=[]
var lamps=[]
var signs=[]
var turn=1
var active:bool=false
var played=0.

func create_body(k:int,where:Vector3,parent):
    var body=Folk.new().configure(Company.JOBS[k])
    body.hframes=12
    body.position=where
    body.name="Player%d"%k
    body.paused=true
    parent.add_child(body)
    return body

func setup(field):
    f=field
    m=Journey.letters
    name="SixVoices"
    f.actors.add_child(self)
    seat=f.Atlas.OUTDOORS.find(f.place)
    var id=Company.JOBS[seat]
    center=Roads.DEST[id][2]
    target=center+Vector3.RIGHT*2.52
    destination=Roads.DEST[Company.ROOM[seat]][2]
    musician=create_body(seat,center,self)
    f.record(id,center,Company.NAMES[seat]+"  ·  "+Company.ROLES[seat],2.13,2.15,musician)
    note=f.post.sites.model("note",destination+Vector3.UP,.87)
    note.visible=not m.has("air%d"%seat)
    if f.place=="Harbor":
        var location=Roads.DEST.ten_stage[2]
        scorestand=f.post.sites.model("score",location,.92)
        f.world.obstacle(scorestand,Vector3(.41,1.91,0),Vector3(0,.95,0),true)
        f.post.sites.veil(scorestand,Vector3(1.63,2.31,.77),1.1)
        scorelight=f.post.sites.lantern(location+Vector3.UP*2.1,"ffc479",.89,3.3)
        f.record("ten_stage",location,"湖岸琴台",2.1,2.64,scorestand)

func samples()->bool:
    var p=f.here()
    return absf(p.y-destination.y)<.38 and f.pulse.reaches(destination,2.88) and not f.player.airborne

func hint():
    if not m.has("air%d"%seat) and samples():
        return "G  采风   ·   "+Company.CUES[seat]
    return ""

func hear():
    if not samples() or not m.grant(Journey,"air%d"%seat):return
    pulse_age=1.26
    f.notify("采风   ·   "+Company.CUES[seat]+"     带给"+Company.NAMES[seat]+"    L · J")
    Score.cue("ten_dawn",-10.,.87+.055*seat)
    if m.has("met%d"%seat) and Journey.pin_id in [Company.ROOM[seat],""]:m.pin(Journey,Company.JOBS[seat])

func walk(p,dt):
    var v=p-musician.position
    var near=v.length_squared()<5.55
    var wait=near or f.mode!="free"
    var from=musician.position
    if not wait:
        if rest>0.:
            rest=maxf(0.,rest-dt)
        else:
            var line=musician.position.move_toward(target,dt*.95)
            musician.position=line
            if line.distance_to(target)<.008:
                rest=2.21
                turn=-turn
                target=center+Vector3.RIGHT*turn*2.52
    elif near and f.mode=="free" and not f.player.airborne and absf(v.y)<.66:
        # Move aside, never push a character into a jump or trigger a battle.
        var side=signf(musician.position.z-p.z)
        if side==0:side=-1
        if v.length()<.88:
            var next=musician.position
            next.z=clampf(p.z+side*.945,center.z-.88,center.z+.88)
            if absf(next.z-p.z)<.76:
                var dx=-1 if p.x>center.x else 1
                next.x=clampf(p.x+.95*dx,center.x-2.7,center.x+2.7)
            musician.position=musician.position.move_toward(next,dt*2.69)
    var moved=from.distance_to(musician.position)
    if moved>dt*.34:
        stride+=moved
        if absf(musician.position.x-from.x)>dt*.18:musician.flip_h=musician.position.x<from.x
        musician.frame=6+int(stride*8.2)%6
    else:
        musician.frame=performance(time)
        if near and absf(v.x)>.34:musician.flip_h=v.x<0
    f.objects[Company.JOBS[seat]].pos=musician.position

func performance(t):
    var j=int(fposmod(t,2.)*6.)
    return [0,1,2,3,3,0,1,2,3,4,5,4][j]

func _process(delta):
    if not is_instance_valid(f) or f.mode=="asleep":return
    var p=f.here()
    time+=delta
    if scorelight:scorelight.light_energy=(1.56 if m.count("part",6)==6 else .83)+.12*sin(time*3.)
    if note.visible:
        pulse_age=maxf(0.,pulse_age-delta)
        if pulse_age<=0. and m.has("air%d"%seat):note.hide()
        note.position=destination+Vector3(.19*cos(time),1.81+.18*sin(time*2.33),.37)
        note.rotation.z=.14*sin(time*2.12)
        if pulse_age>0:
            var travel=1.-pulse_age/1.26
            note.position=note.position.lerp(p+Vector3(.31,1.07,.06),travel)
            note.position.y+=1.11*sin(PI*travel)
            note.scale=Vector3.ONE*lerpf(1.12,.24,travel)
    if center.distance_squared_to(p)<1490.:
        walk(p,delta)
    var solo=f.mode=="talk" and f.chosen==Company.JOBS[seat]
    if solo!=entered:
        entered=solo
        Score.ensemble(self,(1<<seat) if solo else 0)
    if active:conduct(delta)

func gather():
    # The optional tide painting projects into the first two seats. Fold
    # only an already visible apparition during live shows. No discovery,
    # interaction, transform or save flag changes when the curtain drops.
    var mural=f.objects.get("sun_wall",{}).get("node")
    if mural and mural.visible:
        curtain_mural=mural
        mural.hide()
    # Unfold the deck beyond both the music rest and the listener, including
    # a player approaching from the water. Keep the actual player anchored.
    var base=scorestand.position+Vector3(0,0,-3.11)
    base.z=minf(base.z,f.here().z-3.55)
    if not joint:
        joint=Node3D.new()
        add_child(joint)
        var deck=f.world.module("ten_bandstand").instantiate()
        joint.add_child(deck)
        for k in 6:
            var at=Vector3((k-2.5)*1.36,.13,.10+.13*abs(k-2.5))
            var body=create_body(k,at,joint)
            body.flip_h=k>2
            seats.append(body)
            var signpost=f.world.module("ten_note").instantiate()
            joint.add_child(signpost)
            signpost.position=at+Vector3.UP*2.26
            signpost.scale=Vector3.ONE*.63
            signs.append(signpost)
            var light=OmniLight3D.new()
            joint.add_child(light)
            light.omni_range=2.47
            light.light_specular=0.
            light.light_color=Color(["ffc26d","8fffee","ffd194","97e8ff","ff943c","d3b3ff"][k])
            light.position=at+Vector3(0,1.32,1.05)
            lamps.append(light)
    joint.position=base
    joint.show()
    f.cam.scenic=false
    f.cam.inspect_at=null
    f.cam.dialog_yaw=0.
    f.cam.study(f.absolute(base+Vector3(0,1.55,.45)),.95)
    f.player.face(Vector2.UP)
    active=true
    played=0.

func conduct(delta):
    var audio=Score.players
    if not audio:return
    var elapsed=audio.seconds
    if audio.mask==63:played+=delta
    var point=joint.position+Vector3(0,1.55,.45)
    if Score.motion:f.cam.dialog_yaw=.058*sin(time*.36)
    f.cam.interest=f.absolute(point)
    for k in 6:
        var beat=elapsed*TAU*1.5+k*.19
        var weight=audio.gain[k]
        var body=seats[k]
        body.frame=performance(elapsed+k*.087) if weight>.01 else 0
        body.modulate=Color(.64,.65,.74).lerp(Color(1.19,1.15,1.09),weight)
        lamps[k].light_energy=weight*(.93+.28*cos(beat))
        signs[k].visible=weight>.011
        signs[k].position.y=2.47+sin(beat*.5)*.126
        signs[k].rotation.z=sin(beat*.5)*.23
    if played>4. and m.grant(Journey,"encore",150,180,{"prism":2},4):
        Journey.checkpoint()
        f.post.recital.twinkle=4.
        Score.cue("ten_dawn",-11.)

func disperse():
    joint.hide()
    if is_instance_valid(curtain_mural):
        curtain_mural.show()
        curtain_mural=null
    f.cam.emphasis=0.
    f.cam.dialog_yaw=0.
    active=false
