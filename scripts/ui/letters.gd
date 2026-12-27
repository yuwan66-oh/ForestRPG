extends "res://scripts/ui/ink.gd"
## The selected address is the same target used by the atlas and field compass.
const Roads=preload("res://scripts/post/roads.gd")
const Cards=preload("res://assets/ui/ten_cards.png")
const TABS=["旧邮路","六地委托","漂流信笺","印记与旅伴"]
const CHAPTERS=["迟到的邮戳","渡口的旧桨","三个人的回执","在雪上敲钟","夜航鳐 · 折夜","收信人"]
const PARTS=["一","二","三","四","五","六"]
const EXCERPTS=[
    "旧邮筒锁了十年，今晨却收到一封信。\n去森荫镇喷泉西南，拜访新任邮差笺禾。",
    "槐音在洪水之夜送出过六封信。\n沿南桥走到琥珀湖畔，请芦婆辨认第七封。",
    "砚青、栖风和澈各自收着一枚邮印。\n先去哪儿都行。选择下方的邮印来追踪。",
    "叶、风、潮，三枚印合起来是一盏灯。\n穿过雪岭冰湖，听听守钟人冬弦的故事。",
    "让盘旋了十年的折夜卸下那些回执。\n准备好补给，前往雪岭西北的夜航灯台。",
    "折夜终于停下了翅膀。\n回到森荫镇，和笺禾一起决定这封信的归宿。"
]
const SENDER=["ten_scribe","ten_boat","ten_scout","ten_warden","ten_wing","ten_scribe"]
const SEALS=["叶印","风印","潮印"]
const TONE=Color("372b24")
const NOTE=Color("69533f")
const SEAL=Color("943d31")
const ACT=Rect2(801,545,317,45)
const EXIT=Rect2(1075,89,83,37)
var f
var post
var m
var tab:=0
var item:=0
var witness:=0
var tip:=""
var age:=0.
var pointing:=""
var archive:=false
const CONCERT=Rect2(580,606,233,34)
const BOOKMARK=Rect2(838,606,275,34)
const TRACE=Rect2(198,500,260,53)
const HOME=Rect2(510,500,260,53)
const COLOR=Rect2(822,500,260,53)
const BACK=Rect2(974,164,108,36)
var memory=[0,0,0,0]
var art:={}

func _ready():
    super()
    hide()

func open(owner_post):
    archive=false
    post=owner_post
    f=post.f
    m=post.m
    memory[0]=mini(5,m.phase())
    witness=0
    if m.phase()==2:
        for i in 3:
            if Journey.pin_id in [Roads.WITNESS[i],m.HINT[i]] or (m.has("seal%d"%witness) and not m.has("seal%d"%i)):witness=i
    if post.bonus():tab=0
    item=memory[tab]
    f.mode="letters"
    f.lock(true)
    f.cam.scenic=false
    f.ttl=0.
    mouse_filter=MOUSE_FILTER_STOP
    tip=""
    update_pin()
    show()
    Score.cue("page",-8.)

func close():
    f.mode="free"
    f.lock(false)
    mouse_filter=MOUSE_FILTER_IGNORE
    hide()
    Score.cue("return",-12.)

func update_pin():
    pointing=""
    if tab==0:
        if item==m.phase() and not (item==2 and m.has("seal%d"%witness)):pointing=m.next_main(Journey,witness)
        if item==5 and post.bonus():pointing="ten_scribe"
    elif tab==1:pointing=Roads.SIDES[item] if m.has("done%d"%item) else m.next_side(Journey,item)
    elif tab==2 and not m.has("mail%d"%item) and m.has("done4"):pointing="ten_mail%d"%item

