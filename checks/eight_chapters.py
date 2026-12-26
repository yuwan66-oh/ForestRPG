"""Native chapter marks and an optional Simplified Chinese tutorial track.

All timings come from the final shot boundaries, in integer 60 Hz frames.
No drawing or music is added to the game recording.
"""
import json
import subprocess

PARTS = {
    "星穹与炉火": "从镇西出发",
    "第一颗星": "初胜与炉火",
    "风铃高地": "踏星过六境",
    "琥珀守望者": "追猎守望者",
    "苍林拂晓杖": "星辉重铸",
    "西桥星盘": "四层星穹深渊",
}
TIPS = {
    "星穹与炉火": "一盏木灯，四十二枚林币。",
    "六境猎记": "按 K，追踪镇西的果壳骑士。",
    "镇西追猎": "按 G 放出脉冲，抢到先手。",
    "初次破盾": "打中弱点。破盾后再把伤害打足。",
    "第一颗星": "首胜升到二级，回满生命和魔力，得一点天赋。",
    "开采星铁": "靠近矿脉按 E，可以反复来采。",
    "南河炉火": "沿南河走，找铁锤旗。",
    "韧壳轻甲": "两枚硬壳，一块蜂蜡，锻成第一件轻甲。",
    "风铃高地": "金圈内按 C 报名。初次跑完也有经验。",
    "踏星渡水": "脉冲照出星桥。看脚下的影子，落稳再跳。",
    "古钟遗迹": "踏着风铃的节拍，跃上积雪的钟塔。",
    "六境足迹": "六十处，全部点亮。",
    "琥珀守望者": "靠近带冠的精英，按 E 挑战。",
    "珀壳王蟹": "带着「行商」多得两成经验。这一战，正好满级。",
    "雪中追光": "回雪岭追踪狐王，取绒毛和辉晶。",
    "雪冕狐王": "在路标或营地按 U，可以再次挑战。",
    "苍林拂晓杖": "集齐三位首领的信物，铸出拂晓杖。",
    "星穹守灯袍": "守灯袍能在敌人行动后恢复生命。",
    "星辉重铸": "在旅店按 T、Y、回车洗点。十九点，刚好学会两门战技。",
    "西桥星盘": "按 Y，追踪镇西的星盘。",
    "星穹深渊": "四层连战，带上自己的装备。",
    "风之槛": "第一层，跟着星印换招，额外削去一盾。",
    "月之镜": "第二层，破盾打断蝶月蚀。",
    "雪之钟": "第三层，看钟盘，对准古鸮的下一声钟。",
    "星之冕": "顶层，按 L 查看战技伤害。",
    "星陨连击": "先按 E 增压，再按 9 打出星陨连击。",
    "双星觉醒": "鹿神半血觉醒。留好增压，打断星陨蓄势。",
    "极光星爆": "按 0，火、光、雷接连落下。",
    "星穹守灯人": "十七回合，点亮「星穹守灯人」。",
    "一趟冒险": "下一趟，换个流派再来。",
}


def landmarks(spans, count):
    assert [s["label"] for s in spans] == list(TIPS)
    assert spans[0]["first"] == 0 and sum(s["length"] for s in spans) == count
    times = [s["first"] for s in spans if s["label"] in PARTS] + [count]
    return [(name, times[i], times[i + 1]) for i, name in enumerate(PARTS.values())]


def clock(frame):
    seconds, ms = divmod(round(frame * 1000 / 60), 1000)
    minute, second = divmod(seconds, 60)
    return f"00:{minute:02d}:{second:02d},{ms:03d}"


def track(spans):
    lines = []
    for i, shot in enumerate(spans, 1):
        # Leave the first and last fade free; keep a small separation at cuts.
        a = shot["first"] + (10 if i == 1 else 1)
        b = shot["first"] + shot["length"] - (30 if i == len(spans) else 2)
        label = TIPS[shot["label"]]
        assert b-a >= 60 and len(label)*60 <= 9.5*(b-a), (label, b-a)
        lines.append(f"{i}\n{clock(a)} --> {clock(b)}\n{label}\n")
    return "\n".join(lines)


def closeups(spans):
    # Offsets refer to a nearest-neighbour 1920 x 1080 copy of 1280 x 720.
    # Stay within the photographed menu; pan from price to result or back.
    # Keep the rest of the campaign at 1:1. No retiming, blending or overlays
    # on the game text. An entire existing frame is replaced by its own crop.
    moves={
        '韧壳轻甲':(30,0,605,186,605,212),
        '六境足迹':(26,0,56,166,56,183),
        '苍林拂晓杖':(31,0,605,184,605,212),
        '星穹守灯袍':(0,31,605,212,605,184),
        '星辉重铸':(206,0,5,156,23,156),
        '星穹深渊':(29,0,632,211,640,199),
        '一趟冒险':(26,0,640,199,632,211)}
    moments=[]
    # Window edges hide the neighbouring columns in the original UI.
    # Leave the entire featured panel in view and the rest of the movie 1:1.
    edges={'gear': [],'tree': [],'tower': []}
    left='0'
    top='0'
    for shot in spans:
        if shot['label'] not in moves:continue
        delay,tail,x,y,tx,ty=moves[shot['label']]
        a=shot['first']+delay
        b=shot['first']+shot['length']-tail
        assert b-a>45 and min(x,y,tx,ty)>=0 and max(x,tx)<=640 and max(y,ty)<=360
        # Half-frame margins make the interval independent of muxer rounding.
        on=f'between(t,{(a-.5)/60:.7f},{(b-.5)/60:.7f})'
        frac=f'(60*t-{a})/{b-a-1}'
        left=f'if({on},{x}+({tx-x})*{frac},{left})'
        top=f'if({on},{y}+({ty-y})*{frac},{top})'
        moments.append(on)
        if shot['label'] in ('星穹深渊','一趟冒险'):
            edges['tower'].append(on)
        elif shot['label']=='星辉重铸':
            edges['tree'].append(on)
        elif shot['label']!='六境足迹':
            edges['gear'].append(on)
    assert len(moments)==len(moves)
    active='+'.join(moments)
    matte=''
    for group,width,tint in [('tower',130,'0a1420'),('tree',82,'0c191d'),('gear',66,'0c191d')]:
        for x in (0,1280-width):
            matte+=(f"drawbox=x={x}:y=0:w={width}:h=ih:c=0x{tint}:t=fill:"
                    f"enable='{'+'.join(edges[group])}',")
    return ("split=2[full][source];[source]scale=1920:1080:flags=neighbor,format=gbrap,"
            f"crop=w=1280:h=720:x='{left}':y='{top}':exact=1,{matte[:-1]}[detail];"
            f"[full][detail]overlay=format=gbrp:enable='{active}'")


