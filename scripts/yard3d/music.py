"""Original miniature scores: a plucked mallet, a warm bass, soft electric keys and brushed drums.
All five pieces are synthesized from oscillators and noise, never sampled media.
"""
import math, random, struct, sys, wave
from pathlib import Path
from array import array

dest=Path(__file__).resolve().parents[2]/'entry/src/main/resources/rawfile/gamesNext/yard3d/audio'
dest.mkdir(parents=True, exist_ok=True)
rate=22050
pi2=math.pi*2

def write(name,buf):
    peak=max(abs(x) for x in buf) or 1
    scale=min(24000/peak,26000)
    pcm=array('h',(round(max(-1,min(1,x))*scale) for x in buf))
    if sys.byteorder=='big':pcm.byteswap()
    with wave.open(str(dest/(name+'.wav')),'wb') as f:
        f.setparams((1,2,rate,0,'NONE','not compressed'))
        f.writeframes(pcm.tobytes())

def pitch(key): return 440*2**((key-69)/12)
def tone(buf,at,key,length,gain,voice,rng):
    base=round(at*rate)
    omega=pi2*pitch(key)
    noise=0.
    for n in range(int(length*rate)):
        t=n/rate
        u=t/length
        tail=min(1,(length-t)*75)
        if voice=='kick':
            wavelet=math.sin(pi2*(50*t+1.5*(1-math.exp(-55*t))))*math.exp(-19*t)
        elif voice=='brush':
            x=rng.uniform(-1,1)
            wavelet=(x-noise)*math.exp(-31*t)
            noise=x
        elif voice=='bass':
            wavelet=(math.sin(omega*t)+.23*math.sin(2*omega*t))*min(1,100*t)*math.exp(-3.8*u)
        elif voice=='keys':
            wavelet=math.sin(omega*t+.32*math.sin(omega*2*t)*math.exp(-3*t))*min(1,22*t)*math.exp(-2.7*u)
        elif voice=='flute':
            wavelet=math.sin(omega*t+.07*math.sin(27*t))*min(1,28*t)*(1-u)**1.4
        else:
            wavelet=(math.sin(omega*t)+.28*math.sin(omega*3.98*t)*math.exp(-16*t)+.07*math.sin(omega*2*t))*math.exp(-5*u)
        buf[(base+n)%len(buf)]+=wavelet*gain*tail*min(1,580*t)

# Offset within eight subdivisions, scale degree above the harmony, number of subdivisions.
songs={
 'chickGolf':(102,[(50,4),(47,3),(43,4),(45,4),(50,4),(54,3),(52,3),(45,4)],
   [[(0,4,2),(3,2,2),(6,0,1)],[(1,1,3),(5,2,2)],[(0,0,2),(4,3,2),(7,4,1)],[(2,2,2),(5,1,2)]]),
 'cushionKart':(130,[(45,3),(48,4),(50,4),(52,4),(53,4),(48,4),(50,3),(52,4)],
   [[(0,0,1),(1,2,2),(4,1,1),(6,3,2)],[(0,2,1),(3,1,1),(5,4,1)],[(1,3,2),(4,2,2),(7,0,1)],[(2,0,1),(3,1,1),(6,2,1)]]),
 'bubblePath':(118,[(48,4),(52,3),(53,4),(50,3),(55,4),(53,4),(52,3),(55,4)],
   [[(0,2,2),(2,4,2),(5,3,2)],[(0,1,1),(4,0,3)],[(1,1,1),(2,2,2),(6,4,2)],[(1,3,3),(5,2,1)]]),
 'lensGarden':(92,[(45,3),(41,4),(48,4),(43,4),(50,3),(45,3),(41,4),(43,4)],
   [[(0,2,5),(6,1,2)],[(2,4,4)],[(1,0,2),(4,2,4)],[(2,3,5)]]),
 'nightBistro':(110,[(48,4),(45,3),(50,3),(55,4),(52,3),(45,3),(50,3),(55,4)],
   [[(0,1,2),(3,3,2),(7,1,1)],[(2,2,2),(5,4,1)],[(1,1,1),(4,0,3)],[(0,4,1),(3,1,1),(6,2,2)]])
}
def track(name):
    bpm,chords,phrases=songs[name]
    beat=60/bpm
    rng=random.Random(name)
    buf=[0.]*round(rate*32*beat)
    quiet=name=='lensGarden'
    drive=name=='cushionKart'
    for bar,(root,third) in enumerate(chords):
        t=bar*4*beat
        steps=[0,third,7,10 if third==3 else 11,14]
        for k in [0,1,2,3]:
            tone(buf,t+.016*k,root+12+steps[k],3.8*beat,.07,'keys',rng)
        for offset,delta in [(0,0),(2.5 if not drive else 2,7)]:
            tone(buf,t+offset*beat,root-12+delta,1.8*beat,.25,'bass',rng)
        for offset,degree,duration in phrases[bar%4]:
            swing=.1 if offset%2 and name=='nightBistro' else 0
            degree=(degree+(1 if bar in [4,6] else 0))%5
            tone(buf,t+(.5*offset+swing)*beat,root+24+steps[degree],(duration*.5+.4)*beat,
                 .16,'flute' if quiet or name=='bubblePath' else 'mallet',rng)
        if not quiet:
            for k in range(8):
                if k in ([0,2,4,6] if drive else [0,4]):tone(buf,t+k*.5*beat,0,.23,.19,'kick',rng)
                if k%2 or k in [2,6]:tone(buf,t+k*.5*beat,0,.13,.032 if k%2 else .056,'brush',rng)
    write(name,buf)

def fx():
    for name,base,change,length in [('hit',550,-430,.13),('bounce',320,-110,.10),('splash',180,530,.30),
        ('tap',670,80,.08),('win',510,940,.52),('miss',245,-158,.31),('star',957,590,.17),('boost',98,270,.34)]:
        rng=random.Random(name)
        buf=[]
        for n in range(int(length*rate)):
            t=n/rate;u=t/length
            v=math.sin(pi2*(base*t+.5*change*t*u))
            if name in ('splash','hit','boost'):v=v*.58+.48*rng.uniform(-1,1)
            buf.append(v*min(1,620*t)*math.exp(-4*u)*(1-u)*.48)
        write(name,buf)
if __name__=='__main__':
    for song in sys.argv[1:] or songs.keys():track(song)
    fx()
