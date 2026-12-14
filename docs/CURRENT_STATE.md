# Current State — 2026-10-16

## 2026-10-17: Recessed movement gauge with left seconds dial

Applied the user's annotated screenshot: the time bar now shares the unit HP groove shader with a dark recessed capsule track and lit lower lip. A separate circular recessed dial on its left contains the remaining seconds. Existing MoveTimer and TimerText paths are preserved; new editable TimerGroove/TimerDial ColorRects use scene-local ShaderMaterials. No countdown or move-budget logic changed.

The number uses ceiling whole seconds (6 -> 5 -> ... -> 0) while the fill remains continuous. Busy resolution shows an ellipsis with an empty spent bar; finished state shows 0/empty; a fresh move shows full budget. Existing final-1.5-second warning tint is kept. Status row stays immediately above the battlefield, with turn/wave left. Gauge width adapts to narrow screens; pause/speed buttons and the v3 native-touch fix are preserved.

Validation: timer_gauge_test (new), mobile_cards_test, layout_reload_test, content_test, localization_test and mobile_touch_test passed (6 suites). Geometry covers 720x1280, 720x1560, 900x1280 and 480x800; tests cover left dial alignment, groove enclosure, live fractional fill, busy/finished state and non-overlap. A Korean graphical stage view was inspected at docs/previews/stage-1.png. No physical phone validation claimed.

Built builds/TarraChronicle-gauge-v4.apk (0.1.3/code 4), same com.krjus.tarrachronicle package. Signature and ZIP integrity passed, and verified output replaced root Tarra Chronicle.apk. Source transfer ZIPs are still older. No gameplay, growth, saves, timing budget or audio changes.


## 2026-10-17: Native Android speed touch and direct drag response

The user confirmed the installed Android game played but the speed button stayed at 1x and dragged units felt behind the finger. PauseMenu now accepts native InputEventScreenTouch on the SpeedButton logical rect, without depending on emulated mouse GUI behavior. Button/keyboard and touch share a toggle with 180ms duplicate-request protection, so a synthetic second press cannot immediately reverse the switch. Modal pause/details guards remain.

Held cards default to Direct Drag Tracking: follow_pointer applies their constrained position immediately at input time, without another interpolation/process-frame delay. The older exponential follow mode remains Inspector-selectable. Displaced allies/ordinary movement stay eased. Input.use_accumulated_input is disabled only during active drag and restored on release, cancel/inspection, restart, Undo and scene exit. Battle input ignores touch-emulated mouse events while normal GUI mouse emulation remains available. Within-cell pointer changes update only the held view instead of resyncing every unit.

wait_for_battle reads current battle_speed each frame using monotonic elapsed time and skips paused intervals, allowing an already-running wait to speed up immediately. Non-drag movement interpolation uses combat speed during busy resolution; manual drag swaps remain at normal speed. Six-second movement, global time scale, BGM pitch, grid traversal, blocking, grab offset and hold inspection are preserved.

Validation: mobile_touch_test (new), drag_test (27), inspection_test (23), range_preview_test, pause_log_test, target_pulse_test, content_test, mobile_cards_test, unit_reload_test and advanced_ai_test passed (10 suites). Native touch was injected through Viewport.push_input in logical viewport coordinates; both headless and graphical touch runs passed. Tests cover one toggle per tap, emulation suppression, immediate position updates, input-policy restoration, live speed changes and unchanged drag budget. This is simulated input/desktop validation, not proof of phone latency or frame rate. Tests using raw Input.parse_input_event were corrected because those positions are window pixels, not stretched viewport coordinates.

Built and v2/v3-signature verified builds/TarraChronicle-touch-v3.apk, version 0.1.2/code 3; root Tarra Chronicle.apk was replaced only after verification. ZIP integrity passed. Same package/signing identity permits an update without intentionally clearing saves. Existing project-transfer ZIPs are stale. Initial export used the isolated test profile lacking SDK settings; final export used normal local editor settings and succeeded. Actual phone touch/speed/latency remains for user verification.


## 2026-10-17: Installation failure traced to unsigned failed-export artifact

The user reported Android saying the app could not be installed. Checked both APKs: builds/TarraChronicle-debug.apk passed apksigner verification, but root Tarra Chronicle.apk (163367949 bytes, failed release-export artifact) DID NOT VERIFY, missing META-INF/MANIFEST.MF and valid signing. Its preset had also reverted to default com.example.$genname / empty version/name and unrestricted resource inclusion. No USB device was attached, so an actual phone install error code was not obtained.

