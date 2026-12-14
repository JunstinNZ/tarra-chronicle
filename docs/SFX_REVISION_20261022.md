# SFX revision - 2026-10-22

## Active library

All twelve existing battle sound families now reference assets/audio/sfx_v3:36 mono44.1kHz PCM source clips (three variants each), total1,406,610 bytes before engine import. Old combat_v2/sfx recordings remain historical/unassigned; no changes to BGM, gameplay damage/healing or saved volume.

| Family | Design |
| --- | --- |
| Sword | Knife draw/slice, short weapon impact, restrained metallic edge |
| Axe | Lower weapon impact with wood/chop body |
| Arrow | Crossbow release excerpt and small wood impact |
| Fire | Torch whoosh recording with soft low impact |
| Water | Three distinct water-splash takes and small secondary splash |
| Lightning | Original irregular broadband discharge plus metallic transient and low body |
| Heal | Harp-like recovery excerpt with a quiet glass detail |
| Link activation | Short magic swell and subtle confirmation accent |
| Pickup | Soft cloth and small pluck |
| Place | Soft drop/book contact |
| Confirm | Dry click with a quiet pluck |
| Cancel | Back cue with cloth texture |

The editorial goal is distinct material/element identity without loud cartoon beeps or long overlapping tails. This is authored sound design, not proof of listener preference. Short EQ-treated layers replace the old common noisy impact recipe; no hard saturation. Three authored variants plus small1.2% runtime pitch/0.4dB gain randomization reduce repetition. All are non-looping,0.14–0.90s, with faded boundaries and0.30–0.52 source peaks. Existing90ms per-family request guard, three-voice limit and Master limiter remain. Pickup/place/healing/link players are quieter than weapon impacts. Timing contracts and combat speed are untouched.

## Sources and rebuild

Official pages/licenses were checked before downloading. New sources: spookymodem Torch Fire Spell/Crossbow Shot/Weapon Blow (CC BY3.0); Kenney Interface Sounds, JaggedStone Magic Spell SFX, Julie Damsgaard/Spring Spring recovery, ezwa water splashes (CC0). Existing Kenney RPG/Impact CC0 foley is selectively reused in new layers. These are not rips from commercial games. See assets/audio/sfx_v3/LICENSE.txt for full URLs/attribution/adaptations; included by the Android export filter and credited in Pause Help.

tests/tools/build_sfx_v3.py rebuilds all36 files and editable Randomizer Resources. Selected raw takes are preserved under docs/audio_sources/sfx_v3, excluded from exports. Source/output hashes, per-take layer gains/pitches/offsets and basic signal metrics: docs/audio_sfx_v3_manifest.json. No new software installation or network runtime dependency.

docs/previews/sfx-v3-preview.wav is a dry listening reel, one variant per family in table order separated by0.4s. It omits the player's per-family dB trim, global SFX volume and BGM, so it is not a recording of the final game mix.

## Validation

audio_assets_test/audio_routing_test/music_transition_test/content_test all PASS with0 diagnostics: .godot/validation/checks-20261022-144810-962/results.json. Tests validate all12 replacement assignments, three variants per family, non-looping playback, actual drag/hit requests, repeat guard and pause/UI behavior.

Actual OpenGL/audio run of audio_assets_test passes: .godot/validation/sfx3-output/assets.log. Each of12 families is independently played after stopping other players and clearing capture; every family produces nonzero, unclipped Master samples. SFX mute also verified against actual output. Only exact known Windows certificate-store diagnostic during import/render. Isolated APPDATA/LOCALAPPDATA; no real save modified. No Android export/device listening or human preference acceptance is claimed.
