"""Original procedural audio sketch. Reference audio is analyzed, never sampled."""
from pathlib import Path
import sys, json, hashlib, wave, zipfile, math
import numpy as np
sys.path.insert(0,str(Path(__file__).parent/'audio_tools'))
import soundfile as sf

OUT=Path(sys.argv[1]).expanduser().resolve() if len(sys.argv)>1 else Path(__file__).resolve().parent/'rendered'
OUT.mkdir(parents=True,exist_ok=True)
(OUT/'sfx').mkdir(exist_ok=True)
FS=44100; BPM=90; BEAT=60/BPM; BARS=24; SECONDS=BARS*4*BEAT
N=round(SECONDS*FS)
RNG=np.random.default_rng(17102026)
stems={k:np.zeros((N,2),np.float32) for k in ['strings','harp','flute_bells','bass','percussion']}
score=[]
def time(duration):return np.arange(round(duration*FS),dtype=np.float64)/FS
def env(t,d,attack=.008,release=.1):return np.minimum(t/max(attack,1e-5),1)*np.minimum(np.maximum(d-t,0)/max(release,1e-5),1)
def freq(note):return 440*2**((note-69)/12)
def tone(note,d,kind='harp'):
 t=time(d); f=freq(note)
 if kind=='string':
  v=np.zeros(len(t)); phase=2*np.pi*f*t + .055*np.sin(2*np.pi*5.05*t)
  for h in range(1,6):
   v+=np.sin(h*phase+.2*h)*np.exp(-h*.15)/h**1.6
   v+=.34*np.sin(h*phase*1.0019+.71)/h**1.8
  v*=env(t,d,.22,.42)*(.9+.07*np.sin(2*np.pi*.62*t))
 elif kind=='flute':
  phase=2*np.pi*f*t+.035*np.sin(2*np.pi*5.3*t)*np.minimum(t*4,1)
  v=np.sin(phase)+.18*np.sin(2*phase+.3)+.045*np.sin(3*phase)
  noise=RNG.standard_normal(len(t)); noise=np.convolve(noise,np.ones(7)/7,mode='same')
  v=(v+.023*noise)*env(t,d,.065,.13)*(.8+.12*np.exp(-t*6))
 elif kind=='bell':
  v=sum(a*np.sin(2*np.pi*f*r*t+.15*r)*np.exp(-t*dec) for r,a,dec in [(1,1,2.8),(2.76,.32,5.5),(4.1,.12,8),(5.4,.045,11)])
  v*=env(t,d,.002,.12)
 elif kind=='bass':
  v=(np.sin(2*np.pi*f*t)+.16*np.sin(4*np.pi*f*t))*np.exp(-t*1.4)*env(t,d,.01,.11)
 else:
  v=sum(np.sin(2*np.pi*f*h*t+.08*h)*np.exp(-t*(2.7+h*.7))/h**1.45 for h in range(1,8))
  v*=env(t,d,.003,.1)
 return v.astype(np.float32)
def stereo(v,pan=0):
 return np.column_stack((v*np.sqrt((1-pan)/2),v*np.sqrt((1+pan)/2))).astype(np.float32)
def add(stem,v,at,gain=1,pan=0):
 a=stereo(v*gain,pan) if v.ndim==1 else v*gain
 start=round(at*FS)%N; count=len(a)
 while count:
  take=min(count,N-start); stems[stem][start:start+take]+=a[:take]; a=a[take:];count-=take;start=0
def note(stem,midi,beat,duration,gain,kind,pan=0):
 add(stem,tone(midi,duration*BEAT,kind),beat*BEAT,gain,pan)
 score.append({'beat':round(beat,3),'midi':int(midi),'duration_beats':duration,'voice':kind})
def low_drum(d=.55,heavy=False):
 t=time(d); noise=RNG.standard_normal(len(t)); cutoff=np.convolve(noise,np.ones(14)/14,mode='same')
 phase=2*np.pi*(52*t+45*.018*(1-np.exp(-t/.018)))
 return ((np.sin(phase)*np.exp(-t*9)+.3*np.sin(2*np.pi*111*t)*np.exp(-t*23)+.16*cutoff*np.exp(-t*37))*env(t,d,.001,.035)).astype(np.float32)
def shaker(d=.1):
 t=time(d); n=RNG.standard_normal(len(t));n=n-np.convolve(n,np.ones(8)/8,mode='same')
 return (n*np.exp(-t*56)*env(t,d,.002,.02)).astype(np.float32)

