"""Original in-game cues. Run from any directory with Python and NumPy."""
from pathlib import Path
import wave
import numpy as np

OUT = Path(__file__).resolve().parents[1] / 'assets/audio/journey'
SR = 44100
RNG = np.random.default_rng(8031)


def make(name, notes, clang=False):
    mix = np.zeros((int((max(n[0]+n[2] for n in notes)+.42)*SR), 2))
    for at, hz, span, vol, pan in notes:
        t = np.arange(round(span*SR))/SR
        a = np.minimum(1, t/.004)*np.minimum(1, (span-t)/.06)
        tone = np.zeros_like(t)
        for i, (partial, strength) in enumerate([(1., 1.), (2.006, .28), (3.97, .11), (5.507, .05)]):
            tone += np.sin(2*np.pi*hz*partial*t)*np.exp(-(5+i*2)*t/span)*strength
        if clang:
            grit = RNG.standard_normal(len(t))
            tone += np.diff(grit, prepend=0)*.24*np.exp(-78*t)
            tone += .26*np.sin(2*np.pi*hz*1.531*t)*np.exp(-21*t)
        offset = round(at*SR)
        mix[offset:offset+len(t)] += (a*vol*tone)[:, None]*np.sqrt([1.-pan, 1.+pan])
    dry = mix.copy()
    for delay, gain in [(.051,.12), (.084,.08), (.174,.06), (.276,.04)]:
        d = round(delay*SR)
        mix[d:] += dry[:-d, ::-1]*gain
    signal = np.round(27800*mix/np.max(np.abs(mix))).astype('<i2')
    with wave.open(str(OUT/('eight_'+name+'.wav')), 'wb') as target:
        target.setparams((2, 2, SR, 0, 'NONE', 'not compressed'))
        target.writeframes(signal.tobytes())
    print(name, len(mix)/SR, 's', 'peak', np.abs(signal).max())


if __name__ == '__main__':
    make('rise', [(0,440,.54,.52,-.26),(.068,659.25,.68,.64,.18),(.138,987.77,.71,.64,-.3),
                  (.222,1318.51,1.24,.57,.24),(.222,880.,1.42,.46,-.1),(.238,554.37,1.14,.47,.1)])
    make('node', [(0,659.25,.3,.63,-.1),(.051,1320,.52,.66,.23)])
    make('forge', [(0,241,.29,.97,.16),(.158,362,.41,.93,-.14),(.365,724,1.35,.95,0),(.371,1086,.93,.56,.15)], True)
    make('ore', [(0,386.,.35,.83,-.1),(.082,980.,.62,.51,.33)], True)
    make('summon', [(0,392.,1.32,.65,-.2),(.126,586.4,1.61,.85,.2)], True)
