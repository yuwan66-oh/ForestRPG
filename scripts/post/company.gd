extends RefCounted
## Each soundtrack part has a field source and an arranger. You can collect
## first or ask first. The six encounters are independent and order-free.
const ROLES=["短琴","竹笛","竖琴","弦琴","手鼓","雪铃"]
const NAMES=["木扣","蒲苗","弦月","苍叔","焰","铃莓"]
const CUES=["麦浪","桥下水声","星轨","空谷回音","灯塔潮汐","冰下游鱼"]
const JOBS=["ten_song0","ten_song1","ten_song2","ten_song3","ten_song4","ten_song5"]
const ROOM=["ten_air0","ten_air1","ten_air2","ten_air3","ten_air4","ten_air5"]
const TEXT=[
    ["木扣","我想写一支歌，给留在家里的人。可这把琴，只会唱些远方的事。","去镇东麦田听听吧。麦穗跟晒饱了太阳的小猫一样，会发出很轻的呼噜声。","我终于知道第一句该怎么唱了。先唱那碗热腾腾的饭。"],
    ["蒲苗","一滴水从桥这头出发，多长时间能到那头？我试着吹了好几遍。","走到林道木桥的南端，听听那滴水吧。","真快！这回吹到最后一个音，我还能剩下一口气，吹给下游的小船。"],
    ["弦月","星星从东边走到西边，像手指拂过一排弦。没有人听见，怪可惜的。","高地北边有座观星台。要是你爬到最高处，能把星星的声音带给我吗？","起先我只听见风，后来才发现，每颗星星落下去的声音都不一样。"],
    ["苍叔","听说有人在山谷里喊了一声『我回来啦』，山谷却迟迟不回答。","我猜，秘谷东南石阶上的回声还在等他。","山谷没听错。你听，它答的是『先坐下，歇歇脚』。"],
    ["焰","小时候爹敲三下鼓，我就跑去码头等他靠岸。","登上港口东南的灯塔，把浪头拍打塔脚的声音带回来吧。","是他的节拍！瞧，第三拍还故意敲得这么轻。怕我睡着了。"],
    ["铃莓","雪落下来时，湖里的鱼能听见吗？","请去雪岭冰洞听一听。风停的时候，能听见冰底下的小铃铛。","不是小铃铛，是鱼吐的泡泡呀。那我该吹一口气，再摇一摇铃。"]
]
const HINT=["镇东的麦田，谷仓边","林道中央木桥的南端","高地观星台，顶层平台","秘谷东南石阶的顶层","渔港灯塔，最高层的海风","雪岭冰湖里的钓鱼洞"]
const SPEECH=["这一句，像麦浪吗？","先听听水声。","给星星调个音。","这山谷会和声呢。","三拍一只船。","冰下面也住着一支乐队。"]
const ROAD=["镇子西北的葵花台下","林道东岸的林中空地","高地中部的风车小道","秘谷西南的苔藓地","港口西边的长堤","雪岭东南的松林"]
const NOTES=[
    "麦穗擦过彼此，细碎的声音落进了灯里。",
    "耳边响起小溪跳下木桥时，最后一滴水的声音。",
    "天边的星星在镜筒里会合，像拨响一根很长的弦。",
    "呼唤在谷中绕了三圈，又回到了你的耳边。",
    "浪花依次撞上塔基，轻、重、轻。",
    "冰洞底下有一串细小的泡泡。叮、叮。"
]
static func slot(id:String)->int:
    var i=JOBS.find(id)
    return ROOM.find(id) if i<0 else i

static func where(m,i:int)->String:
    return ROOM[i] if m.has("met%d"%i) and not m.has("air%d"%i) else JOBS[i]

static func objective(m,id:String)->String:
    if id=="ten_stage":return "到灯塔以西的湖岸琴台合奏"
    var i=slot(id)
    if i<0:return ""
    if id in ROOM:return "在"+HINT[i]+"按 G 采风"
    if m.has("part%d"%i):return "去听"+NAMES[i]+"的独奏"
    if m.has("air%d"%i):return "把「"+CUES[i]+"」交给"+NAMES[i]
    return "寻找巡游乐手"+NAMES[i]+"    ·    "+ROAD[i]


static func meet(p,id):
    var m=p.m
    if id=="ten_stage":
        var n=m.count("part",6)
        if n==6:
            p.say(["六张曲谱正好拼成一片帆。只等你举灯，乐手们就会上台。","按数字键或点乐器可开关各声部。让六个乐部一起奏满两小节，湖上就会有回声。"],
                [["开演 · 风寄归帆","band_show"],["翻看乐谱","band_book"],["再等等","back"]],"湖岸琴台")
        else:
            p.say(["一场在岸上办给船听的音乐会。乐手们各自去采风了，海风替他们守着谱子。","空白曲谱还剩 %d 张。遇到发光的音符，站稳后按 G 收下声音，再带给当地的乐手。"%[6-n]],
                [["打开采风册","band_book"],["先去走走","back"]],"湖岸琴台")
        return
    var i=slot(id)
    var lines=TEXT[i]
    if m.has("part%d"%i):
        p.say([lines[3],"灯塔西边的岸上有一座琴台。六个人都到齐，就可以在那里开演了。"],
            [["想再听听这支"+ROLES[i],"band_solo"],["下回见","back"]])
    elif m.has("air%d"%i):
        p.say([lines[1],NOTES[i]],[["分享 · "+CUES[i],"band_give"],["晚点再来","back"]])
    else:
        p.say([lines[1],lines[2],"在那里站稳，按 G 收下声音。带回来，我给你写进歌里。"],
            [["去采风 · "+CUES[i],"band_ask"],["想看看你们的乐谱","band_book"],["待会儿见","back"]])

static func resolve(p,action,game,audio):
    var m=p.m
    var i=slot(p.subject)
    if action in ["band_show","band_book","band_solo"]:
        p.f.end_talk()
        if action=="band_show":
            if m.count("part",6)==6 and p.f.place=="Harbor" and p.subject=="ten_stage":p.listen(true)
        else:p.listen(false,i if action=="band_solo" else -1)
        return
    if i<0:return
    if action=="band_ask":
        m.grant(game,"met%d"%i)
        p.track(where(m,i))
    elif action=="band_give" and m.has("air%d"%i):
        m.grant(game,"met%d"%i)
        m.grant(game,"part%d"%i,55,36,{},1)
        var n=m.count("part",6)
        if game.pin_id in [JOBS[i],ROOM[i]]:m.pin(game,"")
        if n==6 and game.pin_id=="":m.pin(game,"ten_stage")
        game.checkpoint()
        audio.cue("ten_dawn",-12.)
        p.say([TEXT[i][3],"取回乐部 · "+ROLES[i]+"    %d / 6。按 L 再按 J，可以在信册里合奏。"%n if n<6 else "六张乐谱都写好了。到琥珀湖畔灯塔西边的琴台来吧。"],
            [["听听新谱 · "+ROLES[i],"band_solo"],["收好乐谱","back"]])
