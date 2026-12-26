extends RefCounted
const Book=preload("res://scripts/overland/survey.gd")
var field

func setup(f):
    field=f
    match f.place:
        "Watchroom":
            f.record("passage",Vector3(0,0,4.61),"回到琥珀湖畔",1.74,.91)
            f.record("charts",Vector3(0,0,-1.28),"翻阅航海图",2.12,1.91)
        "SnowInn":
            f.record("passage",Vector3(0,0,4.61),"回到霜星雪岭",1.74,.91)
            f.record("stove",Vector3(0,0,-3.14),"炉边休整",2.38,1.92)
        "Harbor":
            f.record("keeper",Book.SITE.Harbor.chart_table[2],"进入守灯人的小屋",1.73,2.61)
            f.record("cape",Book.SITE.Harbor.cape[2],"眺望落日",1.34,1.59)
        "Ridge":
            f.record("lodge",Book.SITE.Ridge.snow_lodge[2],"进入雪松驿站",1.76,2.61)

func interact(id:String)->bool:
    match id:
        "keeper","lodge","passage":
            field.mode="travel"
            field.lock(true)
            Score.cue("door",-8.)
            if id=="keeper":Travel.change(Travel.WATCH,false,null,Vector2.UP)
            elif id=="lodge":Travel.change(Travel.LODGE,false,null,Vector2.UP)
            elif field.place=="SnowInn":Travel.change(Travel.RIDGE,false,Vector3(-7,0,19.68))
            else:Travel.change(Travel.HARBOR,false,Vector3(-19,0,-9.98))
            return true
        "stove":
            Journey.mark("snow_lodge")
            Journey.rest()
            Journey.recall_roamers("Ridge")
            Score.cue("rest",-8.)
            field.talk(id,"雪松驿站  ·  炉边夜话",["手套搁在火边，冰珠一滴一滴落下来。听，远处有两口钟，在雪地里等着彼此的回声。","体力与魔力已恢复。去冰湖北面，登上东、西两座高台，用 G 让提灯和铜钟共鸣。"],.56,"lamp")
        "charts":
            Journey.mark("chart_table")
            field.talk(id,"守灯人的航海图",["纸上只有两道笔迹。深色的墨水画出西边的长桥，浅色的金粉在东面水上连成一串星。","从市集向西走，过长桥后往东走到尽头。面朝西，顺着六级岩台连跳，就能登上灯塔。","还有行很小的字。登塔看过海，便能在琥珀湖畔按 N 入夜。三处码头的莲灯，等你用提灯唤醒。"],.51,"song")
        "cape":
            Journey.mark("cape")
            Score.cue("songbirds",-7.,.84)
            field.notify("海岬古灯塔    ·    N 切换昼夜    ·    P 留影    ·    V 结束观景" if Journey.has("chart_table") else "海岬古灯塔    ·    按 P 留影，按 V 结束观景")
            field.cam.scenic=true
        _:return false
    Journey.checkpoint()
    return true
