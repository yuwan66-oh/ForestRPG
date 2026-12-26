extends RefCounted
## Combat-only overlays. Keep the centre clear when the owl's clock is active.
const Spire=preload("res://scripts/growth/zenith.gd")

static func indicator(h):
    var r=h.rules
    var tone=Color(Spire.COLORS[r.vault-1])
    h.plate(Rect2(714,20,151,36),h.INK,tone,7)
    h.label("深渊  %d / 4"%r.vault,790,44,16,tone,h.font,1)
    if not h.active or r.owl:return
    var key=r.sign_element()
    var c=Color("91c7ff") if key==7 else h.COLORS[key]
    h.plate(Rect2(507,66,266,60),h.INK,tone,9)
    h.skill_icon(key,Vector2(542,96),.81,c)
    var title=r.ELEMENTS[key]+"星印"
    if r.turn>7:title+="   敌伤 +%d%%"%((r.turn-7)*18)
    h.label(title,574,90,16,c)
    h.label("星印已亮    ·    受伤减半" if r.attuned else "命中多削 1 盾，受伤减半",574,113,15,h.PAPER)

static func receipt(h,trial,hero,win):
    var tone=Color(Spire.COLORS[trial.index]) if win else h.RED
    h.plate(Rect2(280,149,720,381),Color("091423f6"),tone,25)
    h.plate(Rect2(288,157,704,365),Color.TRANSPARENT,Color(tone,.48),22)
    h.diamond(Vector2(640,149),23,h.INK)
    h.diamond(Vector2(640,149),22,tone,false)
    h.diamond(Vector2(640,149),9,tone)
    h.label("星穹深渊    ·    "+Spire.ROOMS[trial.index],640,202,18,tone,h.display,1)
    var title="星穹守灯人" if trial.last() else Spire.NAMES[trial.index]+"   ·   胜"
    h.label(title if win else "星火暂熄",640,252,34,h.PAPER,h.display,1)
    for i in 4:
        var hue=Color(Spire.COLORS[i]) if i<trial.splits.size() else h.MUTE
        var x=454+i*124
        h.plate(Rect2(x-55,278,110,40),Color("1d2d3d"),hue,7)
        var number="%d 回合"%trial.splits[i] if i<trial.splits.size() else Spire.ROOMS[i]
        h.label(number,x,304,16,hue,h.font,1)
    var note="试炼从首层再起，旅途中的行囊与装备不受影响"
    var extra="按星印出招或使用守灯，避开致命重击"
    if win and trial.last():
        var p=trial.prize
        note=("新纪录    ·    " if trial.bested else "")+"本次 %d 回合     最佳 %d 回合     登顶 %d 次"%[Spire.sum_rounds(trial.splits),Spire.sum_rounds(hero.best_tower),hero.ascents]
        var xp="+%d EXP"%p.gain if p.gain>0 else "EXP 已满"
        extra="%s      林币 +%d      星辉 +%d      守望辉晶 +%d"%[xp,p.coins,p.stars,p.items.get("prism",0)]
    elif win:
        note="下一层   ·   "+Spire.NAMES[trial.index+1]+"          "+Spire.RULE_SUMMARY[trial.index+1]
        extra="休整后     HP   %d / %d       MP   %d / %d       烤鱼 ×%d"%[trial.cache.hp,h.rules.max_hp,trial.cache.mp,h.rules.max_mp,trial.cache.meals]
    h.label(note,640,359,19,h.PAPER,h.display,1)
    h.label(extra,640,392,17,tone,h.font,1)
