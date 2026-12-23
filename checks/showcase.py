"""Rebuild the offline screening room from actual capture cues and PNGs."""
from html import escape
from pathlib import Path
from string import Template
import json

ROOT=Path(__file__).resolve().parent/"journey"

def get(key):
    return json.loads((ROOT/(key+".json")).read_text(encoding="utf8"))

def chapters():
    cues=get("take_rgb")["cues"]
    cuts=get("reel")["cuts"]
    markers=[("启程","title"),("村长的委托","elder"),("护符与行囊","east"),
        ("炉火旅店","inn"),("过桥遇敌","bridge"),("篝火独白","camp"),
        ("石拱门","arch"),("破盾","turn4"),("晨曦提灯","q"),("鹿神觉醒","aurora"),
        ("补给与星陨","pre_burst"),("森林归宁","peace"),("凯旋","return")]
    both=[]
    for title,mark in markers:
        frame=cues[mark] if mark!="title" else 0
        for s in cuts:
            if s["from"]<=frame<s["until"]:
                short=s["start_frame"]+frame-s["from"]
                both.append([title,round(short/60,4),round(frame/60,4)])
                break
        else:raise ValueError(mark)
    both.append(["旧歌重圆",None,round(cues["post_bard"]/60,4)])
    return both

def stag_chapters():
    frames=json.loads((ROOT.parent/"stag/clip.json").read_text("utf8"))["keyframes"]
    beats=[("受击回弹","recoil",.12),("枝角突袭","attack",.41),("顶角命中","contact",.12),
           ("落叶风刃","wind",.43),("破防虚弱","shards",.41),("圣辉斩追击","weak",.05),
           ("护盾恢复","rise",.18),("觉醒咆哮","roar",1.37),("星陨蓄力","warning",.48),
           ("旅人补给","charged",.43),("星陨森潮","cast",.47)]
    return [["鹿神待机",0.]]+[[title,round(frames["stag_"+key]["seconds"]-lead,4)] for title,key,lead in beats]

def main():
    shots=get("stills")
    assert len(shots)==30
    items=[]
    songs=[]
    for i,t in enumerate(get("album")["tracks"]):
        title=Path(t["file"]).stem[3:]
        area,name=title.split(" · ")
        m,s=divmod(int(t["seconds"]),60)
        cover=("journey_town","journey_bridge","journey_aurora")[i]
        assert (ROOT/"audio-master"/t["file"]).is_file()
        songs.append(f'<button data-file="audio-master/{escape(t["file"])}" aria-pressed="false">'
                     f'<img src="{cover}.png" alt=""><span><small>{i+1:02}　{area}</small>'
                     f'<strong>{name}</strong></span><time>{m}:{s:02}</time></button>')
    for i,s in enumerate(shots,1):
        assert (ROOT/s["file"]).is_file()
        items.append(f'<a href="{s["file"]}"><img alt="" width="1280" height="720" loading="lazy" src="{s["file"]}">'
                     f'<span><b>{i:02}</b>{escape(s["scene"])}</span></a>')
    template=Template((Path(__file__).with_name("showcase.template.html")).read_text(encoding="utf8"))
    html=template.substitute(shots="\n".join(items),songs="\n".join(songs),markers=json.dumps(chapters(),ensure_ascii=False),
        stag_markers=json.dumps(stag_chapters(),ensure_ascii=False),nshots=len(shots))
    out=ROOT/"showcase.html"
    out.write_text(html,encoding="utf-8")
    print(out)

if __name__=="__main__":main()