func action()->String:
    if pointing!="":
        if Journey.pin_id==pointing:return "取消此处追踪"
        if tab==1 and m.has("done%d"%item):return "约棋    ·    "+Roads.subject(pointing)
        return "追踪  ·  "+Roads.subject(pointing)
    if tab==0:
        if item>m.phase():return "尚未抵达"
        if item==2 and m.phase()==2:return "这枚邮印已收下"
        return "此程已完成"
    if tab==1:return "委托已完成"
    if tab==2:return "已收录" if m.has("mail%d"%item) else "寻邮透镜尚未取得"
    if item<4:
        if not m.can_wear(item):return "还需 %d 封信笺"%(Roads.INKS[item][2]-m.count("mail",12))
        return "卸下印记" if m.ink==item else "盖上这枚印记"
    if not m.can_bring(item-3):return "三印归航后相伴" if item==6 else "完成对应委托后相伴"
    return "暂别旅伴" if m.companion==item-3 else "邀请同行"

func ready_action()->bool:
    if pointing!="":return true
    return tab==3 and (m.can_wear(item) if item<4 else m.can_bring(item-3))

func confirm():
    if not ready_action():return
    if pointing!="":
        var active=pointing==Journey.pin_id
        m.pin(Journey,"" if active else pointing)
        Journey.checkpoint()
        close()
        f.notify("已取消追踪" if active else "已标在大陆图上    ·    "+f.Atlas.NAMES[Roads.zone(pointing)]+"    "+Roads.subject(pointing))
        return
    if item<4:
        m.ink=-1 if m.ink==item else item
        tip="印记已取下" if m.ink==-1 else "已加盖「"+Roads.INKS[item][0]+"」"
    else:
        m.companion=0 if m.companion==item-3 else item-3
        tip="旅伴回家了" if m.companion==0 else ["煤球","纸鸢","小夜航"][m.companion-1]+"伴你同行"
    age=2.1
    Score.cue("page",-8.,1.2)
    Journey.checkpoint()

func select_tab(i):
    if i==tab:return
    tab=posmod(i,4)
    select_item(memory[tab])

func select_item(i):
    item=posmod(i,rows())
    memory[tab]=item
    tip=""
    Score.cue("letter",-8.,1.14)
    update_pin()

func seal_select(i):
    witness=posmod(i,3)
    Score.cue("letter",-7.)
    update_pin()

func tab_box(i):
    return Rect2(395+i*162,82,152,51)
func rows():return [6,6,12,7][tab]

func row_box(i):
    if tab==3:return Rect2(121,203+i*54,398,48)
    if tab==2:return Rect2(121+(i%2)*203,205+floori(i/2.)*62,195,55)
    return Rect2(121,205+i*62,398,55)
func seal_box(i):
    return Rect2(598+i*177,483,165,39)

func _input(e):
    if not visible or f.mode!="letters":return
    var key=e is InputEventKey and e.pressed and not e.echo
    var click=e is InputEventMouseButton and e.pressed
    if not (key or click):return
    get_viewport().set_input_as_handled()
    if archive:
        bookmark_action(e,key,click)
        return
    if (key and e.keycode==KEY_J) or (click and e.button_index==MOUSE_BUTTON_LEFT and CONCERT.has_point(e.position)):
        hide()
        post.listen()
        return
    if (key and e.keycode==KEY_B) or (click and e.button_index==MOUSE_BUTTON_LEFT and BOOKMARK.has_point(e.position)):
        archive=true
        Score.cue("letter",-8.)
        return
    if key:
        match e.keycode:
            KEY_L,KEY_ESCAPE,KEY_TAB:close()
            KEY_A,KEY_LEFT:select_tab(tab-1)
            KEY_D,KEY_RIGHT:select_tab(tab+1)
            KEY_UP,KEY_W:select_item(item-1)
            KEY_DOWN,KEY_S:select_item(item+1)
            KEY_1,KEY_2,KEY_3:
                if tab==0 and item==2:seal_select(e.keycode-KEY_1)
            KEY_ENTER,KEY_KP_ENTER,KEY_SPACE,KEY_E:confirm()
    elif e.button_index==MOUSE_BUTTON_RIGHT:close()
    elif e.button_index in [MOUSE_BUTTON_WHEEL_DOWN,MOUSE_BUTTON_WHEEL_UP]:select_item(item+(-1 if e.button_index==MOUSE_BUTTON_WHEEL_UP else 1))
    elif e.button_index==MOUSE_BUTTON_LEFT:
        if EXIT.has_point(e.position):close()
        elif ACT.has_point(e.position):confirm()
        else:
            for i in 4:
                if tab_box(i).has_point(e.position):select_tab(i)
            for i in rows():
                if row_box(i).has_point(e.position):select_item(i)
            if tab==0 and item==2:
                for i in 3:
                    if seal_box(i).has_point(e.position):seal_select(i)

