import sys,json,hashlib,shutil
from pathlib import Path
sys.path.insert(0,str(Path('.godot/audio_dsp').resolve()))
import numpy as np
import soundfile as sf
RATE=44100
out=Path('assets/audio/combat_v2');out.mkdir(parents=True,exist_ok=True)
srcout=Path('docs/audio_sources/combat_v2');srcout.mkdir(parents=True,exist_ok=True)
used={}; rows=[]
def sample(name,pitch=1):
 root=Path('docs/audio_sources/combat_v2')
 p=root/name
 x,sr=sf.read(p,dtype='float32',always_2d=True);x=x.mean(axis=1)
 active=np.flatnonzero(abs(x)>max(.001,float(abs(x).max())*.015))
 if len(active):x=x[max(0,active[0]-int(sr*.002)):active[-1]+1]
 x=np.interp(np.arange(int(len(x)*RATE/sr/pitch))*sr*pitch/RATE,np.arange(len(x)),x)
 x=x/max(.001,float(abs(x).max()))
 if name not in used:
  used[name]=hashlib.sha256(p.read_bytes()).hexdigest()
 return x
def filt(x,lo,hi):
 f=np.fft.rfftfreq(len(x),1/RATE)
 mask=np.minimum(1,f/max(lo,1))**2*np.minimum(1,hi/np.maximum(f,1))**3
 return np.fft.irfft(np.fft.rfft(x)*mask,len(x))
def render(key,v):
 rng=np.random.default_rng(913+v)
 length={'sword_slash':.24,'axe_impact':.32,'arrow_release':.21,'fire_burst':.36,'water_pulse':.32,'lightning_crack':.27,'holy_heal':.48}[key]
 y=np.zeros(int(length*RATE));layers=[]
 def add(name,gain,pitch=1,delay=0):
  x=sample(name,pitch*(.96+.04*v));start=int(delay*RATE);n=min(len(x),len(y)-start)
  y[start:start+n]+=x[:n]*gain;layers.append({'source':name,'gain':gain,'pitch':pitch,'delay':delay})
 idx=f'{v:03d}'
 if key=='sword_slash':
  add('knifeSlice.ogg' if v%2==0 else 'knifeSlice2.ogg',.43,1.5)
  add('impactMetal_light_'+idx+'.ogg',.27,1.2,.006)
  add('impactPunch_medium_'+idx+'.ogg',.64,1.05)
 elif key=='axe_impact':
  add('chop.ogg',.43,.82)
  add('impactPunch_heavy_'+idx+'.ogg',.78,.78)
  add('impactWood_heavy_'+idx+'.ogg',.25,.86,.005)
 elif key=='arrow_release':
  add('knifeSlice2.ogg',.20,2.05)
  add('impactWood_light_'+idx+'.ogg',.36,1.35)
  add('impactPunch_medium_'+idx+'.ogg',.56,1.25)
 elif key=='fire_burst':
  add('impactSoft_heavy_'+idx+'.ogg',.58,.8)
  add('impactGlass_heavy_'+idx+'.ogg',.25,.72)
 elif key=='water_pulse':
  add('impactSoft_medium_'+idx+'.ogg',.55,.78)
  add('impactGlass_medium_'+idx+'.ogg',.30,.80,.014)
 elif key=='lightning_crack':
  add('impactMetal_medium_'+idx+'.ogg',.36,1.3)
  add('impactGlass_light_'+idx+'.ogg',.25,1.4)
  add('impactPunch_heavy_'+idx+'.ogg',.44,1.16)
 else:
  add('impactGlass_light_'+idx+'.ogg',.25,.75)
  add('impactBell_heavy_'+idx+'.ogg',.12,1.25)
 t=np.arange(len(y))/RATE
 if key!='holy_heal':
  thump=np.sin(2*np.pi*(95*t-180*t*t))*np.exp(-t*45)
  y+=thump*(.18 if key in ['axe_impact','fire_burst'] else .08)
 noise=filt(rng.normal(0,1,len(y)),700,6500)
 if key=='fire_burst':y+=noise*.20*np.exp(-t*13)
 if key=='water_pulse':y+=filt(noise,150,1700)*.45*np.exp(-t*15)
 if key=='lightning_crack':y+=noise*.18*np.exp(-t*45)*(0.65+0.35*np.cos(t*360))
 y=filt(y,70,11000)
 # A short entry/exit fade avoids PCM clicks; leave headroom for overlapping hits.
 fade=min(int(.003*RATE),len(y)//2);y[:fade]*=np.linspace(0,1,fade)
 tail=int(.045*RATE);y[-tail:]*=np.linspace(1,0,tail)**1.5
 y=np.tanh(y*1.25)
 peak=.60 if key!='holy_heal' else .40
 y*=peak/max(.001,float(abs(y).max()))
 p=out/f'{key}_{v+1}.wav';sf.write(p,y,RATE,subtype='PCM_16')
 rows.append({'path':str(p).replace('\\','/'),'duration':length,'peak':float(abs(y).max()),'rms':float(np.sqrt(np.mean(y*y))),'layers':layers,'sha256':hashlib.sha256(p.read_bytes()).hexdigest()})
for key in ['sword_slash','axe_impact','arrow_release','fire_burst','water_pulse','lightning_crack','holy_heal']:
 for v in range(3):render(key,v)
# Kenney license copies are already stored with the runtime derivatives.

manifest={'date':'2026-10-20','source_urls':['https://kenney.nl/assets/impact-sounds','https://kenney.nl/assets/rpg-audio'],'license':'CC0-1.0; edited layered derivatives','sample_rate':RATE,'channels':1,'seed':913,'source_sha256':used,'outputs':rows}
Path('docs/audio_combat_v2_manifest.json').write_text(json.dumps(manifest,indent=2),encoding='utf-8')
print('Built',len(rows),'short layered impact clips;',sum(p.stat().st_size for p in out.glob('*.wav')),'bytes')
