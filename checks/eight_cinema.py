"""Offline edit from a single complete growth campaign, no save injection.

    python checks/eight.py rehearsal --headless eight_movie
    python checks/eight_cinema.py --plan
    python checks/eight_cinema.py --capture
    python checks/eight_cinema.py
    python checks/eight_cinema.py --fidelity
"""
import re
import subprocess
import sys
import eight as game
import eight_chapters as guide
import seven_capture as camera
import seven_cut as cut


def story(c):
    # Each range is in real 60 Hz ticks. The music alone bridges hard edits.
    return [
        ('星穹与炉火', 7, c['begin']-4),
        ('六境猎记', c['log_Main']+3, c['track_Main']-1),
        ('镇西追猎', c['Main_pulse']-113, c['Main_pulse']+43),
        ('初次破盾', c['acorn_use2']-44, c['acorn_victory']),
        ('第一颗星', c['acorn_victory'], c['first_victory']+95),
        ('开采星铁', c['engage_ore_0']-105, c['engage_ore_0']+87),
        ('南河炉火', c['engage_forge']-132, c['engage_forge']-1),
        ('韧壳轻甲', c['plan_1_2']+3, c['strike_1_2']+85),
        ('风铃高地', c['dash_Windward_flight']-62, c['Windward_bells']-6),
        ('踏星渡水', c['solid_Harbor_flight']-65, c['Harbor_bridge']-5),
        ('古钟遗迹', c['dash_Ridge_flight']-47, c['Ridge_bells']-5),
        ('六境足迹', c['six_lands']+2, c['six_lands']+86),
        ('琥珀守望者', c['Harbor_roam']-86, c['engage_watch_5']-1),
        ('珀壳王蟹', c['Harbor_elite_fight']+9, c['Harbor_elite_daybreak']+70),
        ('雪中追光', c['Ridge_roam']-98, c['engage_watch_7']-1),
        ('雪冕狐王', c['Ridge_elite_burst']-29, c['Ridge_elite_break']+48),
        ('苍林拂晓杖', c['plan_0_5']+1, c['strike_0_5']+88),
        ('星穹守灯袍', c['plan_1_5']+2, c['strike_1_5']+86),
        ('星辉重铸', c['kindle']-3, c['route_stars_0']+98),
        ('西桥星盘', c['engage_zenith']-136, c['engage_zenith']),
        ('星穹深渊', c['check_dial_2']+2, c['check_dial_3']+48),
        ('风之槛', c['tower_1']-61, c['depth1_starburst']+78),
        ('月之镜', c['depth2_hitstop']-39, c['tower_2_phase']-17),
        ('雪之钟', c['depth3_awakening']-58, c['depth3_aurora']+105),
        ('星之冕', c['depth4_fight']+18, c['specials']+117),
        ('星陨连击', c['depth4_use10']-39, c['depth4_meteor_2']+68),
        ('双星觉醒', c['depth4_awakening']-96, c['tower_4_phase']-8),
        ('极光星爆', c['depth4_use11_6']-49, c['depth4_victory']+10),
        ('星穹守灯人', c['depth4_victory']+10, c['tower_4_receipt']+166),
        ('一趟冒险', c['journey_best']+2, c['journey_best']+150)]


def select(c):
    # Keep a few extra moments of each scene on the RGB master for the cut.
    trim={
        '星穹与炉火':(6,32),'镇西追猎':(13,4),'初次破盾':(22,0),'第一颗星':(0,31),
        '开采星铁':(26,16),'南河炉火':(12,0),'风铃高地':(8,65),'古钟遗迹':(4,54),
        '珀壳王蟹':(28,0),'雪冕狐王':(10,15),'苍林拂晓杖':(4,5),
        '星穹守灯袍':(3,9),'星辉重铸':(0,18),'西桥星盘':(10,0),
        '风之槛':(14,7),'月之镜':(15,37),'雪之钟':(11,27),
        '星之冕':(14,34),'星陨连击':(9,17),'双星觉醒':(21,16),
        '极光星爆':(24,0),'星穹守灯人':(0,22)}
    return [(name,a+trim.get(name,(0,0))[0],b-trim.get(name,(0,0))[1]) for name,a,b in story(c)]

