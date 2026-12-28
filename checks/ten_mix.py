"""Measure timing and each instrument from a real recording, ignoring background
ambience. Fit all dry tracks jointly so a related note in a different instrument
cannot count as an audible part. Inputs are the game's own original stems."""
from pathlib import Path
from fractions import Fraction
import numpy as np
import soundfile as sf
from scipy.signal import correlate, resample_poly

SOURCE=Path(__file__).resolve().parents[1]/'assets/audio/journey'
RATE=12000
TRIM=[1.14,.97,1.17,1.,.72,1.12]


def mono(audio, hz):
    scale=Fraction(RATE,hz)
    signal=audio.mean(1) if audio.ndim==2 else audio
    return resample_poly(signal.astype(np.float64),scale.numerator,scale.denominator)


def reference(folder=SOURCE):
    stems=[]
    for i in range(6):
        data,hz=sf.read(folder/f'ten_tune{i}.ogg',always_2d=True)
        assert data.shape==(64*hz,2)
        stems.append(mono(data,hz)*TRIM[i])
    return np.column_stack(stems)


def estimate(mix, parts, start, duration, muted=None, anchor=None):
    left=int(start*RATE)
    count=int(duration*RATE)
    x=parts[left:left+count]
    on=np.ones(6)
    if muted is not None:
        on[muted]=0.
    template=x@on
    # The full take is searched only once. Later excerpts must be on the
    # same clock even after muting or bringing a part back into the ensemble.
    low=0 if anchor is None else max(0,int((anchor+start-.16)*RATE))
    high=len(mix) if anchor is None else int((anchor+start+.16)*RATE)+count
    y=mix[low:high]
    assert len(y)>=len(x)
    dot=correlate(y,template,mode='valid',method='fft')
    power=np.r_[0.,np.cumsum(y*y)]
    scores=dot/np.sqrt(np.maximum(power[count:]-power[:-count],1.e-10)*np.sum(template**2))
    j=int(np.argmax(scores))
    recorded=y[j:j+count]
    gains=np.linalg.lstsq(x,recorded,rcond=None)[0]
    median=float(np.median(gains[on>0]))
    return dict(start=start,duration=duration,muted=muted,scale=round(median,4),
                onset=round((low+j-left)/RATE,5),correlation=round(float(scores[j]),4),
                ratios=[round(float(g/max(median,1.e-7)),3) for g in gains])


def verify(interval):
    assert interval['correlation']>.67 and interval['scale']>.004, interval
    for i,g in enumerate(interval['ratios']):
        if i==interval['muted']:
            assert abs(g)<.19,interval
        else:
            assert .45<g<1.58, interval
