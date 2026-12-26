extends RefCounted
## The personal best belongs to the profile. Current loadout, split timers,
## HP and supplies belong to one attempt only and never enter the camp file.
const ORDER=["moth","stag","owl"]
const NAMES=["月潮羽蛾","苍林鹿神","霜冠古鸮"]
const BUILDS=[["watch","amber"],["cinder","moon"],["shell","moss"]]
const ROUTES=["逐光","焰心","长青"]
const CLUES=["多 1 BP  ·  每三击暴击","火伤 +30%  ·  破防回魔","减伤 12%  ·  行动后回血"]
const REST_HP=64
const REST_MP=20
var frost:=false
var personal:=0
var best_turns:=0
var best_loadout:=0
var best_times:=[]
var active:=false
var preset:=0
var leg:=0
var turns:=0
var splits:=[]
var start_us:=0
var total:=0
var record:=false

func history()->Dictionary:
    return {"frost":frost,"personal":personal,"turns":best_turns,"build":best_loadout,"legs":best_times.duplicate()}

func restore(history_data,has_owl:bool):
    var data=history_data if history_data is Dictionary else {}
    frost=has_owl or data.get("frost")==true
    personal=0
    best_turns=0
    best_times=[]
    best_loadout=0
    var results=data.get("legs")
    if not results is Array or results.size()!=ORDER.size():return
    for value in results:
        if not value is int or value<1 or value>604800000000:return
    if results.reduce(func(a,b):return a+b,0)!=data.get("personal"):return
    if not data.get("build") is int or data.build not in [0,1,2]:return
    if not data.get("turns") is int or data.turns<3:return
    best_times=results.duplicate()
    personal=data.personal
    best_loadout=data.build
    best_turns=data.turns

func stop():
    active=false
    start_us=0
    total=0
    leg=0
    turns=0
    splits.clear()
    record=false

func restart(game,loadout:int):
    game.fresh(true)
    active=true
    preset=clampi(loadout,0,BUILDS.size()-1)
    game.kit.light=4
    game.kit.meals=1
    game.kit.gear=BUILDS[preset].duplicate()
    game.kit.slots=game.kit.gear.duplicate()
    game.mark("verse")
    game.mark("spirit")
    game.encounter=ORDER[0]

func start():
    if active and start_us==0 and splits.size()==leg:
        start_us=Time.get_ticks_usec()

func elapsed()->int:
    return total+(Time.get_ticks_usec()-start_us if start_us else 0)

func fmt(us:int)->String:
    return "%02d:%02d.%02d"%[floori(us/60000000.),floori(us/1000000.)%60,floori(us/10000.)%100]

func last()->bool:
    return leg==ORDER.size()-1

func finish(won:bool,rounds:int):
    if not active or start_us==0:return
    var duration=maxi(1,Time.get_ticks_usec()-start_us)
    start_us=0
    total+=duration
    turns+=rounds
    if not won:return
    splits.append(duration)
    if not last():return
    record=not personal or personal>total
    if record:
        personal=total
        best_loadout=preset
        best_turns=turns
        best_times=splits.duplicate()

func advance(game):
    if not active or last() or splits.size()!=leg+1:return
    leg+=1
    game.encounter=ORDER[leg]
    game.hp=mini(game.HP,game.hp+REST_HP)
    game.mp=mini(game.MP,game.mp+REST_MP)
    game.battle_start={}
    game.won_before=false
    game.retrying=false
