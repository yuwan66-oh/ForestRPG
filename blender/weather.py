"""The falling leaf and fountain glints used by scripts/weather.gd."""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).parent))
from parts_io import *

material("Autumn","926232 e7ac44")
material("Russet","663130 ae5632")
material("Ochre","896132 fbd875")
# Angled fold along the petiole, different tones on the underside.
for right in (1,-1):
    vertices=[(-.114,0,0),(-.052,.043*right,.018),(.024,.066*right,.022),(.079,.036*right,.015),(.13,0,.035),(.005,0,-.013)]
    for j in (0,1,2,3):
        face=(j,j+1,5) if right==-1 else (5,j+1,j)
        mesh(vertices,[face],'Autumn' if right==1 else 'Ochre')
        mesh(vertices,[tuple(reversed(face))],'Russet' if j%2 else 'Autumn')
rod('Russet',(-.16,0,.01),(-.08,0,0),.006,.003,4)
export('amberleaf')

material('Glint','238497 95f6ff')
p=mats['Glint'].node_tree.nodes.get('Principled BSDF')
p.inputs['Emission Color'].default_value=(.19,.64,.76,1)
p.inputs['Emission Strength'].default_value=1.5
pole('Glint',0,0,-.55,.55,.15,.47,4)
pole('Glint',0,0,0,.65,.47,.05,4)
export('glint')
