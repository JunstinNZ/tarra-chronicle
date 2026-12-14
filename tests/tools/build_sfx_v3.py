"""Build twelve differentiated SFX families from licensed foley and original synthesis."""
import hashlib
import json
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / '.godot/audio_dsp'))
import numpy as np
import soundfile as sf

RATE = 44100
SOURCE = ROOT / 'docs/audio_sources/sfx_v3'
OUT = ROOT / 'assets/audio/sfx_v3'
OUT.mkdir(parents=True, exist_ok=True)
used, rows, reel, cue = {}, [], [], 0.0
LENGTHS = dict(sword_slash=.40, axe_impact=.48, arrow_release=.38,
              fire_burst=.72, water_pulse=.65, lightning_crack=.45,
              holy_heal=.90, link_activate=.65, unit_pickup=.14,
              unit_place=.18, ui_confirm=.17, ui_cancel=.19)

def source(name):
    path = SOURCE / name
    if not path.exists():
        candidates = [ROOT / '.godot/rpg_audio_source' / name,
                      ROOT / '.godot/impact_source' / name,
                      ROOT / '.godot/interface_source/Audio' / name,
                      ROOT / '.godot/water_source/ezwa-water_splash' / name]
        shutil.copy2(next(p for p in candidates if p.exists()), path)
    used[name] = hashlib.sha256(path.read_bytes()).hexdigest()
    x, rate = sf.read(path, dtype='float64', always_2d=True)
    x = x.mean(axis=1)
    active = np.flatnonzero(abs(x) > max(.0005, abs(x).max()*.008))
    x = x[max(0, active[0]-int(.002*rate)):active[-1]+1]
    x = np.interp(np.arange(int(len(x)*RATE/rate))*rate/RATE, np.arange(len(x)), x)
    x -= x.mean()
    return x / max(.01, abs(x).max())

def band(x, low=80, high=9500):
    f = np.fft.rfftfreq(len(x), 1/RATE)
    transfer = (f / np.sqrt(f*f+low*low)) * (1/np.sqrt(1+(f/high)**6))
    return np.fft.irfft(np.fft.rfft(x)*transfer, len(x))

