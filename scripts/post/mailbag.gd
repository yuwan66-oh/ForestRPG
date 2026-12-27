extends RefCounted
## Save only durable facts. Derive the next task and its destination, never
## persist menu state, a half-answered question or a pending reward.
const Roads=preload("res://scripts/post/roads.gd")
const Company=preload("res://scripts/post/company.gd")
const NEED=["cleared","mem_wind","mem_tide"]
const HINT=["ten_arch","ten_find_wind","ten_find_tide"]
const TASKS=["ten_soot0","ten_rod","ten_lyre","ten_kite","ten_lens","ten_fox"]
const EVENTS=["letter","boat","ask0","ask1","ask2","seal0","seal1","seal2","bell","wing","end","nightwatch",
    "grove","hollow","promise","public","soot0","soot1","soot2","soup","shelter","chords","mooring","flight","mirror",
    "fleece","fox","postlude","library","rainpage","tollpage","bound","lampgift","encore"]
var marks:={}
var ink:=-1
var companion:=0
var best:=0
var aurora:=false
var pack:=[0,1,2,3]
var scores:=[0,0,0,0,0,0]

func has(id:String)->bool:
    return marks.has(id)

func snapshot()->Dictionary:
    return {"edition":1,"marks":marks.keys(),"ink":ink,"companion":companion,"best":best,"pack":pack.duplicate(),"scores":scores.duplicate(),"aurora":aurora}

func restore(data):
    if not data is Dictionary or data.get("edition")!=1 or not data.get("marks") is Array:return
    var allow=EVENTS.duplicate()
    for i in 6:allow.append_array(["start%d"%i,"done%d"%i,"won%d"%i,"met%d"%i,"air%d"%i,"part%d"%i])
    for i in 12:allow.append_array(["mail%d"%i,"seen%d"%i])
    for key in data.marks:
        if key is String and key in allow:marks[key]=true
    if data.get("ink") is int and can_wear(data.ink):ink=data.ink
    if data.get("companion") is int and can_bring(data.companion):companion=data.companion
    if data.get("best") is int and has("wing"):best=clampi(data.best,0,9999)

    aurora=has("lampgift") and data.get("aurora",false)==true
    if valid_pack(data.get("pack")):pack=data.pack.duplicate()
    if data.get("scores") is Array and data.scores.size()==6:
        for i in 6:
            if data.scores[i] is int and has("done%d"%i):scores[i]=clampi(data.scores[i],0,12)

func owns(stamp:int)->bool:
    return stamp>=0 and stamp<16 and (stamp<4 or has("mail%d"%(stamp-4)))

func valid_pack(hand)->bool:
    if not hand is Array or hand.size()!=4:return false
    for stamp in hand:
        if not stamp is int or not owns(stamp) or hand.count(stamp)!=1:return false
    return true

func can_bring(id:int)->bool:
    return id==0 or (id==1 and has("done0")) or (id==2 and has("done3")) or (id==3 and has("nightwatch"))

func can_wear(id:int)->bool:
    return id==-1 or (id>=0 and id<Roads.INKS.size() and count("mail",12)>=Roads.INKS[id][2])

func count(prefix:String,total:int)->int:
    var n=0
    for i in total:n+=int(has(prefix+str(i)))
    return n

func phase()->int:
    if has("end"):return 6
    if has("wing"):return 5
    if has("bell"):return 4
    if count("seal",3)==3:return 3
    if has("boat"):return 2
    return int(has("letter"))

func next_main(game,prefer:=-1)->String:
    match phase():
        0,5:return "ten_scribe"
        1:return "ten_boat"
        2:
            for offset in 3:
                var i=(maxi(0,prefer)+offset)%3
                if not has("seal%d"%i):
                    if has("ask%d"%i) and not game.has(NEED[i]):return HINT[i]
                    return Roads.WITNESS[i]
        3:return "ten_warden"
        4:return "ten_wing"
    return ""

func ingredient(kit)->int:
    # Never auto-spend a trophy catch. Offer the cheapest common fish by name.
    for i in 5:
        if kit.basket.get(i,0)>0:return i
    return -1