func _process(delta):
    if visible:
        tick(delta)
        age=maxf(0.,age-delta)

func title_at(i)->String:
    match tab:
        0:return CHAPTERS[i] if i<=m.phase() else "尚未拆封"
        1:return Roads.TALES[i]
        2:return Roads.STAMPS[i][0] if m.has("mail%d"%i) else f.Atlas.NAMES[f.Atlas.OUTDOORS[i>>1]]
    return Roads.INKS[i][0] if i<4 else ["黑猫 · 煤球","报春纸鸢","小夜航"][i-4]

func status(i)->String:
    match tab:
        0:return "已寄达" if i<m.phase() else ("在途" if i==m.phase() else "")
        1:return "已获棋印" if m.has("won%d"%i) else ("已完成" if m.has("done%d"%i) else ("已接取" if m.has("start%d"%i) else f.Atlas.NAMES[Roads.zone(Roads.SIDES[i])]))
        2:return ""
    if i<4:return "生效中" if m.ink==i else ("%d 封"%Roads.INKS[i][2] if not m.can_wear(i) else "可加盖")
    return "同行中" if m.companion==i-3 else ("可同行" if m.can_bring(i-3) else "未结识")

func place()->String:
    if tab==0:return Roads.zone(Roads.WITNESS[witness] if item==2 else SENDER[item])
    if tab==1:return Roads.zone(Roads.SIDES[item])
    if tab==2:return f.Atlas.OUTDOORS[item>>1]
    return f.Atlas.OUTDOORS[[4,1,3,5,0,2,5][item]]

func details()->Array:
    if tab==0:
        if item>m.phase():return ["封蜡还未干透。\n上一个收信人会为你指出方向。",""]
        if item==5 and m.has("end"):
            var tail="还有旅人的回信等你拆阅" if post.bonus() else ("回信已收好，窗台上还有一枚小爪印" if m.has("postlude") else "找齐十二封信并完成全部委托，回镇收信")
            return [("笺禾读完了信，广场上亮起一盏盏灯。" if m.has("public") else "钥匙在门边，信里的秘密只属于两个人。")+"\n"+tail,"终章  ·  "+("六地同灯" if m.has("public") else "只给你听")]
        if item==2:
            var k="seal%d"%witness
            if m.has(k):return [["桥上有一块浅色的木板。那晚，\n看桥人和鹿神曾一起救起落水的人。","槐音把自己在吊篮里的座位让给了栖风，\n还留下了一条红围巾。","那条空舟载走了最后一位送信人。\n她往钟声的方向去了。"][witness],""]
            if m.has("ask%d"%witness):return [m.goal(Journey) if Journey.pin_id==pointing else ("前往"+Roads.subject(pointing)+"，找回这段记忆。"),""]
        return [EXCERPTS[item],["锁了十年的邮筒  ·  森荫镇","会飞的鱼  ·  琥珀湖畔","","三枚邮印已齐","建议 Lv.12 以上    ·    拂晓之前","你可以决定谁来听这封信"][item]]
    if tab==1:
        if m.has("done%d"%item):
            var score="    ·    最佳 %d 盏"%m.scores[item] if m.scores[item] else ""
            return [post.progress(item),"邮路棋    ·    棋印 %d / 6"%m.count("won",6)+score+"    ·    "+Roads.BOONS[item]]
        return [post.progress(item),Roads.BOONS[item]+"    ·    "+Roads.AWARDS[item]]
    if tab==2:
        if m.has("mail%d"%item):return [Roads.STAMPS[item][1],Roads.STAMPS[item][2]+"    ·    邮票「"+preload("res://scripts/post/lamps.gd").TITLES[item+4]+"」"]
        var v=Roads.DEST["ten_mail%d"%item][2]
        var dir=("西" if v.x<0 else "东")+("北" if v.z<0 else "南")
        return ["在"+f.Atlas.NAMES[place()]+"的"+dir+"方，收听提灯的回声。\n看见封蜡闪光时按 G 显影，再用 E 拾取。","完成磨镜师的委托后，可追踪未找到的信笺"]
    if item<4:return [Roads.INKS[item][1]+"。\n一枚印记仅在冒险战斗中生效，可随时更换。","收集 %d 封漂流信笺    ·    当前 %d / 12"%[Roads.INKS[item][2],m.count("mail",12)]]
    if item==6:return ["它从天河尽头游来，腹下系着一封信。\n那是折夜写给你的。","与折夜交手时卸下三枚邮印，胜利后相伴"]
    return [("踩着自己的影子跟着你。\n赶路时偶尔会抄近路，一转身就在脚边。" if item==4 else "把风的颜色系在背后。\n风筝沿着走过的路，在空中画出弧线。"),"完成「"+Roads.TALES[0 if item==4 else 3]+"」后相伴    ·    同时一位旅伴"]