Preserved the failed unsigned file under .godot/failed_exports/TarraChronicle-unsigned-20261017.apk.bad. Restored com.krjus.tarrachronicle, app name, exclusion filters, and incremented version to 0.1.1/code 2. Exported builds/TarraChronicle-test-v2.apk explicitly with --export-debug. Actual v2/v3 signature verification, ZIP integrity and inclusion of music/12 effects passed. Copied the verified APK over root Tarra Chronicle.apk only after verification, preventing reuse of the unsigned file. Min SDK 24 / target 36 and arm64-v8a remain; device installation/runtime compatibility is still unverified.

Added tests/tools/export_android_debug.ps1: requires GodotPath, JavaPath and ApkSignerJar, exports a uniquely timestamped debug APK and verifies its signature before reporting success. GUI exports must have Export With Debug checked unless an actual release key is configured. Reopen the project if an old editor instance still shows stale preset values. Do not silently reuse a partially generated APK after an export failure or delete installed user data as a workaround. Existing source ZIPs remain stale.


## 2026-10-17: Android APK export repaired

The user reported APK export failure. The imported project had no export_presets.cfg, and the first real export additionally identified missing ETC2/ASTC texture imports. Added a portable Android debug preset and rendering/textures/vram_compression/import_etc2_astc=true, reimported assets, and successfully exported builds/TarraChronicle-debug.apk.

Current preset: Android, signed debug APK, arm64-v8a, package com.krjus.tarrachronicle, version 0.1.0/code 1, standard template (no Gradle build), portrait project settings. The resulting APK reports min SDK 24, target SDK 36. Development docs/tests/transfer/addon folders and build outputs are excluded. No release key/password is stored in the preset; this PC's existing editor SDK/JDK/debug-key configuration is used. Other PCs still require matching Godot 4.7.2 templates and local Android/JDK setup.

Actual build validation: ZIP integrity passed, apksigner verification passed (v2/v3), aapt package/SDK/architecture checks passed, the new looping BGM and all 12 SFX imports were found inside the APK. Size 165227037 bytes. No export ERROR/WARNING lines in the final log. The existing Godot embedded-text-server/ICU informational notice is not device font validation. No phone installation, launch, touch, Korean font, performance or audio-on-device checks were performed. This is a debug/test artifact, not a Play Store release.

Updated tests/tools/create_transfer.ps1 to include export_presets.cfg in future source ZIPs. No source ZIP was rebuilt; previous ZIPs remain stale. Save/settings/gameplay were not changed.


## 2026-10-17: Audio draft installed for in-game trial

The user accepted trying audio draft 01 in the game. Production Battle/Audio/Music now uses assets/audio/bgm/glassbound_march.wav, the full 64-second loop, imported with forward looping. Old Ruins Oath remains on disk for rollback. The reference MP3 and listening-reel files are not runtime assets.

Copied the 12 one-shot WAVs into assets/audio/sfx. Real editable Audio/Effects AudioStreamPlayer nodes route to SFX with per-effect gain and max polyphony 3. Combat effects are pausable; ui_confirm/ui_cancel process during pause. A 90ms same-effect cooldown avoids excessive multi-target stacking and uses wall time independently of combat RNG. Music keeps its existing pause behavior and pitch/speed; saved sliders/settings remain active.

Connected real drag pickup/place, link activation, weapon basics, elemental damage skills, positive healing, ordinary enemies, elemental boss actions and static UI buttons. Basic/skill metadata selects weapon/element sounds; unspecified generic damage uses axe_impact as the default hit. HitSound also has a real fallback WAV, preserving the older scene/test entry point. No progression, targeting, damage, RNG or campaign entry settings were changed.

Validation: audio_assets_test (new), audio_routing_test, content_test, pause_log_test, drag_test, basic_attack_test (413 checks), link_one_test (412 checks) and advanced_ai_test passed (8 suites). Both audio-specific tests also passed with graphics/audio enabled: measured actual Master samples confirm the new music/effects output, volume attenuation and mute. Final editor load is clean. This is technical playback verification, not assistant listening/aesthetic validation; direct audio input remains unavailable. No full 33-suite run or Android device test is claimed.

Editing: scenes/battle/battle.tscn > Audio/Music > Stream; Audio/Effects > named player > Stream / Volume dB / Max Polyphony; Audio script > Effect Cooldown. Original synthesis source, analysis limits and listening previews remain in docs/audio_drafts/2026-10-17. Existing project transfer ZIPs predate this installation.


Approved unit details now uses a full-body sanctuary illustration area, ivory/gold right-hand runtime stats/EXP/skill list and a fixed lower selection explanation. Stats, skills and locked slots are tappable; English/Korean changes preserve selection. Top and footer close controls work above battle buttons. See ui/unit_details_implementation.md for editable sources and six targeted regression results; the earlier image-only proposal is implemented.

