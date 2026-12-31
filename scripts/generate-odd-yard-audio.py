"""Generate short original interface sounds. No background track or samples."""
from pathlib import Path
from math import pi, sin, exp
import struct
import wave
out = Path(__file__).resolve().parents[1] / 'entry/src/main/resources/rawfile/gamesNext/oddYard/audio'
out.mkdir(exist_ok=True, parents=True)
for name, hz, slide, span in [('tap',640,-165,0.092), ('tool',430,360,0.21), ('miss',270,-145,0.18),
                               ('find',840,240,0.14), ('stamp',680,570,0.32)]:
    rate = 24000
    frames = bytearray()
    for i in range(int(span * rate)):
        t = i / rate
        p = 2*pi*t*(hz+slide*t/(2*span))
        envelope = min(1,t/.005) * exp(-4*t/span) * min(1,(span-t)/.01)
        frames.extend(struct.pack('<h',round(6800*envelope*(sin(p)+.25*sin(2.03*p)))))
    with wave.open(str(out / (name+'.wav')), 'wb') as sound:
        sound.setparams((1, 2, rate, 0, 'NONE', 'not compressed'))
        sound.writeframes(frames)
