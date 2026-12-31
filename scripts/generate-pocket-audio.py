"""Short UI transients and percussion, synthesized offline without samples."""
from pathlib import Path
import math, random, struct, wave
out = Path(__file__).resolve().parents[1] / 'entry/src/main/resources/rawfile/gamesNext/pocket/audio'
out.mkdir(exist_ok=True, parents=True)
for name, pitch, slide, dur in [
  ('tap',520,-220,.085),('move',370,290,.125),('miss',230,-120,.20),('win',680,690,.33),
  ('pop',910,-530,.136),('drum0',104,-50,.24),('drum1',202,-72,.19),
  ('drum2',460,-114,.14),('drum3',1190,-310,.1)]:
    samples = bytearray()
    rng=random.Random(name)
    for i in range(round(24000*dur)):
        t=i/24000
        a=2*math.pi*(pitch*t+slide*t*t/(2*dur))
        env=min(1,t/.003)*math.exp(-4.6*t/dur)*min(1,(dur-t)/.015)
        v=math.sin(a)+.26*math.sin(2.17*a)
        if name.startswith('drum'):
            v+=.45*rng.uniform(-1,1)*math.exp(-95*t)
        samples.extend(struct.pack('<h',round(7200*v*env)))
    with wave.open(str(out/(name+'.wav')), 'wb') as f:
        f.setparams((1,2,24000,0,'NONE','not compressed'))
        f.writeframes(samples)
