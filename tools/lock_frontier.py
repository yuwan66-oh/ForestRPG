"""Only touch phase-six import metadata after the first Godot import."""
import re
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]/'assets'
def lock(path,pairs):
    old=path.read_text('utf8')
    current=old
    for k,v in pairs.items():
        current,n=re.subn(r'^'+re.escape(k)+r'=.*$',k+'='+v,current,flags=re.MULTILINE)
        if not n:raise ValueError((path,k))
    if old!=current:
        path.write_text(current,encoding='utf8')
        print('LOCK',path.name)
for f in (ROOT/'models').glob('six_*.glb.import'):
    lock(f,{'import_script/path':'"res://scripts/cottage_import.gd"','meshes/generate_lods':'false'})
for f in ROOT.rglob('*.png.import'):
    if f.name.startswith('six_') or 'frontier' in f.parts:
        lock(f,{'compress/mode':'0','mipmaps/generate':'false','detect_3d/compress_to':'0'})
for f in (ROOT/'audio'/'journey').glob('six_*.ogg.import'):
    lock(f,{'loop':'true'})