Current chips use ivory faces for allies and dark faces for enemies. Live HP bars sit in separate recessed capsule tracks, with dark inner wells and brighter lower lips; green allied/red enemy fills are retained. Team face/edge colors and gauge padding/well/lip are Inspector-editable. This supersedes the earlier all-dark chip default.

Latest unit presentation: portrait cutouts now sit on translucent slate chip faces with a thin lower lip, directional rim/sheen and offset contact shadow. Editable nodes are Visuals/ChipBase, ChipEdge and ChipSurface in the shared unit scene; controls are under Thin Chip Surface. This supersedes earlier flat transparent-cutout styling. Character source images and full-body cut-ins remain unchanged.

Latest character art supersedes the older expansion-art paragraph below: all six allies, seven ordinary enemies and five bosses use new assets/art/characters_v2 PNGs, created with the user's two Pinterest collections as observed style references. Full Body and editable Portrait AtlasTexture crops now use the new images. Old images and existing stage backgrounds remain. See art/character_redesign/README.md, its manifest.json and the latest PROJECT_HANDOFF entry for actual validation and previews.

Stages 001-005 are authored: 23 waves, six heroes, seven ordinary enemy types, five bosses, 26 managed skills and five backgrounds. One reusable scenes/battle/battle.tscn remains. Target 30 is future scope; there are no empty playable stages 6-30.

ProgressionRules calculates stats from immutable UnitDefinition bases/growth. Systems/CampaignProgress saves version-1 unit XP and cleared stage keys in user://campaign_progress_v1.json. Kill/wave EXP persists after defeat as the user chose. Rewards are deduplicated within an encounter and commit an Undo boundary; retry permits grinding. Cap 30, link 2 learned at level 4. Living units gain only max-HP growth; defeated units are not revived. A general duplicate-owned-unit roster, recruitment and equipment are not implemented.

All six heroes equip new role-specific full-line slot-2 skills, still gated by two Linkers on that Attacker side. Lightning is library-ready without a seventh deployed ally. Sword/Fire: vertical; Axe/Water: horizontal; Bow/Lightning/Holy: cross. Origins use the assigned Attacker, power uses caster stats, damage power 1.35 and Holy healing 1.6. Slot 3 remains None. Existing basic/affinity/ownership/Holy-overlap rules are preserved.

Ordinary AI scores real damage/finishing hits, healer priority/healing, pincer risk and spacing within limited reachable moves. BossRules implements flame/meteor, poison/ring, tidal knockback, lightning lanes/cross and eclipse/gravity patterns. Bosses hit advertised cells before moving. Poison duration is finite, pushes stop at collisions/bounds, summons have unique IDs/population caps and cannot act during the summoning phase.

Installed 22 original built-in image_gen assets: 18 transparent full-body illustrations plus four new landscapes. Stage 1 retains the approved alpine scene. Portrait uses editable AtlasTexture crops; Full Body supplies hero/boss cut-ins. Role marks, near-cell borderless cards, smooth drag/no trail, real-unit pulses, six-second movement, continuous-wave allied positions, pause/1x/2x and audio routing remain. Prompts/provenance: docs/art/expansion/manifest.json. The Fandom category fetch was robots-blocked; user screenshots and public character-art references informed original designs, not copied game characters.

Player Battle Log and CopyLog are removed; internal developer diagnostics remain. Pause tabs are Options (0) and Help (1). English/Korean covers the new content and guidance. The saved scene starts stage 1/wave 1 instead of the earlier temporary boss test; Inspector Stage Number / Start Wave remain, with Test Party Level for isolated no-reward testing. Victory offers Next Stage through stage 5.

Validation: all 29 regression suites passed in the final full run, followed by content/localization/mobile-card reruns after final Help additions and graphical audio output validation. Final editor import and stage 1-5/boss/full-body/roster previews were checked. Successful final logs contain no project script errors/warnings; the existing environment certificate-store startup message remains. Results: docs/expansion_validation_results.json.

Controlled real-pincer benchmarks (3 seeds, neutral affinities, fixed valid links, no enemy turns) measured boss defeat at 6 / 5 / 6 / 6-7 / 7-8 pincers for party levels 2/4/6/8/10. Expected authored clear levels: 3/6/7/9/11, excluding summons/retries. This offense-budget benchmark is not a completed human playthrough or proof of perfect difficulty. Human balance feedback and Android/exported-APK validation remain necessary. See docs/FIVE_STAGE_GUIDE.md and docs/campaign_balance_results.json for exact rules and limits.

[Five-stage Guide](FIVE_STAGE_GUIDE.md) is the current authoring/content reference. Historical implementation notes remain in PROJECT_HANDOFF.md.