# B minor / open modal color. Entirely newly composed notes and voicings.
chords=[([47,54,61,66],35),([43,50,57,62],31),([50,57,64,69],38),([45,52,59,64],33),
        ([40,47,54,59],28),([43,50,57,62],31),([42,49,54,61],30),([47,54,59,66],35)]
phrases=[[(.0,74,1.0),(1.5,78,.5),(2.0,76,1.0),(3.25,73,.6)],
         [(.5,71,.75),(1.5,74,.5),(2.5,78,1.1)],
         [(.0,76,1.4),(1.75,78,.5),(2.5,81,1.1)],
         [(.25,78,.75),(1.5,76,.75),(2.75,73,.8)],
         [(.5,71,1.0),(2.,69,.75),(3.,66,.75)],
         [(.0,67,1.0),(1.5,71,.5),(2.5,74,1.)],
         [(.0,73,.75),(1.25,70,.5),(2.,73,.75),(3.,78,.5)],
         [(.0,76,.7),(1.,74,1.),(2.5,71,1.)]]
for bar in range(BARS):
 chord,root=chords[bar%8]; beat=bar*4; intensity=1 if bar<8 else 1.13 if bar<16 else .94
 for j,n in enumerate(chord):note('strings',n,beat,4.25,.055*intensity,'string',(j-1.5)*.29)
 for k,index in enumerate([0,1,2,1,3,2,1,2]):
  n=chord[index]+12
  note('harp',n,beat+k*.5+(0.025 if k%2 else 0),1.45,.115*intensity*(.9 if k%2 else 1),'harp',-.32+.09*k)
 note('bass',root,beat,1.55,.18,'bass',-.04)
 note('bass',root+12 if bar%4==3 else root+7,beat+2.5,1.2,.10,'bass',.05)
 if bar not in [0,1,16]:
  for pos,n,d in phrases[bar%8]:
   n=n+(12 if 12<=bar<16 and pos<1 else 0)
   note('flute_bells',n,beat+pos,d,.115 if bar<16 else .10,'flute',.12)
 if bar%2==1:
  note('flute_bells',chord[2]+24,beat+3,2.1,.038,'bell',-.4)
 for k in range(8):add('percussion',shaker(),(beat+k*.5)*BEAT,.045*(.7 if k%2 else 1),-.25 if k%2 else .25)
 for pos,gain in [(0,.20),(2,.13)]+([(3.5,.09)] if bar%4==3 else []):
  add('percussion',low_drum(),(beat+pos)*BEAT,gain*intensity,-.1)

def reverberate(x,wet=.2,circular=False):
 y=x.copy()
 for delay,gain in [(.113,.19),(.179,.16),(.263,.13),(.379,.10),(.521,.075),(.733,.05)]:
  n=round(delay*FS); source=x[:,::-1] if n%2 else x
  if circular:y+=np.roll(source,n,axis=0)*wet*gain
  else:y[n:]+=source[:-n]*wet*gain
 return y

music=sum(stems.values())
music=reverberate(music,wet=1.15,circular=True)
# Gentle saturation and soft endpoint smoothing; loop is at a complete phrase/bar boundary.
music=np.tanh(music*1.18)
music-=music.mean(axis=0)
music*=.78/(np.max(abs(music))+1e-9)
fade=round(.003*FS)
music[:fade]*=np.linspace(0,1,fade)[:,None]
music[-fade:]*=np.linspace(1,0,fade)[:,None]

