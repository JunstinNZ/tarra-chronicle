# Combat feedback — 2026-10-20

The impact presentation uses a brief contact transient, distinct weapon/element character, local card reaction and a clear numerical payoff. This is an implementation direction for Tarra Chronicle, not a claim to reproduce another game's internal audio pipeline.

## Research and source rights

- Supergiant's official Hades update notes describe separate sound revisions for the third Guan Yu strike and large slow blasts, plus weapon-specific and boss sounds: https://www.supergiantgames.com/blog/hades-updates/ . This supports giving different attack types distinct feedback; it does not document our exact layering recipe.
- Kenney Impact Sounds: https://kenney.nl/assets/impact-sounds (CC0). Contact body, metal, wood, soft, glass and bell samples.
- Kenney RPG Audio: https://kenney.nl/assets/rpg-audio (CC0). Knife slice and chop samples.
- Barlow Condensed: https://github.com/google/fonts/tree/main/ofl/barlowcondensed . Black Italic is used for numeric hit/recovery text; OFL copy at assets/fonts/licenses/BarlowCondensed-OFL.txt.
- Godot's hard limiter prevents audio peaks crossing a ceiling: https://docs.godotengine.org/en/stable/classes/class_audioeffecthardlimiter.html . Master ceiling is -1dB with zero pre-gain.

Runtime audio license copies are assets/audio/combat_v2/Kenney-Impact-CC0.txt and Kenney-RPG-CC0.txt. Source details/hashes and output recipes are in audio_combat_v2_manifest.json. Only 21 derived clips enter the runtime library; the selected original recordings and build recipe stay outside the asset browser/export under docs/ and tests/.

## Editing

- Numeric typeface/outline/size: scenes/effects/combat_effect.tscn > DamageNumber and assets/ui/themes/damage_font.tres. Status notices keep body_font.tres.
- Pop/rise and contact shapes: CombatEffect exported fields in scripts/effects/combat_effect.gd. Weapon style comes from the actual attack's sound key, not random damage tiers.
- Local recoil/flash: UnitView > Hit Feedback. Visuals returns to its exact origin; definition/grid state is never displaced. rounded_portrait.gdshader exposes hit_flash.
- Per-type audio variants: assets/audio/combat_v2/<sound_key>.tres. Edit the three streams and small random pitch/volume range. Battle > Audio > Effects retains the twelve editable players and existing event keys; seven combat/recovery streams are replaced.
- Multi-target duplicate limiting: Audio.effect_cooldown. Per-player polyphony remains 3. Master peak limiting is in assets/audio/battle_bus_layout.tres; project audio/buses/default_bus_layout points there.
- Rebuild edited audio offline with Python + NumPy + SoundFile from the workspace root: tests/tools/build_combat_audio.py. Uses retained CC0 source recordings, deterministic seed 913 and 70Hz low-frequency rolloff. Output is short mono PCM, with entry/tail fades and headroom.

Audition docs/previews/combat-impact-samples.wav in this order: Sword, Axe, Bow, Fire, Water, Lightning, Holy. This montage is a file audition, not captured gameplay audio. Actual output/mute was separately exercised by the audio regressions on the desktop device. Phone speakers/headphones, final mix preference and Android playback remain human/device checks.

## 2026-10-20: Stronger contact silhouettes

Sword impacts now draw a swept curved blade with layered bright edge instead of only a straight diamond. Axe adds a thick cross strike, eight-tip impact body, expanding shock ring and six flying shards. Fire has an orange burst body and smaller pale core; Water adds radial splashes to its arcs. A separate contact_flash_time (default 0.07s) controls the brief local core; contact_scale (default 1.25) exposes the silhouette size in the Inspector. No hit-stop or combat-rule changes were added. Existing per-type sound events and damage-number timing remain aligned with the same _hurt event. This is our original procedural treatment, not a verified reconstruction of Terra Battle's frame timings.

Actual OpenGL previews: docs/previews/impact-weapons-ko.png and impact-magic-ko.png. Android device readability and the user's preference still need hands-on review.

Local UnitView hit_recoil_pixels now defaults to 6px (previously 4px), still returning to the exact visual origin without changing grid positions. Final tests after this change: .godot/impact_v3_hit_feedback_test.log, impact_v3_combat_sequence_test.log and impact_v3_content_test.log all pass.