def options(folder, spans, count):
    marks = landmarks(spans, count)
    encoded = [";FFMETADATA1"]
    for name, a, b in marks:
        encoded += ["[CHAPTER]", "TIMEBASE=1/60", f"START={a}", f"END={b}", f"title={name}"]
    metadata = folder / "index.ffmeta"
    metadata.write_text("\n".join(encoded)+"\n", encoding="utf8", newline="\n")
    captions = folder / "guide.srt"
    captions.write_text(track(spans), encoding="utf8", newline="\n")
    inputs = ["-f", "ffmetadata", "-i", str(metadata), "-f", "srt", "-i", str(captions)]
    maps = [
        "-map_chapters", "2", "-map", "3:s:0", "-c:s", "mov_text",
        "-disposition:s:0", "0", "-metadata:s:s:0", "language=zho",
        "-metadata:s:s:0", "handler_name=玩法提示 · 简体中文",
        "-force_key_frames", "expr:"+"+".join(f"eq(n,{a})" for _, a, _ in marks),
    ]
    return inputs, maps


def probe(path, *args):
    return json.loads(subprocess.check_output(
        ["ffprobe", "-v", "error", *args, "-of", "json", str(path)],
        encoding="utf8", creationflags=subprocess.CREATE_NO_WINDOW))


def optional_text(path):
    """Keep the tutorial selectable without enabling captions on load.

    Some MOV muxers enable the first text track even with -disposition 0.
    Check the actual muxer result and, if needed, clear only track_enabled
    in that track's tkhd. No media packet, sample offset or other track is
    rewritten. Only intended for the fresh, non-fragmented short we encode.
    """
    f=probe(path, "-show_streams")["streams"]
    assert [s["codec_type"] for s in f] == ["video", "audio", "subtitle", "data"]
    assert f[2]["codec_name"] == "mov_text" and not f[2]["disposition"]["forced"]
    if not f[2]["disposition"]["default"]:
        return
    track = int(f[2]["id"], 0)

    with path.open("r+b") as file:
        def boxes(start, end, kind):
            while start < end:
                file.seek(start)
                length=int.from_bytes(file.read(4), "big")
                name=file.read(4)
                assert 8<=length<=end-start
                if name==kind:
                    yield start+8,start+length
                start+=length

        movie, = boxes(0, path.stat().st_size, b"moov")
        targets=[]
        for node in boxes(*movie, b"trak"):
            head, = boxes(*node, b"tkhd")
            file.seek(head[0])
            version=file.read(1)[0]
            assert version in [0,1]
            file.seek(head[0]+(20 if version else 12))
            if int.from_bytes(file.read(4),"big")==track:
                media,=boxes(*node,b"mdia")
                handler,=boxes(*media,b"hdlr")
                file.seek(handler[0]+8)
                assert file.read(4) in (b"sbtl",b"subt",b"text")
                targets.append(head[0]+3)
        at, = targets
        file.seek(at)
        flag=file.read(1)[0]
        assert flag & 1
        file.seek(at)
        file.write(bytes([flag & ~1]))


def inspect(path, info, spans, count):
    streams = info["streams"]
    assert [s["codec_type"] for s in streams] == ["video", "audio", "subtitle", "data"]
    assert streams[3]["codec_name"] == "bin_data"
    text = streams[2]
    assert text["codec_name"] == "mov_text" and text["tags"]["language"] == "zho"
    assert not text["disposition"]["default"] and not text["disposition"]["forced"]
    decoded = subprocess.check_output(
        ["ffmpeg", "-nostdin", "-v", "error", "-i", str(path), "-map", "0:s:0", "-f", "srt", "-"],
        encoding="utf8", creationflags=subprocess.CREATE_NO_WINDOW)
    assert decoded.strip() == track(spans).strip(), decoded[:160]
    marks = probe(path, "-show_chapters")["chapters"]
    expected = landmarks(spans, count)
    assert len(marks) == len(expected) == 6
    keys = probe(path, "-select_streams", "v", "-show_packets", "-show_entries", "packet=pts_time,flags")["packets"]
    frames = {round(float(p["pts_time"])*60) for p in keys if "K" in p["flags"]}
    for item, (name, start, end) in zip(marks, expected):
        assert item["tags"]["title"] == name and start in frames
        assert abs(float(item["start_time"])-start/60) < .0011
        assert abs(float(item["end_time"])-end/60) < .0011
    info["chapters"] = marks
    return {"chapters": len(marks), "closed_captions": len(spans), "seek_points": len(frames)}
