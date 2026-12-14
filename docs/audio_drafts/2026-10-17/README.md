# Glassbound March — Audio draft 01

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