def soundtrack(c, when):
    # Continuous sections of the recorded game score. Keep the transition
    # between the final boss's two synchronized layers at the awakening frame.
    start = when('星之冕')
    dawn = when('双星觉醒') + c['depth4_awakening'] - next(a for title,a,_ in select(c) if title=='双星觉醒')
    return [
        (0, c['Main_arrive_4']+990, '森荫镇'),
        (when('风铃高地')-12, c['Windward_arrive']+377, '微风高地'),
        (when('琥珀守望者')-22, c['Harbor_arrive_4']+141, '琥珀湖畔'),
        (when('雪中追光')-19, c['Ridge_arrive_2']+1220, '霜星雪岭'),
        (when('苍林拂晓杖')-8, c['Main_arrive_13']+108, '炉火之夜'),
        (when('风之槛')-2, c['depth3_fight']+66, '钟声'),
        (start, c['depth4_awakening']-(dawn-start), '星冠与拂晓')]


def fidelity():
    """Independently decode every frame and compare to the pre-encoder edit."""
    movie=cut.DELIVER
    info=camera.read(camera.TAKE/'quality.json')
    spans=camera.read(camera.TAKE/'chapters.json')
    count=info['frames']
    assert movie.is_file() and game.digest(movie)==info['sha256']
    # Identical integer time bases prevent the framesync filter silently
    # choosing a neighbour at a rounding boundary. Keep the per-frame report.
    chain=("[0:v]"+cut.picture(spans,count,guide)+",settb=1/60,setpts=N[ref];"
           "[1:v]settb=1/60,setpts=N[video];"
           "[video][ref]ssim=stats_file=frames.log:shortest=1[check]")
    subprocess.run(cut.FF+['-xerror','-threads','4','-i',str(cut.MASTER),'-threads','4','-i',str(movie),
        '-filter_complex_threads','4','-filter_complex',chain,'-map','[check]','-f','null','-'],
        check=True,cwd=camera.TAKE,creationflags=cut.NO_WINDOW)
    rows=(camera.TAKE/'frames.log').read_text('utf8').splitlines()
    assert len(rows)==count
    assert all(row.startswith(f'n:{i} ') for i,row in enumerate(rows,1))
    values=[float(re.search(r'\bAll:([0-9.]+)',row)[1]) for row in rows]
    report=dict(frames=count,sha256=info['sha256'],mean=sum(values)/count,minimum=min(values),
                weakest_frame=values.index(min(values)),by_shot={})
    for shot in spans:
        start=shot['first']
        group=values[start:start+shot['length']]
        report['by_shot'][shot['label']]={'mean':sum(group)/len(group),'minimum':min(group)}
    camera.put(camera.TAKE/'fidelity.json',report)
    print('Decoded',count,'frames. SSIM average',report['mean'],'lowest',report['minimum'])
    assert min(values)>.95 and report['mean']>.98
    print('FIDELITY PASS')


def main():
    assert camera.STAGE=='eight' and camera.ROOT==game.RESULTS
    cut.DELIVER=game.RESULTS/'Lantern-Traveler-8.mp4'
    cut.TITLE='提灯旅人 · 星穹与炉火  |  从第一颗星到星穹守灯人'
    cut.soundtrack=soundtrack
    cut.coverage=story
    cut.edit=select
    if '--capture' in sys.argv:camera.movie()
    elif '--verify' in sys.argv:camera.verify()
    elif '--collect' in sys.argv:camera.collect()
    elif '--fidelity' in sys.argv:fidelity()
    elif '--plan' in sys.argv:
        ref=camera.read(camera.TIMELINE)
        storyboards=select(ref['cues'])
        total=0
        prev=0
        chosen=[]
        for name,a,b in storyboards:
            chosen.append(dict(label=name,first=total,length=b-a))
            assert prev<=a<b<=ref['ticks'],(name,prev,a,b)
            print(f'{total/60:5.1f} (+{(b-a)/60:4.1f}) {name}')
            total+=b-a
            prev=b
        assert guide.track(chosen)
        print(guide.landmarks(chosen,total))
        print('Duration',total/60,'seconds,',total,'frames')
        assert 3600<=total<=5400
    else:cut.main(guide)

if __name__=='__main__':main()