func small_portrait(id:String,p:Vector2):
    if not art.has(id):art[id]=load("res://assets/characters/folk/"+id+".png")
    draw_texture_rect_region(art[id],Rect2(p-Vector2(27,25),Vector2(54,54)),Rect2(0,0,72,72))

func envelope(p:Vector2,lit:bool):
    var c=LIGHT if lit else RIM
    draw_rect(Rect2(p-Vector2(13,9),Vector2(26,18)),c,lit,-1. if lit else 1.6)
    line([p+Vector2(-12,-8),p+Vector2(0,2),p+Vector2(12,-8)],RIM if lit else c,1.8)
    if lit:draw_circle(p+Vector2(0,1),4,SEAL)

func lines_copy(body:String,y:float):
    var rows=[]
    for section in body.split("\n"):
        var row=""
        for ch in section:
            if ui.get_string_size(row+ch,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x>511.:
                rows.append(row)
                row=""
            row+=ch
        rows.append(row)
    for k in rows.size():
        text(rows[k],602,y+k*29,19,TONE,ui,0,0)

func _draw():
    if not visible or not m:return
    draw_rect(Rect2(0,0,1280,720),Color("04111bc5"))
    cut_panel(Rect2(87,65,1110,596),Color("000810af"),Color.TRANSPARENT,18)
    cut_panel(Rect2(83,55,1114,600),Color("0d202afc"),GOLD,17)
    cut_panel(Rect2(92,64,1096,582),Color.TRANSPARENT,Color(RIM,.63),11,1.)
    lantern(Vector2(147,105),.74)
    text("旅 人 信 册",183,116,29,LIGHT,serif)
    rule(113,1165,143,RIM)
    for i in 4:
        var r=tab_box(i)
        var p=r.get_center()
        if tab==i:
            cut_panel(r,Color("634129"),GOLD,8)
            rhomb(Vector2(p.x,143),5,GOLD)
        text(TABS[i],p.x,p.y+7,20,LIGHT if tab==i else ASH,serif,1)
    cut_panel(EXIT,Color("0b141b"),RIM,6)
    text("关闭",1116,114,16,PAPER,ui,1)
    text(["第七封信","六地委托","漂流信笺","印记与旅伴"][tab],128,187,20,GOLD,serif)
    text(["邮印    %d / 3"%m.count("seal",3),"完成    %d / 6"%m.count("done",6),"收录    %d / 12"%m.count("mail",12),"印记    %d / 4"%mini(4,floori(m.count("mail",12)/3.))][tab],513,186,16,TEAL,ui,2)
    for i in rows():
        var r=row_box(i)
        var p=r.get_center()
        var active=i==item
        var s=status(i)
        var c=TEAL if s in ["已寄达","已完成","同行中","生效中","已获棋印"] else (LIGHT if active else ASH)
        cut_panel(r,Color("413325") if active else Color("162f3b"),GOLD if active else Color("375059"),6.,1.5 if active else 1.)
        if tab==0:
            rhomb(Vector2(152,p.y),17,GOLD if active else RIM,true)
            text(PARTS[i],152,p.y+6,16,GOLD,serif,1)
        elif tab==1:small_portrait(Roads.SIDES[i],Vector2(153,p.y))
        elif tab==2:envelope(Vector2(r.position.x+24,p.y),m.has("mail%d"%i))
        else:
            draw_circle(Vector2(154,p.y),15,SEAL if active else Color("23505a"))
            text(["晨","月","照","归","猫","鸢","鳐"][i],154,p.y+6,17,LIGHT,serif,1)
        text(title_at(i),r.position.x+(47 if tab==2 else 66),p.y+7,17 if tab==2 else 19,LIGHT if active else PAPER)
        text(s,r.end.x-18,p.y+6,16,c,ui,2)
    cut_panel(Rect2(553,162,605,450),Color("dcc192"),Color("966446"),8)
    cut_panel(Rect2(561,170,589,434),Color("f7e7c2"),Color("faeabd"),5)
    draw_texture_rect_region(Cards,Rect2(585,182,540,156),Rect2(0,52*f.Atlas.OUTDOORS.find(place()),180,52))
    for j in 4:draw_circle(Vector2(554,205+114*j),5,NOTE)
    for j in 4:cut_panel(Rect2(537,201+114*j,19,7),RIM,GOLD,2)
    var t=title_at(item)
    if tab==2 and not m.has("mail%d"%item):t="未显影 · 第 %02d 封"%(item+1)
    text(t,600,379,25,TONE,serif,0,0)
    var area=Roads.PEOPLE[Roads.SIDES[item]] if tab==1 else f.Atlas.NAMES[place()]
    if tab==3:area="战斗印记" if item<4 else "同行旅伴"
    text(area,1116,377,17,SEAL,ui,2,0)
    rule(597,1117,393,Color("b9905e"))
    var detail=details()
    lines_copy(detail[0],425)
    if tab==0 and item==2 and m.phase()>=2:
        for i in 3:
            var r=seal_box(i)
            cut_panel(r,SEAL if witness==i else Color("e4d1a9"),NOTE,5,1.)
            text("%d   %s  ·  %s"%[i+1,SEALS[i],"已收" if m.has("seal%d"%i) else Roads.subject(Roads.WITNESS[i])],r.get_center().x,r.position.y+26,16,LIGHT if witness==i else NOTE,ui,1,0)
    else:text(detail[1],601,511,16,SEAL,ui,0,0)
    rule(597,1117,532,Color("b9905e"))
    var can=ready_action()
    text(tip if age>0 else ("E   确认" if can else "旅途留影"),602,574,17,NOTE,ui,0,0)
    cut_panel(ACT,SEAL if can else Color("cfb688"),NOTE,7)
    text(action(),ACT.get_center().x,574,18,PAPER if can else TONE,ui,1,0)
    text("A D  切换页签      W S  选择      E  确认      L  收起",128,623,15,ASH)
    cut_panel(CONCERT,BOOK,TEAL if m.count("part",6)>0 else RIM,5.)
    text("J    采风与合奏    ·    %d / 6"%m.count("part",6),696,629,16,LIGHT,ui,1)
    cut_panel(BOOKMARK,BOOK,GOLD if m.count("mail",12)>=3 else RIM,5.)
    text("B     书库与书签" if m.has("library") else "B     书库的线索    ·    %d / 3"%mini(3,m.count("mail",12)),975,629,16,LIGHT,ui,1)
    if archive:bookmark()

func bookmark_action(e,key,click):
    var code=e.keycode if key else KEY_NONE
    var p=e.position if click and e.button_index==MOUSE_BUTTON_LEFT else Vector2(-1,-1)
    if code in [KEY_L,KEY_TAB] or EXIT.has_point(p):close()
    elif code in [KEY_ESCAPE,KEY_B] or BACK.has_point(p) or (click and e.button_index==MOUSE_BUTTON_RIGHT):
        archive=false
        Score.cue("page",-9.)
    elif code in [KEY_E,KEY_ENTER,KEY_KP_ENTER] or TRACE.has_point(p):
        if f.place=="Archive":return
        var on=Journey.pin_id=="ten_folio"
        m.pin(Journey,"" if on else "ten_folio")
        Journey.checkpoint()
        close()
        f.notify("已取消追踪" if on else "已标记书库    ·    森荫镇东南方")
    elif code==KEY_R or HOME.has_point(p):
        if not can_return():return
        close()
        Score.cue("find",-8.)
        Travel.change(Travel.TOWN,false,Vector3(-3.94,0,6.58),Vector2.UP)
    elif code==KEY_C or COLOR.has_point(p):
        if not m.has("lampgift"):return
        m.aurora=not m.aurora
        Journey.checkpoint()
        Score.cue("letter",-7.)

func can_return()->bool:
    return m.has("bound") and f.place in f.Atlas.OUTDOORS and not f.player.recovering and not f.player.airborne and f.player.is_on_floor() and not Travel.busy and not f.bells.active

func bookmark():
    draw_rect(Rect2(0,0,1280,720),Color("020d16d9"))
    cut_panel(Rect2(156,138,968,445),Color("0e252f"),GOLD,14.)
    cut_panel(Rect2(164,146,952,429),Color.TRANSPARENT,Color(RIM,.6),11.,1.)
    text("无 址 书 库",204,201,29,LIGHT,serif)
    text("森荫镇东南    ·    一册无人签收的书",417,196,17,ASH)
    cut_panel(BACK,INK,RIM,6.)
    text("B   合上",1028,188,16,ASH,ui,1)
    rule(195,1084,221,RIM)
    var clues=[
        "在大陆各处寻找闪光的信笺，按 G 显影，E 拾取。",
        "带上三封信，去镇子东南的书台按 G。"
    ]
    if m.has("library"):
        clues=["沿两侧书堆向北跳，阅读两页残信。两页集齐时，正中的书堆会升起。",
            "到星钟下按 E，按先后顺序还原涨水夜的记忆。"]
    if m.has("bound"):
        clues=["这本书替每个没有地址的旅人，留下了一页回家的路。",
            "在室外站稳，用「归页」回到镇上邮筒。不消耗林币或物资。"]
    if m.count("won",6)==6 and not m.has("lampgift"):clues[1]="棋印已齐。与书库里的装订师岚页交谈，领取星墨灯芯。"
    text(clues[0],208,274,22,PAPER,serif)
    text(clues[1],208,313,22,PAPER,serif)
    var charms=["漂流信笺","残页","棋印"]
    var progress=[m.count("mail",12),int(m.has("rainpage"))+int(m.has("tollpage")),m.count("won",6)]
    var links=[("取消追踪" if Journey.pin_id=="ten_folio" else "E   追踪书库") if f.place!="Archive" else "已在书库",
        ("R   归页回镇" if can_return() else "室外站稳后可回镇") if m.has("bound") else "解开星钟后可回镇",
        ("C   换回原色" if m.aurora else "C   换上星墨") if m.has("lampgift") else "集齐棋印找岚页"]
    for i in 3:
        var rect=[TRACE,HOME,COLOR][i]
        var x=rect.position.x
        var max_count=[12,2,6][i]
        var n=progress[i]
        var status=[f.place!="Archive",can_return(),m.has("lampgift")][i]
        text(charms[i],x+4,393,18,GOLD,serif)
        text("%02d  /  %02d"%[n,max_count],x+255,393,18,PAPER,num,2)
        for j in max_count:
            var w=256./max_count
            cut_panel(Rect2(x+3+j*w,414,w-4,18),TEAL if n>j else INK,TEAL if n>j else RIM,4.,1.)
        cut_panel(rect,Color("473622") if status else INK,GOLD if status else RIM,7.)
        text(links[i],x+130,533,18,LIGHT if status else ASH,ui,1)
