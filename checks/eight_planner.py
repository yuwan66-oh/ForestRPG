"""Generate a single, fully offline companion with game-authored stat tables.

    python -B checks/eight.py tables --headless eight_tables
    python -B checks/eight_planner.py

The fixture lives beside the capture evidence. Generating this page requires
no access to player profiles, third-party fonts or network services.
"""
import base64
import hashlib
import json
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
TABLES = ROOT / 'checks/eight/tables'
SOURCE = ROOT / 'tools/eight_manual.html'
OUT = TABLES.parent / 'planner.html'
ICONS = {
    'gear': 'ui/seven/pins.png',
    'lamp': 'ui/lamp.png',
    'hero': 'characters/hero/walk_S_01.png',
    **{k: 'ui/eight/'+k+'.png' for k in ('equipment','stars','materials')},
}


def build():
    log = (TABLES / 'eight_tables.log').read_text('utf8')
    assert 'TABLES PASS' in log and 'ERROR:' not in log and 'WARNING:' not in log
    data = json.loads((TABLES / 'planner.json').read_text('utf8'))
    assert data['samples'] == 7518 and len(data['tables']) == 4000 and len(data['hits']) == 3200
    assert len(data['gear']) == 8 and len(data['star']['name']) == 18
    assert list(data['smith']['items'])[0] == 'shell'
    assert len(data['smith']['items']) == 11
    assert data['levels'][0] == 0 and data['levels'][-1] == 7391
    assert data['tables'][0][:6] == [220,60,100,100,10,10]
    assert data['tables'][-5][:6] == [738,132,310,317,127,57]
    for _,lv,rod,coat,lamp,slots,nodes in data['presets']:
        budget = lv - 1 - sum(data['star']['price'][v%6] for v in nodes)
        assert budget >= 0 and len(nodes) == len(set(nodes))
        assert all(1 <= tier <= 5 for tier in (rod,coat)) and 1 <= lamp <= 4
        assert not slots[0] or slots[0] != slots[1]
        for i,k in enumerate(nodes):
            parents = data['star']['parent'][k%6]
            assert not parents or any(k-k%6+p in nodes[:i] for p in parents)
    source = SOURCE.read_text('utf8')
    payload = json.dumps(data,ensure_ascii=False,separators=(',',':')).replace('<',r'\u003c')
    page = source.replace('%%tables%%',payload)
    for alias,path in ICONS.items():
        blob = (ROOT / 'assets' / path).read_bytes()
        assert blob.startswith(b'\x89PNG\r\n') and f'%%{alias}%%' in page
        page = page.replace(f'%%{alias}%%','data:image/png;base64,'+base64.b64encode(blob).decode())
    assert '%%' not in page
    assert not re.search(r'(?:src=|url\()[\'"]?(?!data:)[a-zA-Z]+://',page)
    return page


if __name__ == '__main__':
    page = build().encode('utf8')
    OUT.write_bytes(page)
    print('PLANNER PASS',OUT.name,len(page),hashlib.sha256(page).hexdigest())