def render(key, variant):
    t = np.arange(int(LENGTHS[key]*RATE))/RATE
    y = np.zeros(len(t))
    layers = []
    rng = np.random.default_rng(22100+list(LENGTHS).index(key)*7+variant)
    variation = [.97, 1.0, 1.035][variant]
    def add(name, level, pitch=1.0, delay=0.0, duration=None, offset=0.0):
        x = source(name)
        x = x[int(offset*RATE):]
        x = np.interp(np.arange(int(len(x)/pitch/variation))*pitch*variation, np.arange(len(x)), x)
        if duration: x = x[:int(duration*RATE)]
        fade = min(len(x), int(.035*RATE))
        x[-fade:] *= np.linspace(1,0,fade)**2
        start = int(delay*RATE)
        count = min(len(x),len(y)-start)
        y[start:start+count] += x[:count]*level
        layers.append(dict(source=name, gain=level, pitch=pitch*variation, delay=delay, offset=offset))
    idx = f'{variant:03d}'
    if key == 'sword_slash':
        add('drawKnife'+str(variant+1)+'.ogg', .30, 1.1, duration=.24)
        add('knifeSlice2.ogg', .36, 1.05, duration=.23)
        add('blow.wav', .68, 1.12, .018, .30)
        add('impactMetal_light_'+idx+'.ogg', .13, 1.3, .025, .25)
    elif key == 'axe_impact':
        add('blow.wav', .75, .78, duration=.40)
        add('chop.ogg', .38, .90, .015, .30)
        add('impactWood_heavy_'+idx+'.ogg', .22, .85, .025, .32)
    elif key == 'arrow_release':
        add('bow.wav', .72, 1.25, duration=.28)
        add('impactWood_light_'+idx+'.ogg', .20, 1.4, .045, .16)
    elif key == 'fire_burst':
        add('fire.wav', .85, 1.05, duration=.65, offset=.12+variant*.13)
        add('impactSoft_heavy_'+idx+'.ogg', .22, .75, duration=.28)
    elif key == 'water_pulse':
        add('water_splash-'+['01','03','06'][variant]+'.flac', .82, 1.08, duration=.57)
        add('water_splash-05.flac', .18, .8, .045, .20)
    elif key == 'lightning_crack':
        # Original irregular electric discharge; no repeated tonal laser sweep.
        noise = band(rng.normal(size=len(t)), 1200, 9500)
        envelope = np.exp(-t*36)
        for delay, level in [(.028,.55),(.064,.32),(.103,.16)]:
            envelope += level*np.exp(-np.maximum(0,t-delay)*100)*(t>=delay)
        y += noise*envelope*.32
        add('impactMetal_medium_'+idx+'.ogg', .20, 1.45, duration=.22)
        y += np.sin(2*np.pi*100*t)*np.exp(-t*24)*.12
    elif key == 'holy_heal':
        add('heal.wav', .65, 1.15, duration=.80)
        add('glass_001.ogg', .12, .9, .04, .34)
    elif key == 'link_activate':
        add('magic.ogg', .42, 1.2, duration=.55)
        add('confirmation_001.ogg', .18, .92, .025, .22)
    elif key == 'unit_pickup':
        add('cloth1.ogg', .3, 1.5, duration=.10)
        add('pluck_001.ogg', .24, 1.15, duration=.11)
    elif key == 'unit_place':
        add('drop_001.ogg', .46, .95, duration=.14)
        add('bookPlace1.ogg', .18, 1.2, duration=.13)
    elif key == 'ui_confirm':
        add('click_003.ogg', .45, .92, duration=.13)
        add('pluck_002.ogg', .13, 1.05, .01, .12)
    elif key == 'ui_cancel':
        add('back_001.ogg', .40, 1.0, duration=.15)
        add('cloth2.ogg', .12, 1.3, duration=.12)
    y = band(y, 65, 8500 if key not in ['lightning_crack','sword_slash'] else 10500)
    # Dry central transient with a very low, short reflection, not a long wash.
    delay = int(.029*RATE)
    if key not in ['unit_pickup','unit_place','ui_confirm','ui_cancel']:
        y[delay:] += y[:-delay].copy()*.06
    attack = int(.0015*RATE)
    tail = min(int(.06*RATE),len(y)//3)
    y[:attack] *= np.linspace(0,1,attack)
    y[-tail:] *= np.linspace(1,0,tail)**2
    peak = .52 if key in ['axe_impact','lightning_crack','sword_slash'] else .44
    if key in ['ui_confirm','ui_cancel','unit_pickup','unit_place']: peak=.30
    if key in ['holy_heal','link_activate']: peak=.35
    y *= peak/max(.001,abs(y).max())
    path = OUT / f'{key}_{variant+1}.wav'
    sf.write(path,y,RATE,subtype='PCM_16')
    rows.append(dict(key=key,variant=variant+1,path=str(path.relative_to(ROOT)).replace('\\','/'),
        duration=len(y)/RATE,peak=float(abs(y).max()),rms=float(np.sqrt(np.mean(y*y))),
        layers=layers,sha256=hashlib.sha256(path.read_bytes()).hexdigest()))
    return y

for key in LENGTHS:
    for variant in range(3):
        samples = render(key,variant)
        if variant==0:
            reel.extend([samples,np.zeros(int(.4*RATE))])
    lines=['[gd_resource type="AudioStreamRandomizer" format=3]']
    for i in range(1,4):
        lines.append(f'[ext_resource type="AudioStream" path="res://assets/audio/sfx_v3/{key}_{i}.wav" id="{i}"]')
    lines+=['[resource]','random_pitch = 1.012','random_volume_offset_db = 0.4','streams_count = 3']
    for i in range(3): lines += [f'stream_{i}/stream = ExtResource("{i+1}")',f'stream_{i}/weight = 1.0']
    (OUT/f'{key}.tres').write_text('\n'.join(lines)+'\n',encoding='utf-8')
manifest=dict(date='2026-10-22',sample_rate=RATE,channels=1,source_sha256=used,outputs=rows,
    method='Foley layers, original electric discharge, EQ, micro-variation, short tails, peak headroom; no hard saturation')
(ROOT/'docs/audio_sfx_v3_manifest.json').write_text(json.dumps(manifest,indent=2)+'\n',encoding='utf-8')
sf.write(ROOT/'docs/previews/sfx-v3-preview.wav',np.concatenate(reel),RATE,subtype='PCM_16')
print(f'Built {len(rows)} clips, {sum(p.stat().st_size for p in OUT.glob("*.wav"))} bytes')
