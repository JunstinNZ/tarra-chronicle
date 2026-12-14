# Tactical battle music - 2026-10-22

## Current selection

Ordinary battles (including training) use **Chasing Daylight**, and boss waves use **Signal to Noise**, both by Scott Buckley under CC BY 4.0. This supersedes the temporary silent-battle decision. Scene streams remain editable in the shared battle scene; BattleAudio.battle_music_enabled can disable both. Title/camp/story music, SFX, saved volume and combat rules are unchanged.

The intended fit is a time-limited movement/pincer strategy RPG: room for planning, a restrained pulse for movement, and uncluttered space for impact sounds. Music should support a long encounter without constant trailer-style climaxes. Selection is an editorial judgement based on the author's instrumentation/mood descriptions and the game's requirements, not a claim of human listening acceptance.

## Candidate comparison

| Candidate | Official description / assessment | Decision |
| --- | --- | --- |
| [Chasing Daylight](https://www.scottbuckley.com.au/library/chasing-daylight/) | Contemplative piano, strings and synth; a journey-like mood matches the illustrated fantasy board and planning | Ordinary encounters |
| [Signal to Noise](https://www.scottbuckley.com.au/library/signal-to-noise/) | Piano and cello over warm synths and ominous low strings; darker but still hopeful, a related palette | Boss encounters |
| [Permafrost](https://www.scottbuckley.com.au/library/permafrost/) | Meditative ambient strings/synth/violin; assessed as too passive for the primary combat loop | Not selected |
| [Incantation](https://www.scottbuckley.com.au/library/incantation/) | Eerie vocals and dark ambient horror; assessed as a poor match for the game's warm stylized cast | Not selected |
| [Heartfelt Battle](https://opengameart.org/content/heartfelt-battle-loopable-fantasy-stringspianohorn) | CC0 fantasy battle loop, explicitly inspired by Kingdom Hearts themes; less suitable for establishing this game's own tone | Not selected |
| [Pursuit](https://opengameart.org/content/pursuit) | Tense chase/battle solo piano; already an earlier project candidate, not chosen to restore the rejected direction | Not selected |

Source pages checked 2026-10-22. These are original library recordings, not soundtrack rips. The author's official license allows commercial game use with attribution. Pause Help includes attribution in every locale as proper-name English credits; LICENSE.txt is included in Android export filters. Video publication should carry attribution in its description too.

## Integration and processing

- Full musical sections retained; only near-silent edge padding trimmed. A four-second periodic tail/head overlap makes the end reconnect to the beginning.
- Target -22 LUFS / -3 dBTP before the overlap; final decoded peaks/boundary differences and file hashes are in audio_tactical_manifest.json. Target is not a claim of final measured integrated LUFS.
- Stereo 44.1 kHz compressed Ogg, import repeat enabled. Original downloads/intermediate WAVs stay in ignored .godot/audio_candidates, outside shipped content. Rebuild with tests/tools/build_tactical_music.py using the existing local DSP dependencies and official source downloads.
- Existing MusicDirector fades out 0.65 s then in 0.9 s. Same-stream requests preserve position between ordinary waves; boss selection depends on authored boss definitions.
- Playback is independent of combat speed. One persistent player; local scene Music node is the editable stream holder and never doubles playback.
- Existing saved Music slider and mute remain authoritative. No reset of player settings and no real save writes during verification.

Validation results and device/listening limitations are recorded in the latest PROJECT_HANDOFF.md entry.
