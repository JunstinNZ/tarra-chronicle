"""Prepare licensed battle recordings; sources stay outside the asset browser."""
import hashlib
import json
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / '.godot/audio_dsp'))
import imageio_ffmpeg
import numpy as np
import soundfile as sf

FFMPEG = imageio_ffmpeg.get_ffmpeg_exe()
SOURCE = ROOT / '.godot/audio_candidates'
OUTPUT = ROOT / 'assets/audio/tactical'
OUTPUT.mkdir(parents=True, exist_ok=True)
records = []
for key, title, url in [
    ('chasing_daylight', 'Chasing Daylight', 'https://www.scottbuckley.com.au/library/wp-content/uploads/2021/03/sb_chasingdaylight.mp3'),
    ('signal_to_noise', 'Signal to Noise', 'https://www.scottbuckley.com.au/library/wp-content/uploads/2020/04/sb_signaltonoise.mp3'),
]:
    source = SOURCE / (key + '.mp3')
    normalized = SOURCE / (key + '_normalized.wav')
    subprocess.run([FFMPEG, '-y', '-v', 'error', '-i', str(source), '-af',
                    'loudnorm=I=-22:TP=-3:LRA=11', '-ar', '44100', '-ac', '2',
                    '-c:a', 'pcm_f32le', str(normalized)], check=True)
    x, rate = sf.read(normalized, dtype='float32', always_2d=True)
    # Keep all musical sections, removing only near-silent edge padding.
    active = np.flatnonzero(np.max(np.abs(x), axis=1) > 0.001)
    begin = max(0, int(active[0]) - int(rate * .1))
    end = min(len(x), int(active[-1]) + int(rate * .3))
    x = x[begin:end]
    overlap = rate * 4
    # Periodic equal-power overlap: the middle joins the tail/head seam,
    # and the resulting last sample continues directly into x[overlap].
    phase = np.linspace(0, np.pi / 2, overlap, dtype=np.float32)[:, None]
    seam = x[-overlap:] * np.cos(phase) + x[:overlap] * np.sin(phase)
    loop = np.concatenate((x[overlap:-overlap], seam))
    peak = float(np.max(np.abs(loop)))
    if peak > .707: loop *= .707 / peak
    destination = OUTPUT / (key + '.ogg')
    intermediate = SOURCE / (key + '_loop.wav')
    sf.write(intermediate, loop, rate, subtype='PCM_16')
    subprocess.run([FFMPEG, '-y', '-v', 'error', '-i', str(intermediate),
                    '-c:a', 'libvorbis', '-q:a', '4', str(destination)], check=True)
    decoded, _ = sf.read(destination, dtype='float32', always_2d=True)
    records.append(dict(title=title, author='Scott Buckley', source=url,
        source_sha256=hashlib.sha256(source.read_bytes()).hexdigest(),
        output=str(destination.relative_to(ROOT)).replace('\\', '/'),
        output_sha256=hashlib.sha256(destination.read_bytes()).hexdigest(),
        seconds=len(decoded)/rate, bytes=destination.stat().st_size,
        peak=float(np.max(np.abs(decoded))),
        boundary_delta=float(np.max(np.abs(decoded[-1]-decoded[0]))),
        edit='-22 LUFS loudnorm target, -3 dBTP ceiling, edge silence trim, 4 s periodic equal-power overlap, Vorbis stereo 44.1 kHz',
        license='https://creativecommons.org/licenses/by/4.0/'))
(ROOT / 'docs/audio_tactical_manifest.json').write_text(json.dumps(records, indent=2)+'\n', encoding='utf-8')
print(json.dumps(records, indent=2))
