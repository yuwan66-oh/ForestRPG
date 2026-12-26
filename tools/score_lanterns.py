"""Night on Amber Lake. Original looping barcarolle and distant fireworks."""
import json

import numpy as np

import compose as s
from compose import note, drums, phrase, master, wav, TAU, SR


def evening():
    s.rng = np.random.default_rng(720064)
    s.begin(72, 72)
    chords = [(38, 50, 57, 61, 66), (35, 50, 54, 59, 64), (40, 52, 55, 59, 66),
              (33, 49, 55, 59, 64), (42, 49, 54, 57, 64), (43, 50, 54, 59, 62),
              (40, 50, 55, 59, 66), (33, 52, 57, 59, 61)]
    answers = [
        [(0, .5), (66, 1), (69, .5), (73, .75), (74, .25)],
        [(71, 1.5), (69, .25), (66, .75), (64, .5)],
        [(67, .75), (66, .25), (64, .5), (59, 1.5)],
        [(61, .25), (64, .75), (67, .5), (69, 1.5)],
        [(76, .5), (73, .5), (69, .75), (66, .25), (64, 1)],
        [(62, 1.5), (66, .5), (64, .5), (59, .5)],
        [(55, .5), (59, .75), (64, .25), (69, .75), (67, .25), (66, .5)],
        [(61, 1.), (59, .5), (57, .75), (0, .75)]]
    for j in range(24):
        t = 3 * j
        base, a, b, c, top = chords[j % 8]
        note(t, 2.81, base, 'air', .29, .03)
        note(t+.05, 1.74, a, 'bow', .14, -.26)
        for i, key in enumerate([base+12, b, c, a, top, c]):
            note(t+i*.5+(.028 if i % 2 else 0.), .95, key, 'harp', .34 if i in (0, 3) else .19, (-1)**i*.37)
        if j >= 8:
            note(t+1.45, .57, top + 12, 'glass', .063, .64)
            drums(t, 'low', .155, -.05)
            drums(t+2.5, 'hat', .039, -.53)
        if j >= 16:
            note(t+.47, 2.47, b, 'air', .19, -.46)
            note(t+1.55, 1.34, c, 'horn', .10, .37)
        voice = ['glass', 'flute', 'flute'][j//8]
        line = answers[j % 8]
        assert phrase(t, line, voice, [.22, .287, .23][j//8], -.19, .86) == 3
        if j >= 16:
            phrase(t+.019, [(k+12 if k else 0, d) for k,d in line], 'glass', .083, .21)
    master('seven_lanterns', .31, .094)
    t = np.arange(round(SR*1.41))/SR
    body = np.sin(TAU*(62*t+1.32*(1.-np.exp(-t*59.))))*np.exp(-t*9.1)
    body += s.noise(len(t), 45, 500)*np.exp(-t*6.84)*.84
    for j in range(17):
        u = np.maximum(t-s.rng.uniform(.12, .84), 0)
        body += s.noise(len(t), 1350, 7300)*np.minimum(u*644, 1)*np.exp(-u*47.)*.214
    wav('seven_bloom', body*np.minimum((t[-1]-t)*16., 1.)*np.minimum(t*581, 1.), .49)


if __name__ == '__main__':
    evening()
    path = s.BASE / 'checks/seven'
    path.mkdir(exist_ok=True, parents=True)
    (path / 'evening.json').write_text(json.dumps(s.report, indent=2), 'utf8')
