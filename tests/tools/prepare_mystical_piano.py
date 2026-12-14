import sys,subprocess
from pathlib import Path
sys.path.insert(0,str(Path('.godot/audio_dsp').resolve()))
import imageio_ffmpeg
subprocess.run([imageio_ffmpeg.get_ffmpeg_exe(),'-y','-i','docs/audio_sources/piano/mystical_original.wav','-t','95','-c:a','libvorbis','-q:a','5','assets/audio/piano/mystical_piano.ogg'],check=True)