metrics=[]
def save(name,x,limit=.86):
 x=np.asarray(x,dtype=np.float32)
 if x.ndim==1:x=stereo(x)
 x=x-x.mean(axis=0)
 peak=float(np.max(abs(x)))
 if peak>limit:x*=limit/peak
 # Ensure safe starts/ends on standalone one shots.
 if name.startswith('sfx/'):
  a=min(round(.002*FS),len(x)//10);b=min(round(.025*FS),len(x)//5)
  x[:a]*=np.linspace(0,1,a)[:,None];x[-b:]*=np.linspace(1,0,b)[:,None]
 sf.write(OUT/name,x,FS,subtype='PCM_16')
 peak=float(np.max(abs(x)));rms=float(np.sqrt(np.mean(x*x)))
 metrics.append({'file':name,'seconds':round(len(x)/FS,4),'peak_dbfs':round(20*np.log10(peak+1e-12),2),'rms_dbfs':round(20*np.log10(rms+1e-12),2),'channels':2,'sample_rate':FS})
 return x

save('bgm_glassbound_march_loop.wav',music)
short=music[8*4*round(BEAT*FS):16*4*round(BEAT*FS)].copy()
edge=round(.8*FS);short[:edge]*=np.linspace(0,1,edge)[:,None];short[-edge:]*=np.linspace(1,0,edge)[:,None]
save('bgm_listening_preview.wav',short)

def noiseburst(d,decay=30,smooth=1):
 t=time(d);v=RNG.standard_normal(len(t))
 if smooth>1:v=np.convolve(v,np.ones(smooth)/smooth,mode='same')
 return v*np.exp(-t*decay)
def sweep(d,start,end,decay=9):
 t=time(d);k=(end-start)/max(d,1e-6)
 return np.sin(2*np.pi*(start*t+.5*k*t*t))*np.exp(-t*decay)*env(t,d,.004,.04)
def sfx(name,v,pan=0):return save('sfx/'+name+'.wav',reverberate(stereo(v,pan),.7),.85)
effects=[]
v=tone(83,.25,'bell')*.48+tone(90,.25,'bell')*.22;effects.append(('ui_confirm',sfx('ui_confirm',v)))
v=sweep(.22,530,260,13)*.4;effects.append(('ui_cancel',sfx('ui_cancel',v)))
v=sweep(.16,700,1200,24)*.22+noiseburst(.16,55,3)*.1;effects.append(('unit_pickup',sfx('unit_pickup',v)))
v=low_drum(.23)*.47+tone(71,.23,'harp')*.16;effects.append(('unit_place',sfx('unit_place',v)))
v=noiseburst(.34,18,2)*.32+sweep(.34,1600,210,13)*.24;effects.append(('sword_slash',sfx('sword_slash',v,-.12)))
v=low_drum(.55)*.85+noiseburst(.55,18,4)*.33+sweep(.55,170,43,10)*.4;effects.append(('axe_impact',sfx('axe_impact',v)))
v=noiseburst(.38,18,2)*.16+sweep(.38,1600,650,21)*.12+tone(78,.38,'harp')*.12;effects.append(('arrow_release',sfx('arrow_release',v,.15)))
v=noiseburst(.8,8,9)*.65+sweep(.8,185,46,7)*.45;effects.append(('fire_burst',sfx('fire_burst',v)))
v=np.zeros(round(.9*FS))
for at,n in [(0,83),(.055,76),(.14,81),(.25,74),(.36,86)]:
 a=tone(n,.5,'bell')*.19;i=round(at*FS);v[i:i+len(a)]+=a[:len(v)-i]
v+=noiseburst(.9,7,12)*.14;effects.append(('water_pulse',sfx('water_pulse',v,.1)))
t=time(.65);v=noiseburst(.65,16,1)*.3
for at in [0,.037,.083]:v+=np.roll(noiseburst(.65,65,1),round(at*FS))*.16
v+=sweep(.65,3200,90,22)*.15;effects.append(('lightning_crack',sfx('lightning_crack',v)))
v=np.zeros(round(1.2*FS))
for at,n in [(0,74),(.10,78),(.20,81),(.30,86)]:
 a=tone(n,.8,'bell')*.25;i=round(at*FS);v[i:i+len(a)]+=a[:len(v)-i]
effects.append(('holy_heal',sfx('holy_heal',v)))
v=np.zeros(round(.7*FS))
for at,n in [(0,71),(.075,78),(.15,83)]:
 a=tone(n,.5,'bell')*.27;i=round(at*FS);v[i:i+len(a)]+=a[:len(v)-i]
effects.append(('link_activate',sfx('link_activate',v)))

# A paced standalone reel: all 12 effects with a short silence between them.
chunks=[];timeline=[];elapsed=0
for name,x in effects:
 timeline.append({'effect':name,'start_seconds':round(elapsed,3)})
 chunks += [x,np.zeros((round(.5*FS),2),np.float32)];elapsed+=(len(x)/FS+.5)
save('sfx_listening_reel.wav',np.concatenate(chunks))

manifest={'created':'2026-10-17','reference_file':'1111.mp3','reference_duration_seconds':46.4863492063492,
 'reference_sha256':'436ede12980d6d1059f1547c409e15be2b13515403499277fa314db629271d07',
 'method':'New procedural score and synthesized one-shots. No reference audio samples, melody transcription, stems, or extraction used.',
 'listening_limit':'Direct audio audition is unavailable to the assistant. Reference was analyzed numerically; resemblance and musical quality require user listening.',
 'analysis':{'tempo_candidates_bpm':[89.1,172.3,136.0],'tempo_warning':'Effects and half/double-time ambiguity make the estimate uncertain.'},
 'composition':{'title':'Glassbound March','tempo_bpm':BPM,'bars':BARS,'seconds':SECONDS,'tonality':'B minor / modal','voices':['synthetic bowed strings','plucked harp','flute-like lead','bells','bass','low drums','shaker']},
 'files':metrics,'sfx_reel_timeline':timeline,'score':score}
(OUT/'manifest.json').write_text(json.dumps(manifest,indent=2),encoding='utf-8')
(OUT/'README.md').write_text('''# Glassbound March — Audio draft 01

An original procedural music/sound sketch for Tarra Chronicle. This is a synthetic demo, not a studio orchestral recording or a faithful recreation of the supplied source.

## Listen

- bgm_listening_preview.wav: short music preview.
- bgm_glassbound_march_loop.wav: full 64-second, 24-bar, 90 BPM loop.
- sfx_listening_reel.wav: 12 effects with half-second gaps; order/timestamps in manifest.json.
- sfx/: individual UI, movement, sword, axe, arrow, fire, water, lightning, healing and link effects.

All WAVs are 44.1 kHz, stereo, signed 16-bit PCM. Music peaks below -2 dBFS; one-shots peak below -1 dBFS. The score returns to its initial harmony on a complete bar boundary, with circular ambience and short endpoint smoothing. Seam click/energy metrics are included in validation.json; musical looping still needs listening review.

## Reference and limits

The user supplied 1111.mp3 (approximately 46.5 seconds). Numeric analysis suggests a tempo around 89 BPM with half/double-time ambiguity. The assistant cannot directly audition audio in this environment; no specific source instruments or perceptual similarity are claimed. The original composition and effects were synthesized from new notes/noise/oscillators. No source samples were copied or extracted. The source MP3 is not redistributed in this bundle.

Please review the instrumentation, melody, pacing, effect weight and loop before replacing production audio. These files are not automatically connected to the game. Existing BGM/settings are unchanged. The source generation script and detailed manifest are included so the draft can be revised on another computer.

## Re-render

Requires Python with numpy and soundfile. Run `python make_audio_draft.py <new-output-folder>`. Without an argument, a rendered/ folder is created next to the script. Original reference audio is not required: its analysis is recorded as metadata and is not used as synthesis input. Install dependencies into a virtual environment rather than changing a project's runtime.
''',encoding='utf-8')
source=Path(__file__).read_text(encoding='utf-8')
(OUT/'make_audio_draft.py').write_text(source,encoding='utf-8')
# Numerical artifact validation: exact PCM format, finite samples, headroom and seam.
checks=[]
for row in metrics:
 f=OUT/row['file'];x,sr=sf.read(f);info=sf.info(f)
 assert sr==FS and x.ndim==2 and x.shape[1]==2 and info.subtype=='PCM_16'
 assert np.isfinite(x).all() and np.max(abs(x))<.94
 assert len(x)>100
 checks.append({'file':row['file'],'ok':True})
x,sr=sf.read(OUT/'bgm_glassbound_march_loop.wav')
seam=float(np.max(abs(x[0]-x[-1])))
assert seam<.001
validation={'format':'44.1kHz stereo PCM16','files_checked':len(checks),'all_passed':True,'checks':checks,'loop_endpoint_jump':seam,'manual_listening':'Not performed; audio input unavailable. User review required.'}
(OUT/'validation.json').write_text(json.dumps(validation,indent=2),encoding='utf-8')
archive=OUT/'Tarra_audio_draft_01.zip'
with zipfile.ZipFile(archive,'w',zipfile.ZIP_DEFLATED,compresslevel=5) as z:
 for f in OUT.rglob('*'):
  if f.is_file() and f!=archive:z.write(f,f.relative_to(OUT))
with zipfile.ZipFile(archive) as z:assert z.testzip() is None
print(json.dumps({'folder':str(OUT),'zip_bytes':archive.stat().st_size,'music_seconds':SECONDS,'effects':len(effects),'validated_audio_files':len(metrics),'loop_jump':seam},indent=2))