func next_side(game,i:int)->String:
    if has("done%d"%i):return ""
    if not has("start%d"%i):return Roads.SIDES[i]
    match i:
        0:
            var step=count("soot",3)
            if step<3:return "ten_soot%d"%step
        1:
            if ingredient(game.kit)<0 and game.bag.bread<2:return TASKS[i]
        2:
            if not has("chords"):return TASKS[i]
        3:
            if not has("flight"):return "ten_tail" if has("mooring") else TASKS[i]
        4:
            if not has("mirror"):return TASKS[i]
        5:
            if not has("fox") and game.hero.stock.get("fur",0)<2:return TASKS[i]
    return Roads.SIDES[i]

func bonus()->bool:
    return has("end") and count("mail",12)==12 and count("done",6)==6 and not has("postlude")

func pin(game,id:String):
    game.pin_id=id
    game.pin_place=Roads.zone(id)

func refresh_pin(game):
    # Keep independent map markers intact. Only advance a tracked letter.
    var key=game.pin_id
    if not key in Roads.DEST:return
    if key in ["ten_folio","ten_stage"]:return
    var slot=Company.slot(key)
    if slot>=0:
        pin(game,Company.where(self,slot))
        return
    if key=="ten_scribe" and bonus():return
    if key.begins_with("ten_mail"):
        if has(key.substr(4)):pin(game,"")
        return
    var i=Roads.SIDES.find(key)
    if i>=0 and has("done%d"%i):return
    if i<0:i=TASKS.find(key)
    if key.begins_with("ten_soot"):i=0
    if key=="ten_tail":i=3
    if i>=0:
        pin(game,next_side(game,i))
        return
    var witness=Roads.WITNESS.find(key)
    if witness<0:witness=HINT.find(key)
    pin(game,next_main(game,witness))

func goal(game)->String:
    var key=game.pin_id
    if key not in Roads.DEST:return ""
    if Company.slot(key)>=0 or key=="ten_stage":return Company.objective(self,key)
    if key.begins_with("ten_mail"):return "靠近漂流信笺，用 G 照亮邮戳"
    if key.begins_with("ten_soot"):return "跟着煤球找回丢失的毛线"
    match key:
        "ten_folio":return "去镇东南，用 G 照亮书页" if not has("library") else "前往镇东南的无址书库"
        "ten_rod":return "钓一条普通鱼或准备两块面包"
        "ten_fox":return "在雪岭战胜霜狐或备两份绒毛"
        "ten_arch":return "平息苍林鹿神，替桥头留下灯火"
        "ten_find_wind":return "到风车下拾起先行者的信"
        "ten_find_tide":return "读懂北岸石壁上的空舟"
        "ten_scribe":return "回镇拆开旅人的回信" if bonus() else ("把第七封信交回笺禾" if has("wing") else "与邮差笺禾谈谈")
        "ten_lyre","ten_kite","ten_lens":return "在"+Roads.subject(key)+"用 G 唤醒旧邮路"
        "ten_tail":return "逐层跃上云笺渡，取下尾穗"
        "ten_wing":return "前往夜航灯台，唤醒折夜"
    if key in Roads.SIDES and has("done%d"%Roads.SIDES.find(key)):return "去找"+Roads.subject(key)+"下盘邮路棋"
    if key in Roads.WITNESS:return "沿旧邮路取印    %d / 3   ·   "%count("seal",3)+Roads.subject(key)
    return "前往拜访"+Roads.subject(key)

func grant(game,id:String,xp:=0,gold:=0,items:={},stars:=0)->bool:
    if has(id) or game.quick:return false
    marks[id]=true
    if xp>0 or not items.is_empty():
        var earned=game.hero.grant(xp,items)
        earned.merge(game.kit.award(gold,stars),true)
        if earned.levels>0:game.rest()
        if earned.gain or earned.coins or earned.stars or not earned.items.is_empty():game.gains.append(earned)
    return true
