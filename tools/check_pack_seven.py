"""Exercise exactly the PE extracted from the ZIP. The only test harness
edits localise script dependencies/output paths and enumerate packed assets.
Do not modify the executable or load game data from the editor project."""
from pack_seven import *
EXE=WORK/'独立试玩'/PACKAGE/GAME
PROBE=WORK/'harness'
OUT=BASE/'mounted'
JS='user://'
def stub(key):
    path=PROBE/(key+'.gd')
    data=(SRC/'checks'/(key+'.gd')).read_text('utf8')
    text=data.replace('res://checks/seven/',JS).replace('res://checks/journey/',JS)
    text=text.replace('res://checks/eight/',JS).replace('res://checks/nine/',JS).replace('res://checks/ten/',JS)
    text=text.replace('res://checks/arena','user://arena').replace('res://checks/stag/','user://stag/')
    text=re.sub(r'res://checks/([^"]+?\.gd)"',lambda m:(PROBE/m[1]).as_posix()+'"',text)
    if key=='matte':
        required=json.loads((BASE/'fonts.json').read_text('utf8'))['required']
        text=text.replace('DirAccess.get_files_at(dir)','ResourceLoader.list_directory(dir)')
        text=text.replace('func run():\n','''func run():
    verify(ProjectSettings.get_setting("application/config/version")=="__VERSION__.0","correct version")
    verify(not FileAccess.file_exists("res://assets/raw/boss_stag_actions.jpg"),"no raw assets")
    verify(not FileAccess.file_exists("res://checks/driver.gd"),"no embedded tests")
    print("APP ",ProjectSettings.get_setting("application/config/name")," ",OS.get_user_data_dir())
    var glyphs=__GLYPHS__
    for label in ["sans","serif"]:
        var typeface=load("res://assets/type/"+label+".ttf")
        verify(typeface is FontFile and not typeface.allow_system_fallback,"bundled "+label)
        var missing=""
        for c in glyphs:
            if not typeface.has_char(c.unicode_at(0)):missing+=c
        verify(missing=="",label+" missing "+missing)
        print("FONT ",label," ",glyphs.length()," missing ",missing.length())
'''.replace('__VERSION__',str(VERSION)).replace('__GLYPHS__',json.dumps(required,ensure_ascii=False)))
    put(path,text)
    return path.as_posix()
def mounted(keys,show=False):
    meta=json.loads((BASE/'package.json').read_text('utf8'))
    expected=meta['sha256']
    assert digest(EXE)==expected==digest(DELIVERY/PACKAGE/GAME)
    assert digest(DELIVERY/ZIP_NAME)==meta['zip_sha']
    for name in ['driver','sightlines','stems','rgb','seven_driver','seven_duel','seven_path','seven_pulse']:
        stub(name)
    if VERSION>=8:
        for name in ['seven_trek','eight_plan','eight_route']:stub(name)
        if 'eight_grind' in keys:stub('eight_journey')
    if VERSION>=9:
        needed=list(keys)
        visited=set()
        while needed:
            key=needed.pop()
            if key in visited:continue
            visited.add(key)
            stub(key)
            src=(SRC/'checks'/(key+'.gd')).read_text('utf8')
            needed.extend(re.findall(r'res://checks/([a-z0-9_]+)\.gd',src))
    for key in keys:
        label=key.split('/')[-1]+('_render' if show else '')
        home=WORK/'mounted'/label
        out=OUT/label
        home.mkdir(exist_ok=True,parents=True)
        out.mkdir(exist_ok=True,parents=True)
        for d in ['arena','stag']:(home/PROFILE/d).mkdir(exist_ok=True,parents=True)
        visual=show or key in ['audio','weather']
        flags=[] if visual else ['--headless']
        flags+=['--fixed-fps','60','--main-pack',str(EXE),'--script',stub(key),'--test-source=res://checks/'+key+'.gd','--']
        if visual:flags+=['--bundled-fonts']
        if key=='battle':flags+=['--full']
        print('PE',label,flush=True)
        p=subprocess.run([str(GODOT)]+flags,env=child(home),cwd=home,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=2400 if key in ("seven_trek","eight_journey","ten_journey") else 720,creationflags=subprocess.CREATE_NO_WINDOW)
        text=p.stdout.decode('utf8',errors='replace').replace('\r','')
        put(out/'run.log',text)
        bad=re.search(r'ERROR:|WARNING:|FAILED|leaked at exit|SCRIPT ERROR',text)
        if p.returncode or bad or not re.search(r'PASS|tests=\d+ failures=0',text):
            print(text[:1260],text[-300:])
            raise RuntimeError(label,p.returncode)
        print(text.strip().splitlines()[-1],flush=True)
        for f in (home/PROFILE).rglob('*'):
            if f.suffix in ['.png','.json']:shutil.copy2(f,out/f.name)
        assert digest(EXE)==expected
    print('MOUNTED PASS',expected)
if __name__=='__main__':
    sys.path.insert(0,str(SRC/'checks'))
    from seven import FULL
    tests=[k for k in sys.argv[1:] if not k.startswith('--')]
    if '--full' in sys.argv:tests=FULL
    if not tests:tests=['matte','seven_trek','seven_ledger','seven_owl','seven_relay','stag']
    if not all(re.fullmatch('[a-z0-9_]+',key) for key in tests):raise ValueError(tests)
    mounted(tests, '--display' in sys.argv)
