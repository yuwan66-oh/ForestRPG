"""Normalise Godot metadata after importing the new generated module(s).
Only change generated module import metadata. Earlier images remain read-only.
"""
from pathlib import Path
import sys,re
ROOT=Path(__file__).resolve().parents[1]/'assets'
models=set('amberleaf glint coffer chest_lid tavern hall counter fireside oak_table bookstand wick runner'.split())
stag_only='--stag' in sys.argv[1:]
models.update(s for s in sys.argv[1:] if s!='--stag')
def edit(path,values):
    text=path.read_text('utf-8')
    new=text
    for key,value in values.items():
        new=re.sub('^'+re.escape(key)+r'=.*$',key+'='+value,new,flags=re.MULTILINE)
    if new!=text:
        print(path.name)
        path.write_text(new,encoding='utf-8')
for m in ([] if stag_only else models):
    path=ROOT/'models'/(m+'.glb.import')
    if path.exists():
        edit(path,{'import_script/path':'"res://scripts/cottage_import.gd"','meshes/generate_lods':'false'})
for root in ([] if stag_only else [ROOT/'models',ROOT/'characters'/'folk',ROOT/'ui']):
    for path in root.rglob('*.png.import'):
        if root.name=='models' and not any(path.name.startswith(m+'_') for m in models):continue
        edit(path,{'compress/mode':'0','mipmaps/generate':'false','detect_3d/compress_to':'0'})
stag_files=[ROOT/'characters'/'boss'/('stag_'+pose+'.png.import') for pose in ('attack','cast','roar','break')]
for path in stag_files+[ROOT/'sprites'/'stag_wind.png.import']:
    if path.exists():
        edit(path,{'compress/mode':'0','mipmaps/generate':'false','detect_3d/compress_to':'0'})
for p in ([] if stag_only else (ROOT/'audio'/'journey').glob('*.ogg.import')):
    edit(p,{'loop':'true'})
