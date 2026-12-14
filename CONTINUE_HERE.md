# Continue Here — Tarra Chronicle

## 2026-10-23: Android drag-latency investigation and late input flush

User reports phone drag visibly trails finger while PC mouse feels attached. Inspection confirms existing direct_drag_tracking=true, input-event immediate view positioning, per-drag accumulation disabled and no intentional interpolation on the held card. Actual Android latency/FPS not reproduced or measured. Attempted adb inventory was unavailable (Cannot mkdir \.android); no device accessed and no phone settings changed.

Small mitigation: BattleController connects frame_pre_draw to flush buffered input ONLY during an active native touch drag, while unpaused/not busy/not inspecting. This consumes events enqueued after normal input handling before rendering, using existing grid traversal and direct follow; no prediction, movement skipping, time-limit change, forced refresh rate or frame-pacing override. Signal disconnected on exit. Official API basis: https://docs.godotengine.org/en/stable/classes/class_input.html#class-input-method-flush-buffered-events . Device/display latency or low mobile FPS can remain; this is NOT a demonstrated phone fix/performance improvement.

mobile_touch_test now exercises actual ScreenTouch/ScreenDrag routing and second-finger rejection before a process tick, plus accumulation restoration. Its previous same-cell fixture used a board-edge ally and could legitimately clamp positive motion; replaced with isolated open central tile, retaining all original direct-follow assertions. mobile_touch/drag/inspection/content PASS,0 diagnostics: .godot/validation/checks-20261023-105152-536/results.json. No real saves touched; no APK/device test. A rebuilt/reinstalled Android package is needed to judge the mitigation.

## 2026-10-22: Remove baked Korean title subtitle

The user requested no subtitle because the raster Korean could not follow language changes. Built-in image_gen edited approved title art to remove the subtitle/divider area; active asset is now party_title_v2.png for BOTH project boot splash and title scene. English TARRA CHRONICLE remains. Prior v1 retained as historical source; manifest updated with source/hash/edit instructions. No subtitle overlay or translation logic added.

title_art_test/content_test PASS .godot/validation/checks-20261022-171645-567/results.json. Actual OpenGL KO title capture refreshed/inspected at docs/previews/title-party-ko.png; no Korean raster subtitle. Render/import only exact known Windows certificate diagnostic. No Android rebuild/device test. Prior baked-Korean-subtitle limitation is superseded.

## 2026-10-22: Approved six-hero title illustration applied

Current: approved1024x1536 ensemble illustration copied unmodified to assets/art/title_20261022/party_title_v1.png and assigned to the shared title screen AND project boot splash. Engine default logo replaced with the custom art; Android preset allows the custom engine splash (disable_godot_boot_splash=false), not a return to the default logo. Title artwork fades in0.65s without an added loading wait. Dark backdrop, aspect-preserving full illustration, bottom3-row touch menu (80px buttons, primary full width, secondary2 columns) keep all six faces and raster title readable. Existing title paths/signals/NewGame confirmation/Continue gating/localized menu/music unchanged. Proper-name title and approved Korean subtitle are baked in the image; subtitle is not localized. Source/provenance/hash: docs/art/title_20261022_manifest.json.

Final title_art_test/campaign_menu_save_test/piano_music_test/content_test PASS,0 diagnostics: .godot/validation/checks-20261022-170742-145/results.json. Title layout tests5 locales x3 extents x fresh/saved state; bounds, touch height, label widths and no overlap. Initial test compile issue and Shade anchor warning were fixed before final run. Actual OpenGL KO capture inspected: docs/previews/title-party-ko.png; title-render/render.log reports0 failures and only exact known Windows root-certificate diagnostic. Isolated saves. No Android re-export/device startup verification; installed APK needs rebuilding. Earlier logo-disabled setting is superseded by a custom boot image, not the default Godot logo.

## 2026-10-22: Hide engine startup logo

project.godot now disables application boot_splash/show_image and uses a dark teal startup background. Android export preset enables splash_screen/disable_godot_boot_splash. The existing title scene remains the main scene. content_test PASS .godot/validation/checks-20261022-165709-549/results.json. Configuration change only: no Android APK rebuilt/device startup observed; an already installed APK requires re-export/reinstall. Android OS-managed launch screen/icon is separate from the Godot engine splash.

## 2026-10-22: Shared eight-enemy additional-summon ceiling

All three extra-summoning paths (royal/group, legacy single definition, EncounterDirector actions) now cap the total living enemy population at8 INCLUDING bosses, preserving any lower authored cap. Seven alive permits only one birth; eight or more permits none; dead enemies no longer count in the legacy path. Slime King authored cap is8. Inspection reports the effective cap/global rule in five languages. Existing wave-start authored formations of up to12 remain unchanged: this request is interpreted as extra summoning, not reducing initial wave rosters. No unit removal, saved progression, rewards, summon timing or immediate newborn actions changed.

New summon_limit_test reproduced12 assertion failures before the fix. All three paths now pass partial-group, repeated-call, dead-unit slot and pre-existing over-cap checks. summon_limit/kings/encounter_actions/expansion/content PASS: .godot/validation/checks-20261022-164159-552/results.json (5 suites,0 diagnostics). Headless combat evidence only; no Android or human balance claim. Tests isolated from real saves.

## 2026-10-22: Complete battle SFX replacement

Current: all12 existing effect families (weapons, elements, heal, link, pickup/place, confirm/cancel) use assets/audio/sfx_v3 with3 variants each /36 clips,1.41MB source audio. Licensed foley and original electric synthesis, differentiated short tails/EQ/headroom, reduced movement/healing/link levels. Existing event/routing/cooldown/polyphony/pause semantics retained. BGM/user volume/gameplay unchanged. Full design/source/license/rebuild notes: docs/SFX_REVISION_20261022.md; hashes/layers in docs/audio_sfx_v3_manifest.json. New CC BY3.0 and CC0 notices bundled and shown in Pause Help. Previous combat_v2/sfx assets retained unassigned, not active sounds.

Four suites PASS (audio_assets/audio_routing/music_transition/content): .godot/validation/checks-20261022-144810-962/results.json,0 diagnostics. Actual OpenGL audio test independently captures nonzero/unclipped output from each of12 families and verifies mute: .godot/validation/sfx3-output/assets.log. Only exact known Windows certificate diagnostic during import/render. Isolated saves; no Android build/device or human-quality acceptance claim. Dry preview reel: docs/previews/sfx-v3-preview.wav (does not include game gain trims/BGM). Rebuild: tests/tools/build_sfx_v3.py; selected original takes retained in docs/audio_sources/sfx_v3 for transfer/rebuild.

## 2026-10-22: Tactical battle BGM enabled with licensed recordings

Current: ordinary/training battles use Scott Buckley's Chasing Daylight (266.92 s); boss waves use Signal to Noise (344.16 s), CC BY 4.0. This supersedes the temporary no-battle-BGM decision. Selected after comparing six library candidates' official instrumentation/mood descriptions against planning, short movement windows and impact readability; not a human listening verdict. See docs/BATTLE_MUSIC.md for comparison, official sources and limitations.

Two compressed stereo Oggs total8,846,281 bytes. -22 LUFS preprocessing target, trimmed near-silent padding and4-second periodic overlap; manifest records source/output hashes, decoded peaks and boundary differences. No clipping in decoded samples. Not a claim of final measured LUFS or a subjective seamless-loop listening test. Originals/intermediates stay in ignored .godot/audio_candidates. Reproducible tests/tools/build_tactical_music.py; native soundfile Vorbis encoding initially failed, replaced with successful ffmpeg encoding. No additional installation.

BattleAudio enabled by default; editable normal/boss streams in shared battle scene. Persistent MusicDirector keeps0.65s fade-out/0.9s fade-in, no same-track restart between waves, fixed music pitch at3x combat. SFX/title/story/camp and user volume/save values unchanged. Pause Help now shows attribution and adaptations; export filter includes tactical/LICENSE.txt. Author requires promotional video description attribution. No publication/upload performed.

Validation: audio_assets_test/audio_routing_test/music_transition_test/piano_music_test/content_test PASS,0 diagnostics: .godot/validation/checks-20261022-133804-436/results.json. Initial import repeat defaults caused two assertion failures; both Ogg imports now loop=true and final rerun passes. Real OpenGL/audio routing capture verifies nonzero Master samples, volume attenuation and mute; real transition test passes: .godot/validation/music-output/{routing,transition}.log. Import/render only exact known Windows root-certificate diagnostic. All runs use isolated APPDATA/LOCALAPPDATA, no real saves touched. No Android APK/device test and no human musical-preference acceptance claim.

## 2026-10-22: Cleric Link1 includes the central Attacker

Cross Mend (role_holy_1) now sets include_attacker=true: heals the assigned central Attacker AND up/down/left/right adjacent living allies. Link2 conversion applies the same center-inclusive range to3-tick recovery. Existing radius/power/cap, basic recovery, enemy exclusion/no revival, offensive magic and other skills remain unchanged. Shared range preview, healing VFX and localized inspection description already derive the inclusion field; no separate hardcoded UI range added. Permanent skill/save keys preserved.

Before edit, expanded role_links_test reproduced3 center-healing failures. After: actual central-Attacker instant healing and Link2 regeneration, target filtering, pincer_basic_recovery/range_preview/link_magic_vfx/content PASS .godot/validation/checks-20261022-131846-526/results.json (5 suites,0 diagnostics). This is headless combat/target/preview evidence, not a new rendered/Android check. docs/ALLY_LINK_SKILLS.md updated; older center-excluded descriptions are superseded.


## 2026-10-22: Compact gold label above timer

Live battle gold is now plain right-aligned text directly above the time gauge: Gold : 504 / 골드 : 504, with no G suffix, background, border or underline (StyleBoxEmpty). Existing reward popup and enemy +G gains are unchanged. Boss warning width reserves the gold column to avoid text overlap; full warning remains in its tooltip. All five locale strings regenerated.

battle_rewards_test/pause_layout_test/content_test PASS .godot/validation/checks-20261022-131255-621/results.json, including compact format/no panel and timer alignment across5 locales/3 portrait sizes. Actual OpenGL captures refreshed/inspected (docs/previews/battle-gold-gain-ko.png); render test passed with only exact known Windows root-certificate diagnostic. No Android build/device check or balance/save change.


## 2026-10-22: Live battle gold, clear reward popup and wave announcements

Current: shared BattleRewards scene shows saved gold below stage title, immediate real reward updates, gold-colored +N G at authored enemy deaths, and a1.8s fading Stage N/Wave M announcement on every ordinary wave spawn. Announcement is nonblocking and unscaled by combat speed; pause freezes it. Tutorials retain existing lesson UI. Victory in gold-economy mode opens a localized Stage N cleared! popup with enemy/wave/clear/first-clear breakdown, this-run sum and wallet. Go to Camp -> existing stage story -> camp. Existing central action/message hides while modal is open. Defeat/tut/legacy no-gold mode never shows a gold victory popup.

CampaignProgress now keeps a transient per-encounter display ledger. Actual reward formulas, dedup, summons exclusion, first-clear flags, retained defeat gold and permanent save schema are unchanged. No payout occurs when opening/refreshing UI. Restart resets run ledger/modal but retains wallet. Gold text uses existing combat-effect infrastructure; menus remain above overlay. Five languages and3 virtual portrait extents verified. Details: docs/BATTLE_REWARDS_UI.md. Actual OpenGL fixtures inspected: docs/previews/battle-wave-intro-ko.png, battle-gold-gain-ko.png, battle-gold-summary-ko.png; synthetic one-kill fixture, not a full naturally played stage economy measurement.

Seven applicable suites PASS .godot/validation/checks-20261022-120432-932/results.json. Final expanded real next-wave refresh / actual popup-button-to-story assertions plus content PASS checks-20261022-120621-676/results.json. Actual render test passed; import/render only known Windows root-certificate diagnostic. Includes wallet/save equality, dedup/summons, first/replay clear breakdown, retry/defeat, pause/fade, all-language label bounds and no payment on refresh. Real saves isolated. No Android/APK or human timing/performance claim.


## 2026-10-22: Victory action names its camp destination

Campaign victory HUD now says Go to Camp / 거점으로 이동 in all five supported locales, including final stage. The existing click still opens the cleared stage story and returns to camp after reading; it never directly departs for the next stage. Non-story Inspector/debug progression retains Next Stage and its direct same-scene transition. Pause Growth help no longer directs players to Next Stage or promises obsolete combat XP; it uses the existing translated gold/training guidance. No reward/save/scene-routing change.

Before editing, victory_camp_button_test reproduced10 label failures. After: first/final-stage labels across five locales, actual HUD signal -> correct story -> camp, expansion/debug progression, pause layout, localization and content PASS .godot/validation/checks-20261022-115217-626/results.json. Real OpenGL fixture captured/inspected at docs/previews/victory-camp-button-ko.png, and that rendered test also passed. Import/render logs only exact known Windows root-certificate diagnostic. Real saves isolated; no APK or device test.


## 2026-10-22: Tutorial buttons, complete Link3 roster and soft ultimate presentation

Current: tutorial Retry/Next are matching72px buttons with24px text, padding and complete disabled/normal borders; panel measures content and reserves board space. Reproduced150 failures before fix; five-language/three-aspect/first-final/completed-incomplete checks and real KO render pass. See docs/previews/tutorial-buttons-ko.png.

All six allies now have Link3. New Lucian fire/Garr water full cardinal crosses; Kain full-height strip width3; Lena full-width strip width3; Erin keeps full cross; Walter changes to all-living-party heal including caster/Attackers and distant off-axis allies, no revival/enemy heal. Cleric Link2 still converts link recovery to3 ticks; basic heal stays instant. Old permanent skill keys and saved gold/XP/ownership preserved. Added Mage Link3 slots start locked and use existing3-fragment shop transactions. Now12 purchasable skills /36 fragments. Updated five-language names/help/range-width text. docs/ALLY_LINK_SKILLS.md is current reference.

Linked third slots now present softened large overlays (silver sword/amber axe/gold arrows/fire/water/green recovery). Five original transparent built-in image_gen assets copied into assets/art/effects/ultimate_20261022; old fire reused. Exact prompts/paths/hashes: docs/art/ultimate_20261022_manifest.json. Coverage0.32,softness2.5,duration1.05/contact0.48, gentle drift/scale/fades; no abrupt zoom. Same kind once per resolution, all combat applications retained. Link1/2/enemies never trigger it. Speed/pause/reset supported. Real six-kind OpenGL previews under docs/previews/ultimate-*-soft.png inspected.

Final12 applicable suites PASS .godot/validation/checks-20261022-102026-496/results.json; only known Windows root-certificate diagnostic during import/render. No APK/device/human balance claim. Earlier full-completion runs/8–17h estimates used10 skills/30 fragments and old ranges, now HISTORICAL: current36-fragment completion/time is not re-simulated. Simulator now derives required fragment count from content. Current minimum level1 fragment cost8,100G; no price/reward/stat tuning. Detailed rules, validation and limitations: docs/ALLY_LINK_SKILLS.md.


## 2026-10-22: Full completion/farming playtime experiment

Two fresh isolated gold-economy bot runs completed all five stages AND all30 fragments (10 purchasable skills across six allies). Level priority seed1000:51 entries/2,148 turns,22 victories/29 defeats; first campaign clear entry41/turn1,574; final levels9,9,9,8,8,8. Fragment priority seed1001:49 entries/2,062 turns,19 victories/30 defeats; final levels9,8,8,8,8,8. Different seeds/policies are scenarios, not a controlled strategy comparison. Current escalating purchase prices and production rewards/AI/combat used, no runtime balance changes or real saves touched.

Assumed human time is approximately8–17h at1x,6.5–15h at2x,6–14h at3x, based on explicit planning/drag/menu/story and omitted-presentation allowances. This is NOT measured Android/human duration or a confidence interval. Greedy bot lacks healing optimization; repeated defeats flag human pacing review, not proven difficulty. Full methodology, accounting, raw JSON and reproducible commands: docs/COMPLETION_PLAYTIME.md. tests/tools/completion_simulation.gd adds repeat farming/purchasing; instant_battle.gd records production wait calls while bypassing sleeps. Both runs exited0 with only exact known root-certificate diagnostic. camp_economy_test/content_test PASS .godot/validation/checks-20261022-095114-770/results.json; editor import same known certificate limitation. No APK/device/human acceptance claim.

## 2026-10-22: Level/progress-scaled camp gold prices

Current: camp product cards now say Buy with Gold / 골드 구입 instead of100G/From120G. Training price uses selected ally level: base100+25*(level-1), still100XP per purchase. Fragment prices use BOTH selected ally level and owned fragments for that specific unit/skill: round upward to10G of base*(1+0.10*(level-1)+0.50*owned). Link2/3 base120/180; three pieces still required. No new skill levels or saved purchase counters. Existing wallet/XP/ownership/rewards untouched. Existing fixed-price economy simulations are now historical; later-stage pacing and human balance remain unverified.

Before editing, reproduced the old fixed price display in actual OpenGL with isolated level3 fixture and saved docs/previews/shop-pricing-before-ko.png and shop-training-before-ko.png. After: refreshed all5-language camp screenshots, camp-training-ko.png shows150G at level3, camp-fragments-ko.png shows150G for its first Link2 piece. Main card labels and confirmation charges inspected. Headless layout checks complement, not replace, this render evidence. No APK rebuild/Android device or native review claim.

CampShopDefinition/Resource adds editable training_cost_per_level, fragment_cost_per_level, fragment_cost_per_owned. CampaignEconomy centralizes current unit-level prices; UI and purchase derive from same saved inputs. Purchase re-reads wallet/state and rejects a stale confirmation price without writing/spending. The caller cannot override the actual charge with its quote. Tests cover level1-30 monotonic prices, per-unit independence, exact fragment140/200/260G at level2, insufficient funds/learned caps and stale training/fragment quote byte preservation. Existing camp/economy test now expects300G after100G initial training and600G in scaled pieces, rather than obsolete540G. No assertions weakened. Five locales registered and the actual scene plus offline scene helper both updated.

Validation: camp_economy_test/camp_layout_test/campaign_menu_save_test/content_test PASS checks-20261022-094139-191. Final expanded pricing assertions plus layout/content PASS checks-20261022-094331-299. Import/render logs only exact known Windows root-certificate diagnostic. Real saves isolated/untouched. Full formulas, Inspector properties and preview paths: CAMP_SCREEN.md. No combat or progression-threshold changes.

## 2026-10-21: Enclosed-row basics and Cleric participant recovery

Completed both pending user requests. Offensive allied pincer basics now hit EVERY living enemy in the established group's victims, once per Attacker, rather than only cardinal-adjacent enemies. Each enemy retains its existing damage calculation/power1, physical or magical channel and affinities. The existing PincerRules formation requires a continuous enemy row/column; empty cells/obstacles prevent forming it, and corner/large-footprint rules remain. Group identity is frozen for resolution: a first strike opening a gap does not cancel the second strike on survivors; dead targets and repeated footprint IDs are skipped. Off-line adjacent targets are not added to that pincer. Standalone enemy basic shapes/AI and link skill ranges are unchanged.

Walter/Cleric no longer deals basic damage. As either direct Attacker OR participating Linker, he immediately heals living allies one cardinal cell around HIS OWN position using MATKx1 with existing90%-110% variance and normal HP cap. No self-heal or revival; no basic outside a pincer participation. Other Linkers remain link-only. One Cleric basic per participating pincer, deduplicated within that context; separate pincers may each trigger recovery, consistent with existing repeated participation. Global damage still resolves before all recovery. Link1/3 stay centered on their assigned Attacker. Link2 converts LINK healing to regeneration only; the new basic remains instant. Even a dominated allied Cleric retains a healing basic (for his temporarily hostile side), not damage. Existing enemy healer definition overrides remain.

BasicAttackRules adds snapshot target filtering/footprint-cell helpers. BattleController passes pincer victims explicitly; the recovery phase considers all participants but executes only healers. Range previews now match established victims and local Cleric recovery, with a Linker still marked as Linker rather than Attacker; a lone offensive unit no longer implies a usable adjacent basic. The simulator's move scoring now uses enclosed victims and excludes Cleric offensive damage. Unit descriptions and both Help rule panels updated in all5 languages via the supplemental camp catalogs. No new skills, stats, costs, rewards or save fields.

Validation: pincer_basic_recovery_test/basic_attack_test/combat_sequence_test/role_links_test/range_preview_test/inspection_test/balance_test/content_test pass checks-20261021-172946-971. campaign_flow_test/camp_economy_test/extra_languages_test/campaign_balance_test/encounter_actions_test/status_marks_test/content_test pass checks-20261021-173129-091. Extended pincer test plus localization/content pass .godot/validation/checks-20261021-173340-309/results.json. Camp layout passes checks-20261021-173257-301. Updated obsolete offensive-Holy, fixed-adjacent-preview and old description-text assertions to the requested rules; physical-pair balance checks exclude the now non-damaging Cleric. Extended tests cover four victims horizontally/vertically, both attacker hits, off-line exclusion, gaps, first-hit death, deduplication, remote/local heal center, direct healer pincer and non-damaging dominated Cleric. An added test initially had a local-scope typo; corrected before final passing result. No warning suppression.

Actual five-language camp/details previews refreshed and Korean Cleric recovery description inspected. Import/render logs only known Windows certificate diagnostic. New gold-only heuristic seed1000 clears1-3 in36/36/37 actions without retry, loses4 after83 actions/two attempts; docs/simulation/pincer_recovery_economy_20261021.json. It does not explicitly farm cleared stages or optimize healing, and does not establish all5 economy balance. Earlier offensive-Holy/direct-XP reports are historical. All validation user dirs isolated; real saves untouched. No APK/device verification.

## 2026-10-21: Learned-only inspection and unobstructed camp cards

User requested four presentation changes. Inspection now omits unlearned/level-locked/None skill rows entirely, preserving authored slot indices when earlier rows are hidden. Direct selection and language refresh cannot expose a hidden skill description; shop fragments can still preview items before purchase. Buying enough fragments makes the learned skill appear normally. Added UnitDefinition.role_display_label: Holy CLASS is presented as Cleric / 성직자 (also localized in TC/ES/PT). Internal Holy role/element, icon filename, skills and keys stay unchanged. Walter's name is unchanged. Camp identity, inspection and role tooltip use the new class label; elemental Holy terminology stays separate.

Inspection identity shows side and class only, without footprint or weapon/element metadata, for both allies/enemies. Real KO/Poison condition text remains when present. Healthy status lines are hidden. Editable scene placeholders also updated. CampCard removed its dark rectangular metadata footer: small role mark at upper left, small outlined level at upper right, outlined ivory name at bottom, all directly over portrait art. Role mark gets a small offset silhouette shadow. Entire lower illustration is visible. The source scene and offline authoring helper are both updated; all card nodes remain editable and ignore pointer events so the original whole-card touch target works.

camp_economy_test/unit_details_layout_test/inspection_test/camp_layout_test/extra_languages_test/party_roles_test/content_test all PASS at .godot/validation/checks-20261021-170048-134/results.json. New assertions cover hidden-before/visible-after purchase, identity metadata removal, Cleric label, and retained slot3 identity when slot2 is level-locked; the former locked-preview assertion was explicitly replaced to match the user's requested behavior. Actual OpenGL five-language camp captures refreshed, plus camp-details-learned-ko.png and camp-details-cleric-ko.png inspected. Only known Windows certificate diagnostic. No combat/economy stat changes, player save reset, APK rebuild or device verification.

## 2026-10-21: Five editor warning causes corrected

User supplied editor warnings: CampaignEconomy.migrate local fragments shadowed fragments(), EncounterDirector.on_damage local intent shadowed intent(), CampAudio loop name shadowed Node.name, and two integer divisions in WaveSpawnRules. Renamed locals to migrated_fragments/cached_intent/bus_name. Replaced nonnegative step/ranks and step/2 with explicit floori(float(...)/...) preserving prior truncated formation indices. No warning suppression, gameplay/stat/economy/RNG/save changes.

camp_economy_test, wave_formations_test (7634 assertions), encounter_actions_test and content_test all PASS at .godot/validation/checks-20261021-164917-029/results.json. This checks migration/audio fixture, same-seed formation placement and encounter cancellation/action behavior. Isolated editor import performed as well; known Windows certificate diagnostic is environmental. Real user saves untouched. Previously accumulated editor debugger entries require clearing/restarting the run; do not describe retained old entries as new warnings. No APK rebuild.

## 2026-10-21: Approved camp mockup implemented with gold shop

User approved the generated camp concept and requested implementation as similar as possible. Added real editable scenes/flow/camp_screen.tscn and scenes/ui/camp_card.tscn: new painted campsite backdrop, dark teal/gold panels, ivory selected-character stats, six actual party portraits, large training/fragment shop cards and fixed departure/title footer. Actual upper-body crops reuse original heroes; no hero replacement. Original coin/compass SVGs and generated transparent book/crystal images are integrated. Artwork prompts/hashes/alpha/import limits: docs/art/camp_20261021_manifest.json. GPU-compressed/mipmapped imports: background2048 limit, shop icons256. Approved concept and actual OpenGL five-language screenshots are in docs/previews/camp-*.png. Preview fixture is320G/Lv3/stage1 clear, NOT a starting wallet.

Normal flow is Title New Game/Continue -> camp -> tutorial/selected stage -> story -> camp; final story also returns to camp. Default first uncleared stage and cleared-stage replays are available. Practice tutorial/save isolation remain. GameSession caches both camp and battle resources with the existing frame-polled loading overlay; Escape cannot pause a pending load. Camp uses shared language/audio options with battle-only controls hidden and the real inspection sheet. Six current party members are not a new owned-roster/equipment feature.

Implemented the user's earlier gold-only reward/shop direction as the screen's functional foundation. New campaigns start with0G, level1 and Link1. Authored kills/waves/clears grant GOLD, not party XP. Training buys100XP for100G for one selected ally. Unit/skill-specific fragments cost120G for Link2 and180G for Link3, three to learn; Mage None slot is not sold. All values/reward formulas are editable in data/campaigns/camp_shop.tres. Summons pay nothing. Retry kill farming is allowed; first-clear bonus and per-encounter duplicate payouts are guarded. Purchases confirm, re-read funds, cap learned skills, reject insufficient funds and commit atomically. Duplicate completed confirmation cannot charge again. Battle saves preserve fragment fields. Existing version1 XP/clears and already available skills are preserved by economy_version1 migration on camp entry. New Game warning includes gold/skills reset. Legacy XP-only developer/regression fixtures still work; do not confuse them with current Title-driven gold economy. Full scope/authoring/save details: CAMP_SCREEN.md.

Validation: final camp_layout_test/camp_economy_test/campaign_menu_save_test/loading_responsiveness_test/pause_layout_test/content_test PASS at .godot/validation/checks-20261021-164308-228/results.json. Camp layout checks all5 locales at720x1280,720x1560,960x1280, shop text bounds and both purchase dialogs. Actual Portuguese overflow was fixed by shorter natural product wording. Extra languages/role_links/combat_sequence pass checks-20261021-162613-766; story/pause/localization/content pass checks-20261021-163135-787. Unit details/mobile touch pass checks-20261021-163807-995. Inspection initially exposed two stale pre-role-growth assertions (Walter126HP/22MATK); updated to current130/24, all inspection checks pass along with loading/content at checks-20261021-163952-059. No warning/assertion suppression. Final editor import and graphical captures only show the known Windows root-certificate diagnostic. All validation saves isolated; real user save untouched by tests.

Economy pacing is NOT final: first gold-only legal-move/buyer simulation clears1-3 (39/32/70 actions, one retry at3), fails4 after101 actions/two attempts. Buyer prioritizes training, allows only one retry and does not explicitly farm already-cleared stages. This flags later spending/growth for further balance work, not a proven softlock. Old all5 direct-XP simulations do not validate this new progression mode. No claim of all5 gold-economy balance, APK rebuild, physical-device QA or native editorial review. Store/API/equipment/skill-strength upgrades are not implemented. Current code and screenshots are concrete and reviewable.

## 2026-10-21: User-requested difficulty increase implemented

The user completed the current campaign and found it easy. Raised ordinary HP10%/15%/20% for stages1/2/3-5, all boss HP20%, and both grown ATK/MATK10%/15%/20%. Added WaveDefinition.offense_multiplier (default1) applied only to authored arrivals; summoned units retain existing system stats/caps. Crowd HP factors now .95/.80/.70 instead of .80/.65/.55, and additional crowd guards act every3 instead of4 phases. Existing teacher schedules/telegraphs, themes, learned boss patterns, color hierarchy, XP/ally growth and real saves remain. Tutorial unchanged. Exact scopes/values: DIFFICULTY_TUNING.md and simulation/difficulty_tuning_20261021.json. No new combat rules or copied scenes.

Matched saved-growth simulation seeds1000-1002 clears all stages before and after; retry-bearing stages increase from1 to2. After action arrays46/65/24/26/46, 36/26/30/35/90 and36/25/34/29/41 (retry counts cumulative). Fixed recommended-level linked seed1000 clears2/3/5 and loses1/4; removing all links including healing/buffs loses all5. These are heuristic diagnostics, not human win rates or final pacing proof. Stronger stats can alter kill/AI timing and shorten some runs. Detailed before/after and linked/no-link JSON in docs/simulation/difficulty_*_20261021.json. Do not infer universal monotonic difficulty or hard-scripted link requirements.

Final difficulty_tuning_test/balance_test/campaign_balance_test/progression_test/wave_formations_test/content_test PASS at .godot/validation/checks-20261021-155112-258/results.json. Teaching/actions/roster/content also pass checks-20261021-154918-821. First run revealed expected old boss-budget failure (stage4 now11 optimized pincers); test now explicitly bounds5-12 for the user-approved increase, rather than old3-10. Stale Traditional Chinese font UID cache was refreshed by editor import; final checks have no unaccepted warnings/errors. All user dirs isolated. No real save resets, APK rebuild or device verification. Human difficulty review remains required.

## 2026-10-21: Traditional Chinese, Spanish and Brazilian Portuguese

Added zh_TW / 繁體中文, es / Español and pt_BR / Português (Brasil) beside existing en/ko. Title language cycling and the five-item Pause > Options selector apply immediately and persist in preferences.cfg. All three catalogs contain 482 translated entries, covering menus, names, combat/skill/boss descriptions, tutorial and story. English lookup strings, permanent content keys, progression saves and combat rules are unchanged. Historical unused catalog strings are retained for parity; they do not re-enable retired rules/music/log UI.

Bundled Google Fonts Noto Sans TC with OFL license as a shared font fallback; see LOCALIZATION.md. Added indexed translation source table and an offline builder that verifies source-key parity and exact ordered formatting tokens. New extra_languages_test verifies all catalogs/glyphs, five selectors, language persistence, inspection refresh and unchanged settled combat state/RNG. Final extra_languages_test, localization_test, campaign_menu_save_test, campaign_flow_test and content_test all pass: .godot/validation/checks-20261021-152357-388/results.json. Earlier loading_responsiveness_test also passed at checks-20261021-151716-787. An initial new-test fixture snapshotted before the first regular battle update; settling/freezing that fixture fixed the false state comparison without changing production behavior.

Actual OpenGL previews for all three locales: docs/previews/locale-{locale}-{title,options,details,story}.png. Entire authored story page set rendered with zero bottom-button overflows (tests/tools/preview_extra_languages.gd; .godot/validation/locale_preview.log). Screens inspected for wrapping and glyph coverage. All runs used isolated user directories; no real saves reset. No APK rebuilt or phone verification; native-speaker editorial review remains pending. Current language expansion covers existing catalog entries, not automatic translation of future content.

## 2026-10-21: Random arrivals and live-party surrounding formations

User requested wave arrivals from corners, left/right ranks and top/bottom, then specifically approved random placement around current ally positions. All23 numbered combat waves now enable the five Random Spawn Patterns flags (31), including bosses. Tutorial waves stay authored (0). New WaveSpawnRules picks a pattern/variant using battle RNG and computes near-corner, side-rank, split-top/bottom or live-party-centered surround preferences. Existing nearest-free allocator validates whole footprints and relocates ONLY incoming enemies. Preferred anchors leave outside room for pincers; blocked/occupied ideals fall back to nearest free cells. Ally continuity, enemy rosters/counts/levels/stats/rewards/timers, boss mechanics and teaching order are unchanged. Editable original Positions remain for mask0/manual authoring. See WAVE_FORMATIONS.md for flags, guarantees and limits. Recorder includes formation and actual arrival cells. GameSession warmup lists the new spawn script plus recent status/fire-effect dependencies. No new save fields or copied stage scenes.

Validation: wave_formations_test passes7634 assertions, testing23 waves x5 forced patterns x3 party layouts including crowds/2x2 bosses, no ally movement, no missing/overlapping/outside/blocked footprints, actual live-party dependence, variety across40 seeds and full equal-seed repeatability. Latest evidence .godot/validation/checks-20261021-144517-634/results.json. start_wave_test/progression_test/enemy_roster_test/content_test pass at checks-20261021-144006-269; stage_teaching_test/encounter_actions_test/loading_responsiveness_test/campaign_flow_test/content_test plus initial formation test pass at checks-20261021-144303-309. Controlled boss budget and stage1 reference tests pass at checks-20261021-144420-014; boss fixture now explicitly places the boss at its controlled reference coordinate, rather than measuring random distance as damage balance. No assertions weakened.

Actual OpenGL formation-{corners,left,right,split,surround}.png inspected (actual stage3 wave3 controller, central party fixture). One saved-XP simulation seed1000 clears all five stages without retry: actions53/26/21/36/42, ending levels3/6/7/9/11, survivors2/6/6/6/6; docs/simulation/formations_progression_20261021.json. Stage1 attrition is higher than static arrivals, so do not claim beginner pacing/release balance finalized. Bot behavior is not human win rate. Fixed-level simulator now seeds before restart to include random initial formation/intents reproducibly; historical static baseline reports are not a current matched comparison. All validation dirs isolated; known Windows certificate diagnostic only. No real saves reset, APK build or phone verification.

## 2026-10-21: Role-aligned allied base stats and individual growth implemented

User approved changing ally stats and level growth together. Six ally Resources now explicitly author HP/ATK/DEF/MATK/MDEF and independent growth. Level1 rows: Kain145/28/32/6/20; Lena160/32/30/4/16; Erin120/26/20/8/20; Garr115/6/16/28/30; Lucian110/5/14/30/28; Walter130/8/20/24/32. Total base party HP stays780, shifted toward the front line. Physical units favor ATK/physical durability; mages favor MATK/MDEF and are physically fragile; Walter favors recovery/magic endurance. Exact role differences, growth rates, Inspector instructions, examples and balance caveats: ALLY_STAT_GROWTH.md.

UnitDefinition adds Individual Stat Growth plus four attack/defense-channel growth exports. All active allies enable it. Existing enemies retain false/default and shared Offense/Defense Growth. ProgressionRules keeps base-relative linear rounded recomputation, with independent channels when enabled, not compound growth. Keys/UIDs, XP thresholds/rewards/save version and actual earned XP/clears are preserved; existing saves automatically recompute at their earned levels. No enemy/stage/AI/damage formula or skill changes.

Actual before/after matched five-stage fixed-level simulation with seed1000 and levels1/3/6/7/9: before clear/clear/clear/defeat/clear at28/28/27/39/41 actions; after all clear at34/27/21/30/44, survivors4/6/6/5/5. Files simulation/role_stats_{before,after}_20261021.json. Stage1 no-level-up fixture loses two allies, so do not call beginner difficulty finalized. Saved-XP progression test run seed1000 clears all five without retry, actions29/27/21/30/29, ending levels3/6/7/9/11, survivors6/6/6/5/6, all five version1 save keys committed; role_stats_progression_20261021.json. This is one heuristic seed, not human win rates or a guarantee of release balance.

Validation: progression_test, balance_test, campaign_balance_test, role_links_test, enemy_roster_test and content_test pass at .godot/validation/checks-20261021-142827-144/results.json; role_growth_test, unit_reload_test and status_marks_test pass at checks-20261021-142939-798. New role test checks levels1/2/5/10/20/30, strong primary attack, defense identity, monotonic/noncompounding stats and unchanged enemies/Blue<Green<Red. Role stat table report simulation/role_growth_20261021.json. Actual Korean KainLv1/GarrLv10 inspection renders checked under docs/previews/role-stats-*.png. All validation user dirs isolated; known Windows root-certificate diagnostic only. No real saves reset, APK rebuild or device test.

## 2026-10-21: Colored cycling status marks implemented

User approved the marks, requested per-effect colors, and authorized integration with blinking rotation for simultaneous states. Copied the reviewed original SVG shapes to assets/ui/icons/status: physical ATK gold, magical ATK blue, recovery green, immunity teal, Burn red, Stun yellow, Fear orange, Domination pink-purple, Poison purple. Poison remains unused in current authored encounters; its mark displays only if an actual poison state exists. Colored concept sheet: docs/previews/status-marks-v2.png; source: docs/design/status_marks_v2.

Added real editable Visuals/StatusMarks Control to the shared unit scene, above the right end of the HP groove, inverse footprint scaling to keep boss mark size readable. status_marks.gd exports Mark Size20, Cycle Seconds1.1 and Minimum Opacity0.55. Different active conditions rotate through one slot at the dimmest pulse point; a single condition also pulses. Repeated pools/same-type bonuses share one mark, without merging gameplay effects. Changed state lists preserve the currently displayed mark where possible; removed/expired/dead conditions clear immediately. Animation uses UI seconds independent of battle speed for readability and inherits pause. Mark ignores input and has no square background. Old active-condition text on board is replaced by compact marks; incoming control warning text and encounter telegraphs remain. Inspection mechanics/text are unchanged.

StatusMarkRules reads existing model state without mutation. Pincer-local physical/magical boosts are derived from the already rolled activations for the current basics, cuts and links, on holders only; display map is cleared after each scope/restart/Undo and never enters models/saves. Regeneration marks require live remaining recovery pools, not merely a skill being equipped. No new combat states, rolls, durations, progression rules or save formats.

Validation: status_marks_test and localization_test pass at .godot/validation/checks-20261021-141510-433/results.json. Tests cover all nine distinct marks, type deduplication, unmutated state, actual cycle/sync stability, removal, pause, expiry/death, HP anchor and restart clearing. unit_reload_test, hit_feedback_test, combat_sequence_test and content_test pass at checks-20261021-141347-469; role_links_test and attacker_link_cuts_test pass at checks-20261021-141602-217. Actual OpenGL colored design and in-battle render inspected; docs/previews/status-marks-live.png and 3.4s status-marks-live.mp4 show synthetic simultaneous conditions on real battle nodes, not a recorded player fight. Generator preview_status_marks_live.gd -- --animate. No runtime shader/script diagnostic except known Windows root-certificate message. Isolated editor import also lacks Android SDK configuration in its own profile; real editor settings untouched. No APK rebuild/physical-device check, real player save reset or gameplay damage changes.

## 2026-10-21: Status mark concept sheet only

User requested seeing buff/debuff mark concepts. Created original editable white SVG silhouettes under docs/design/status_marks_v1 for physical/magical attack-up, regeneration, immunity, Burn, Stun, Fear, Domination and reserve Poison. Actual OpenGL design sheet docs/previews/status-marks-v1.png shows enlarged marks plus 24px placement above the right end of a unit HP bar, with subtle category separation and no square backing. Footer illustrates proposed 100%-55%-100% opacity pulse; no runtime blink/status UI is implemented. Generator tests/tools/preview_status_marks.gd loads original SVG data directly, separate from the battle. Fixed a preview-only TextureRect minimum-size ordering issue and inspected the corrected final render; known Windows certificate-store diagnostic only. No gameplay changes, tests/APK/device claim, player data modification or image-generation asset. Current proposal details in STATUS_MARK_PROPOSAL.md. Await user feedback before game integration.

## 2026-10-21: Readable weapon silhouettes replace abstract weapon trails

User found the prior crescents/streaks unclear and requested actual weapon shapes. Local weapon links now draw original code-authored SVG sword, double-headed axe and feathered arrow (assets/art/effects/weapons). Sword swings, axe chops, arrow translates outward; steel blades, gold/brown handles and dark separation remain readable on bright terrain. CombatEffect > Local Link Weapons exposes Sword Texture, Axe Texture, Arrow Texture, existing opacity0.85/size0.95. No longer preloads or draws Cethiel weapon animations; their resources/art/source records remain historical candidates. Magic assets unchanged. Same authored skill1/3 cells, no attacker-position effects, no added buff attacks, damage or wait. Status marks remain proposal-only.

Validation: link_weapon_vfx_test, combat_sequence_test, hit_feedback_test and content_test run through tests/run_checks.ps1; weapon test now checks actual distinct upright sword/axe and horizontal arrow textures rather than obsolete six-frame art. Existing all-six skill damage parity, attacker exclusion, speed and buff exclusion checks retained. Actual OpenGL stills and link-weapons-demo.mp4 regenerated with the new shapes; these are deterministic presentation samples, not a phone/human turn recording. Known certificate-store diagnostic is environmental. No APK/device test or player data changes.

## 2026-10-21: Sword, Axe and Bow linked area effects

Added licensed Cethiel Weapon Slash - Effect (Classic.zip, CC0) variants 1/2/5: sword rotating sweep, axe broad sweep with a small impact ripple, bow outward piercing streak. Six unmodified original PNG frames per variant, editable SpriteFrames under data/effects/{sword,axe,bow}_link.tres. CombatEffect exposes Local Link Weapons animation/opacity0.85/size0.95; Effects exposes Link Weapons Enabled/Duration0.55. Per-cell orientation and distance onset use visual math only. Existing slots1/3 use their actual authored vertical/horizontal/cross areas, excluding both attacker footprints. Slot2 attack-up modifiers produce no area strike. No new skills, extra damage, SFX or waits; existing local contact effects remain. Magic and deferred large-screen/BGM choices unchanged. Sources/hash/exported courtesy credit: docs/art/link_weapons_20261021_manifest.json and assets/art/effects/cethiel/SOURCE-CC0.txt.

Validation: link_weapon_vfx_test passes (six frames per weapon, attacker exclusion, speed, all six slots1/3 damage/activation parity, no strike for attack-up); .godot/validation/checks-20261021-133548-279/results.json. combat_sequence_test, hit_feedback_test, link_magic_vfx_test and content_test also checked via runner. Actual OpenGL stills and sequential silent preview generated by tests/tools/preview_link_weapons.gd -- --animate; docs/previews/link-{sword,axe,bow}.png and link-weapons-demo.mp4 are presentation samples, not a player recording. Known Windows root-certificate diagnostic only in runtime previews; isolated editor import also reports its own missing Android SDK path. No real editor/settings/save modifications, APK rebuild or phone verification.

While this work continued, user requested an inventory and proposed small blinking marks above HP-bar right ends. Actual statuses and mark proposals are documented in docs/STATUS_MARK_PROPOSAL.md. Includes separate physical/MATK bonuses, regeneration, control immunity, Burn, Stun, Fear, Domination; Poison code is dormant in current active enemy definitions. Attack bonuses are holder-only/current-pincer, not multi-turn buffs. Status UI is proposed only, NOT implemented or newly approved. No status semantics changed.

## 2026-10-21: Water, lightning and healing Link effects; no attack effect on attackers

User requested effects matching the accepted Fire01 family and then clarified that attack magic must not appear at attacker positions. Added Soluna Software Effect47 (blue water splash, 16 frames) and Effect95 (green recovery ring, 16 frames), both CC0 from explosion-effects-and-more. Lightning uses Calinou's CC0 lightning-animation eleven PNG frames (0-10), vertical rotation and runtime black-to-alpha shader. Source files are unchanged. Exact sources/layout/hashes: docs/art/link_magic_20261021_manifest.json and exported SOURCE-CC0.txt files. Other researched candidates stay only under .godot/validation; they are not active source assets.

All existing linked-attacker MAGIC_DAMAGE and HEAL activations now use CombatRules.linked_skill_cells for presentation; no changed skill loadout, target rules, rolls, totals or wait. Fire retains accepted width1.6/height0.95 and alpha handling. Water/lightning/heal use CombatEffect Local Link Magic: editable SpriteFrames resources under data/effects, Opacity0.75, Size0.95; Effects exposes Link Magic Enabled/Duration0.6 separately from Fire controls. Deterministic 0-48ms onset, shared textures, existing speed/pause/lifetime/clear handling. Attack visuals exclude occupied footprints of BOTH direct attackers, even if authored damage cells include them. Healing uses its unchanged authored area; it does not filter attackers out or add a new self-heal. Holy regeneration conversion still uses the existing recovery pools; no extra healing events. Large screen remains disabled/deferred, BGM remains disabled.

Validation: link_magic_vfx_test passes at .godot/validation/checks-20261021-120944-452/results.json: attack exclusion across Fire/Water/Lightning, unfiltered healing, frame counts, pause/3x speed, actual damage/heal parity with presentation enabled/disabled. fire_screen_test, combat_sequence_test, hit_feedback_test and content_test pass at checks-20261021-120846-309. Actual OpenGL water/lightning/heal stills and 3-second silent sequential sample rendered with preview_link_magic.gd -- --animate; docs/previews/link-magic-demo.mp4, link-{water,lightning,heal}.png. Healing preview uses cross1; attack examples use 3x3 with the central attacker cell excluded. These are deterministic presentation samples, not recorded player turns or an Android test. No final shader/script diagnostics except known Windows root-certificate message. Isolated editor import also lacks Android SDK paths in its isolated profile; real editor configuration not modified. No APK rebuilt, no real saves changed. Physical-device GPU/memory/performance remains untested.

## 2026-10-21: Independent local fire width

User requested wider fire without changing height. CombatEffect now exports Local Link Fire / Link Flame Width=1.6 (horizontal multiplier, range 0.5-2.0); height remains Link Flame Size=0.95. This widens the centered sheet quad by 60% without changing duration, alpha or combat. fire_screen_test passes: .godot/validation/checks-20261021-120118-722/results.json. Updated actual OpenGL still docs/previews/link-flames.png checked; earlier demo video retains the narrower version. Known certificate diagnostic only. No APK/device check.

## 2026-10-21: CC0 animated Fire01 replaces procedural Link 1 flames (current)

User approved trying an external fire animation. Replaced polygon tongues with Soluna Software's Fire01.png from https://opengameart.org/content/lots-of-game-effects (CC0). Original 1024x1024 RGBA sheet is unchanged; eight columns/four rows, 32 frames of 128x256. Source/license/hash: assets/art/effects/soluna/SOURCE-CC0.txt, included in Android export. This is licensed third-party art, not newly generated art.

CombatEffect exposes Local Link Fire texture, opacity=0.72 and size=0.95 cells. Existing Effects/Link Flame Duration=0.6 and enable remain. Each cell uses a deterministic 0-48ms onset offset without gameplay RNG. Local shader alpha_curve=0.45 improves faint wisps on bright backgrounds while retaining transparency, smooth fade-in/out, and original RGB. Texture sheet stays lossless without mipmaps to avoid cross-frame mip bleed; source is shared by effects. The attacker-centered clipped 3x3, damage, activation order and battle speed/pause/clear are unchanged. Large screen effect remains disabled/deferred; BGM remains off.

Validation: fire_screen_test, hit_feedback_test, combat_sequence_test and content_test all pass with no diagnostic failures: .godot/validation/checks-20261021-115836-377/results.json. Actual OpenGL preview regenerated and inspected: docs/previews/link-flames.png and link-flames-demo.mp4 (1.2-second silent deterministic local-field sample, not a human turn). Generator tests/tools/preview_link_flames.gd -- --animate. No shader errors; known root-certificate diagnostic remains environmental. Initial isolated editor import also reported missing Android build-tools in that isolated profile; this does not change the real configured editor SDK paths. No APK rebuilt/device performance checked, no real player data changed.

## 2026-10-21: Larger translucent local flames

User saw the local effect and requested larger, partly transparent flames. Increased peak tongue height from 27% to 49% of cell size (about 1.8x) and width from 7.5% to 10.5%. Outer alpha peaks at 0.48 and inner at 0.55, preserving visibility of terrain/units. Duration, field, damage and disabled large-screen candidate unchanged. fire_screen_test and hit_feedback_test pass: .godot/validation/checks-20261021-113544-191/results.json. Regenerated and checked actual OpenGL docs/previews/link-flames.png; no render/script errors other than the known environmental root-certificate diagnostic. No APK/device check.

## 2026-10-21: Local Fire Link 1 flames; large screen effect deferred

Supersedes the full-screen prototype below. User deferred that large effect as a future Link 3 candidate; no Link 3 gameplay or unlock rules implemented. FireScreenEffect defaults disabled and is disconnected from automatic link activation. Its artwork/scene/previews remain archived candidates.

Lucian's inherited Fire role_mage_1 now spawns small curved orange/yellow flame tongues in every board-clipped attacker-centered 3x3 cell, including empty cells. Remote linker position does not define the field. Each activation retains its own presentation and unchanged damage/targets/RNG/order. No extra screen-impact wait. Effects/Link Flames Enabled and Link Flame Duration (0.6 combat seconds) are editable; existing effect lifetime/speed/pause/clear handling is reused. Other elements, buffs and basics are unchanged. Battle/boss BGM remains disabled.

Validation: fire_screen_test passes at .godot/validation/checks-20261021-113331-319/results.json, covering default-deferred screen, explicit prototype speed/pause/reset, actual link damage parity with local flames enabled/disabled, nine cells including empty cells, attacker origin and corner clipping. combat_sequence_test, hit_feedback_test and content_test passed in checks-20261021-113313-514; that earlier run exposed a new flame polygon triangulation error, fixed by keeping curve controls on their respective sides of the tip and skipping zero-area endpoints. Final focused rerun and actual OpenGL preview are clean except the known environmental root-certificate diagnostic. Rendered standalone local-field sample: docs/previews/link-flames.png, generated by tests/tools/preview_link_flames.gd; this sample is not a recorded full player turn. No APK rebuilt or Android device check. Player data untouched.


## 2026-10-21: Fire link screen-impact prototype applied

User approved a first Fire-magic prototype: flames rush toward the viewer, briefly fill the screen, then clear for damage figures. Added the real editable FireScreenEffect scene instance to shared battle.tscn (CanvasLayer2, below pause/inspection; input ignored). Exported Enabled, Duration=0.85s, Contact Time=0.48s and Coverage=0.75. Only valid Fire MAGIC_DAMAGE link activations trigger it, including Lucian's inherited-element Arcane Field; ordinary Fire basics, Burn, buffs, water/healing and enemy attacks do not trigger this prototype. Large effect is gated once per player resolution (reset for direct pincer/tutorial wrapper), while every original activation/damage still resolves. First contact waits 0.48 combat seconds before unchanged damage/audio events. Other matching Fire links keep their local hits without replaying the large screen. Live battle speed scales the visual and wait; pause freezes it. Restart and Undo clear/reset it. Battle/boss BGM remains disabled.

Initial procedural-only renders looked like fog/radial spokes and were replaced, not shipped as the approved effect. Built-in image_gen produced a transparent painted Fire overlay, assets/art/effects/fire_engulf_v1.png (1024x1536, alpha0..254, 2.53MB source), with VRAM compression/mipmaps. Shader zooms/distorts the original artwork using explicit phase rather than TIME; final display preserves aspect, transparent gaps and no repeated whole-screen white strobe. Exact prompt/source/hash/import: docs/art/fire_screen_20261021_manifest.json. No source-image pixel editing. Previous data keys, combat formulas, rolls and ability loadouts unchanged.

Actual OpenGL stills and a 3-second silent deterministic screen preview were rendered and visually checked. docs/previews/fire-screen-demo.mp4 shows two effect cycles with representative real damage-number calls, not a recorded human turn or a balance simulation. Stills fire-screen-{12,36,56,80}.png. Generator tests/tools/preview_fire_screen.gd -- --animate; encoding via FFmpeg. Temporary frame PNGs removed after encoding; preview can be regenerated.

Validation via tests/run_checks.ps1: fire_screen_test, combat_sequence_test, hit_feedback_test and content_test pass with zero diagnostic failures. fire_screen_test exercises actual inherited Fire links, duplicate suppression, damage/activation parity against disabled presentation, non-Fire exclusion, speed, pause and restart. Final preview log .godot/fire_screen_final_preview.log has no shader/script errors; initial preview-tool indentation error was corrected. Known Windows certificate-store diagnostic is environmental. All validation user dirs isolated. No new APK was built or Android device GPU/performance measured; the previous debug APK does not include this feature until re-exported.


Current state: [docs/CURRENT_STATUS.md](docs/CURRENT_STATUS.md). Workflow: [docs/WORKFLOW.md](docs/WORKFLOW.md). Older dated sections are historical.

## 2026-10-21: Selective evidence-based workflow adopted

User asked to adopt useful pstack ideas after review, not to install an entire Cursor-specific plugin. Added docs/WORKFLOW.md and concise AGENTS.md rules: reproduce when practical, trace affected callers/shared Resources/saves, smallest coherent fix, behavior-oriented checks, comparable performance baselines and separate claims for headless/rendered/live-editor/audio/device surfaces. No external plugin installation, model routing, automatic delegation, mandatory design ceremonies or gameplay changes. docs/CURRENT_STATUS.md now distinguishes active decisions from the dated historical journal (battle/boss BGM remains off, Walter naming/poses, grouped cuts, Android debug export versus unverified phone/release work).

Added tests/run_checks.ps1 for Windows/PowerShell7. Selected scripts run with per-test isolated APPDATA/LOCALAPPDATA under .godot/validation, restored invoking environment, timeout, stdout/stderr logs and results.json. Nonzero exits, engine/script errors or warnings fail independently. Only the exact known Windows root-certificate diagnostic is recorded separately; it is not a broad warning suppression. Tests can be passed as a PowerShell array or comma-separated CLI value. The runner is not a graphical/audio/export/device acceptance substitute.

Validation: content_test, unit_reload_test and attacker_link_cuts_test pass via the runner, evidence .godot/validation/checks-20261021-105845-111/results.json. A temporary owned probe emitted an engine error and quit(0); runner correctly returned failure, evidence checks-20261021-105916-668/results.json. Probe source removed in finally. This negative run is intentional, not a remaining game defect. Final Windows guard was checked by rerunning content_test. No full regression sweep needed for docs/tooling-only changes, and no real player saves/settings touched. Physical/device/GUI testing was not performed by this workflow change.


## 2026-10-20: Android export setup repaired and actual debug APK verified

User supplied export errors for missing 4.7.2 Android templates, Java SDK and Android SDK platform-tools/build-tools. Installed matching official Godot templates in the user's Godot export_templates/4.7.2.stable directory, Temurin JDK 17 and Google platform/build tools under D:/Projects/.tools/android. Verified JDK SHA256; template range extraction checks version and ZIP CRC. Backed up the PC's editor_settings-4.7.tres before assigning only Java/Android SDK paths. No Android Studio/NDK/Gradle/AAB/release signing setup claimed. Full PC-local paths, official sources and reproducibility: docs/ANDROID_EXPORT_SETUP.md.

Actual Godot --export-debug Android succeeded (exit 0): builds/TarraChronicle-debug.apk, 263,557,868 bytes. apksigner v2/v3 signature verification and zipalign -c -P 16 4 passed. Package com.krjus.tarrachronicle, version 0.1.3/code4, minSDK24/target36, ARM64. Export log .godot/android_export_validation.log has no export/script errors; informational embedded ICU/text-server notice remains a physical Korean-rendering check. content_test passes in android_setup_content.log. Export preset default moved to builds/Tarra Chronicle.apk and builds/.gdignore added to keep output out of the asset browser.

This is the first verified Android DEBUG package in this work; previous no-APK statements are historical. No phone installation/device testing, Play Store upload or release readiness claim. Restart the user's editor before exporting so updated user settings load. Tool paths/templates are machine-local; copying the project alone does not install them on another computer. Real player saves/settings were not reset. Current gameplay, effects and disabled battle/boss BGM remain unchanged.


## 2026-10-20: Ordinary and boss BGM disabled at user request

User asked to remove combat/boss background music while preserving sound effects, and defer music selection. BattleAudio now exposes Battle Music Enabled=false by default and requests MusicDirector.play_track(null) on battle entry and every wave selection. A previous title/story track fades out normally on entering combat; ordinary waves, boss practice, boss waves and Undo cannot restart BGM. SFX players, triggers and volume remain unchanged. Title/story music and global fade support remain active. Candidate stream assignments/audio files are retained for later review but are not played in shipped battles. Removed the ordinary-track Music Credits UI block because that track is no longer used; source/license files remain with retained candidate assets.

Validation: music_transition_test verifies silent default ordinary/boss/undo after fading out previous music; audio_assets_test verifies default disabled and real SFX; content_test passes. Desktop audio_assets_test confirms actual effect output and SFX mute. Logs .godot/battle_no_bgm_*.log. The retained audio_routing_test explicitly opts into music to exercise optional volume routing; this is not the shipped default. Isolated user dirs; real settings/save files untouched. No Android export/device test.


## 2026-10-20: Ordinary battle solo piano from a different publisher

User disliked the earlier music sources and requested focusing ONLY on a calm piano ordinary battle theme. Replaced normal/tutorial battle assignment with In This Moment by Scott Buckley from the composer's official library, described there as intimate solo piano. Original downloaded 199.510s stereo 44.1kHz MP3 (7,984,316 bytes) is unmodified; import loop=true. This is a licensed existing composition, not agent-composed audio. Boss track, title/story tracks and 0.65s/0.9s persistent transitions remain unchanged. Earlier Mystical Piano and Pursuit are retained unassigned.

IMPORTANT: This track is CC-BY-4.0, not CC0. Exact required composer credit, source and license link are visible in Pause > Help (localized intro/description), and included as assets/audio/piano/ScottBuckley-CC-BY-4.0.txt via existing export txt filter. Attribution must accompany promotional video descriptions using it, per the author's guide. Sources: https://www.scottbuckley.com.au/library/in-this-moment/ and /library/using-this-music/ . Manifest has per-track license/hash/source, no false original-composition claim.

Validation: audio_assets_test, music_transition_test, content_test, localization_test and desktop audio_routing_test pass. Logs .godot/solo_piano_*; output_final authoritative. Existing test compared different piano phrases during initial fade and failed its volume-ratio assumption; now waits for fade completion and seeks the same phrase before real output comparisons. A test-only autoload identifier compile issue was corrected to root.get_node. No final script errors/warnings; certificate-store error remains environmental. No real saves/settings touched (isolated dirs); no Android export/device verification. Musical preference remains user review.


## 2026-10-20: Calm ordinary piano, dedicated boss music and persistent fades

Supersedes Pursuit as normal battle music. Ordinary/tutorial waves now use Indieteur's Mystical Piano, exactly 95s per the author's loop-cut instructions, compressed to Ogg. Boss-authored waves use Centurion_of_war's Final Stand phase 3.3 piano version (53.333s). Title/story retain Kistol's Forget Me Not. CC0 source pages/credits recorded in assets/audio/piano/SOURCES-CC0.txt; export includes it. Runtime source/hash manifest and detailed editing/limitations: docs/audio_piano_manifest.json and docs/PIANO_BGM.md. Original Mystical WAV stays outside asset browser/export; conversion uses FFmpeg, not the Windows soundfile Vorbis writer that crashed in an initial attempt. Final compressed stream duration/format verified.

New persistent MusicDirector autoload scene, with real Player and exported 0.65s fade-out / 0.9s fade-in, keeps music alive through scene changes/loading. Same track does not restart. Interrupted transitions choose latest requested track. Music volume/mute stays on Music bus independently of transition gain. Pause and 1x/2x/3x do not alter fades. Local title/battle Music nodes retain editable stream assignments but do not play duplicate audio. WaveController chooses boss by authored definitions, not remaining living boss, and Undo reselects restored wave music. Story requests calm music. No combat rule changes.

Validation: music_transition_test, piano_music_test, audio_assets_test, audio_routing_test, campaign_flow_test, content_test, battle_test and unit_reload_test pass, logs .godot/music_fades_*.log; final/transition_final runs authoritative. Actual desktop title/battle output and mute pass. Broader battle_test exposed an existing cleared-cache dictionary alias in UnitView.sync after board-cell-size reapplication; now reacquires the replaced runtime state, with battle/unit_reload rechecked. Existing certificate-store error remains environmental. All validation dirs isolated; actual saves/settings untouched. No Android export/device verification; musical taste and audible loop boundaries remain human checks.


## 2026-10-20: Piano title and battle BGM applied

User requested piano BGM. Title now uses Kistol's Forget Me Not looped Ogg (124.10s), battle uses Sudocolon's tense solo piano Pursuit MP3 (74.257s). Both author's source pages explicitly list CC0; source/attribution/license URLs retained in assets/audio/piano/SOURCES-CC0.txt, included by export filter. Original downloaded bytes unchanged, compressed assets total 3.93MB decimal. Godot imports loop at offset 0. No generated/original composition claim. Existing BGM files remain unassigned, SFX unchanged.

Title has a real Music AudioStreamPlayer and reads the same saved Music bus volume/mute before playing; battle retains existing Audio/volume routing. Tests headless avoid opening audio devices. See docs/PIANO_BGM.md and docs/audio_piano_manifest.json for source paths, hashes, editing and limitations.

audio_assets_test, audio_routing_test, campaign_menu_save_test, content_test and piano_music_test pass (0 failures), logs .godot/piano_*.log. Desktop actual Master output/mute tests also pass for title and battle routing. No script errors/warnings; existing Windows certificate-store error remains environmental. Initial standalone metadata script lacked soundfile on default sys.path; corrected by using retained .godot/audio_dsp dependency, with both recording durations verified. No actual player saves/settings touched (isolated validation user dirs). No Android package/device verification; artistic preference and loop-boundary listening remain human review.


## 2026-10-20: Grandfather healer renamed Walter / 발터

User approved Walter as the grandfather healer's display name. Updated ally Display Name, English stage story references, Korean name/story translation keys and values, story review docs, preview labels and test fixtures. Runtime old-name scan is clean. The permanent unit_key sera, data/units/allies/sera.tres, Resource UID, artwork basenames and saved XP keys are intentionally unchanged. Existing progress uses unit_key, not display name; no migration or save reset needed. Historical generation prompts/archives retain the former name for provenance; current art manifests include display_name Walter. Appearance, stats and dialogue content otherwise unchanged.

Validation: localization_test (live KO name 발터 / EN Walter), content_test, campaign_resume_test and combat_sequence_test all pass, zero failures, logs .godot/walter_*_test.log. Preview sheets refreshed via preview_party_integrated.gd. No script errors/warnings in final logs; existing Windows certificate-store error remains environmental. Isolated validation user dirs; no actual player saves/settings touched, no Android export.


## 2026-10-20: Sera stern grandfather expression integrated

User confirmed applying prior work and requested a less soft Sera: cranky, stubborn, old-fashioned grandfather. Built-in image_gen edited the existing active pose, replacing smile/soft eyes with sharply furrowed white eyebrows, narrowed skeptical eyes and firmly downturned mouth. Bald crown, white braided beard, elderly human identity, ivory/plum practical Holy costume, sun staff, blessing pose and proportions remain. New source is exec-ed44d5cc-5b08-435a-8cdc-731367e1fee0.png, copied to docs/art/pose_studies_20261020/sera-stern.png and the stable runtime assets/art/party_20261020/sera.png. Gentle prior active pose is retained as sera-kind-previous.png. Exact prompt sera-stern-prompt.txt and both art manifests updated with provenance/hash. Existing .import UID, GPU compression, mipmaps and portrait Rect2 retained. No game rules, story text or save data changed.

Actual OpenGL Sera inspection and battle board visually checked: stern expression reads in both full body and small tile, complete staff/feet fit. character_art_test, content_test and unit_details_layout_test pass, zero failures; logs .godot/sera_stern_*.log. True alpha verified (1024x1536 RGBA, alpha 0..254), no script errors/warnings. Existing Windows certificate-store error remains environmental. Isolated validation user dirs; no real saves/settings or Android export/device check. Grouped link summaries and all other active poses from the prior turn remain applied.


## 2026-10-20: Remaining four active poses and grouped link summaries

User requested lively poses for the remaining four protagonists and selected grouped skill labels instead of a single current-skill ribbon. Lena now carries her axe across her shoulders with an inviting challenge gesture; Garr casts a sweeping water ribbon while turning; grandfather Sera leans/steps into a blessing; wolf Lucian lunges forward with fire. All four built-in image_gen edits preserve practical costumes, species and identities. Active PNG paths/import UIDs stay stable under assets/art/party_20261020, with new editable portrait crops in ally Resources. All six now have active poses. Previous standing images remain under docs/art/party_base_previous_20261020; exact prompts/source paths/hashes are in docs/art/pose_studies_20261020/manifest.json and the practical manifest. No upgrade mechanics added; ornate versions remain future candidates.

AttackerLinkCuts groups repeated original skill names in first-occurrence order, omits repeated caster names and shows counts (e.g. Arcane Field ×3). Counts represent planned activations, not a new damage multiplier. Distinct groups paginate at most three per panel (exported Summary Rows 1..3); announce selects the page containing the active skill and marks it with an arrow. Owner heading displays page position only when needed. Manual show_skill_page remains available. Skill font remains 18 rather than shrinking to 9; removed large-list text-column widening. Portrait bounds changed from 340x500 to 220x440 so image and summary have separate columns. The actual combat activation list, order, damage and timing are unchanged. Same-name grouping is presentation-only, not merged combat resolution.

OpenGL board, all four inspection sheets and grouped-cut preview visually checked: all weapons/feet fit, cropped faces readable, summary/art separate. docs/previews/link-grouped-skills-ko.png is a synthetic repeated-skill presentation stress case, not a captured live 3-mage party. Other previews: preview-ko.png and party-details-{lena,guard,sera,lucian}.png. The unselected single-ribbon prototype was discarded.

Validation: attacker_link_cuts_test, attacker_cuts_bounds_test, character_art_test, content_test, combat_sequence_test and unit_details_layout_test all pass. Final summary tests verify duplicate counts, bounded pages, active page selection, >=18 font and unchanged activation array. Final bounds suite: 944 checks, zero failures, including nonoverlapping text/art at multiple viewport sizes and EN/KO. Logs .godot/party_four_*; final group/bounds/preview logs supersede intermediate layout. No final script errors/warnings; earlier space-indentation parse cause was fixed. Existing Windows certificate-store error remains environmental. All validation user dirs isolated; no real saves/settings touched, no Android export/device verification.


## 2026-10-20: Active Kain / Erin poses approved and integrated

User approved the lively pose direction and explicitly requested applying both completed studies. Kain's two-handed sword guard and Erin's drawn-bow pose now replace their base PNGs at stable assets/art/party_20261020 paths; existing .import texture UIDs/compression/mipmaps are preserved. Their editable square portrait Rect2 regions are now Kain (450,0,470,470), Erin (440,150,440,440). Board portraits, inspection and all full-body cut-ins share the same updated artwork. Other four allies retain their practical base art. Previous Kain/Erin standing versions are archived outside runtime under docs/art/party_base_previous_20261020. The manifest/source hashes/prompts and pose README reflect integration rather than pending approval. Future poses should vary by class/personality and keep this lively direction.

Actual board and both inspection sheets were rendered and visually checked: faces read at tile size; entire weapons and feet fit the inspection panel, including Erin's upper bow tip. No need to edit/resample the generated source PNGs. Combat stats, keys, saves and skill rules unchanged. Stronger impacts from the prior turn remain active; ornate variants remain future upgrade candidates without implemented upgrade rules.

Validation: character_art_test, content_test, unit_details_layout_test, attacker_link_cuts_test and mobile_cards_test all pass, 0 failures. Logs .godot/active_poses_*_test.log; import/details/board logs use the same prefix. No script errors/warnings; existing certificate-store error is environmental. Validation user directories isolated; no real save/settings changes, Android export or device validation. Previews docs/previews/preview-ko.png and party-details-{kain,erin}.png.


## 2026-10-20: Impact revision and two active-pose studies

User requested stronger contact feedback and more varied character poses. Applied procedural Sword curved slash/bright edge, Axe thick strike/shockwave/shards, Fire layered burst/core and Water radial splashes in scripts/effects/combat_effect.gd. Local card recoil defaults to 6px instead of 4px. Contact size/flash are exported, original audio events remain synchronized with damage, and damage/targeting/turn rules are untouched. No global hit-stop was added. OpenGL previews docs/previews/impact-weapons-ko.png and impact-magic-ko.png visually reviewed. See docs/COMBAT_FEEDBACK.md for editable properties.

Kain two-handed guard and Erin drawn-bow poses are completed review-only built-in image_gen edits under docs/art/pose_studies_20261020, exact prompts and source/hash manifest retained there. Both 1024x1536 RGBA outputs have actual alpha (0..254), and were visually inspected. Erin bowstring/arrow/hand connection is readable; her bow tip is near the top edge and would need more crop margin before runtime use. Do NOT assign them to runtime UnitDefinitions before the user's review; the approved six base portraits remain active. Future ornate upgrade candidates remain separate, with no upgrade system implemented.

Validation completed: hit_feedback_test, combat_sequence_test, content_test and range_preview_test pass with 0 failures, logs .godot/impact_v3b_*.log; hit feedback, combat sequence and content were rechecked after the final 6px recoil in .godot/impact_v3_*_test.log; OpenGL preview log impact_v3_preview_b.log has no script errors/warnings. Existing Windows certificate-store error remains environmental. All Godot user directories isolated under .godot/validation; no actual save/settings changes and no Android export/device validation.


## 2026-10-20: Approved six base illustrations integrated

The practical-costume six-character cast is now assigned to all six allied UnitDefinitions. Board portraits use editable square AtlasTexture crops; inspection, skill cut-ins and simultaneous Attacker cuts share the matching full-body texture under assets/art/party_20261020. Permanent keys (including guard for Garr), roles, stats, skills and saved progress are unchanged. Garr is an elf man, Sera a human grandfather and Lucian a silver-wolf beastfolk; existing runtime story wording was reviewed and needs no gender/species replacement.

User direction: practical costumes are the BASE appearance. Ornate variants in docs/art/hero_party_ornate_20261020 are preserved as FUTURE upgrade appearance candidates. No automatic art evolution, upgrade rules, unlock level or save schema has been implemented. Do not claim this future feature is complete. Exact mappings/crops/provenance are in docs/art/hero_party_practical_20261020_manifest.json.

Validation: character_art_test, content_test, mobile_cards_test, unit_details_layout_test, attacker_link_cuts_test, unit_reload_test and campaign_flow_test all pass (0 failures), logs .godot/party_integrated_*.log. Tests use isolated user directories; actual player saves/settings are untouched. OpenGL previews of the board, six inspection sheets and Attacker cuts were generated; board/crops, Sera inspection and paired Kain/Garr cuts visually checked. Previews: docs/previews/preview-ko.png, character-redesign-allies.png, party-details-*.png and party-attacker-cuts.png. Existing Windows certificate-store error is environmental. Android device rendering/export remains unverified; no APK/AAB built.


## 2026-10-20: Six protagonist cast illustrations — practical class costumes (current)

User approved the refined compact six-head drawing style and requested six protagonists: human man/woman, elf man/woman, a grandfather and a beastfolk, with roles assigned by us. Initial ornate cast was rejected because every character had an excessive cape/coat. Revised ALL SIX using built-in image_gen edits: Sword/Axe/Bow have compact practical fighting/ranger outfits; Water Mage has one simple teal coat, Holy grandfather a plain pilgrim robe/stole, wolf Fire Mage a short red field jacket. Faces, species and recognisable palettes were preserved. This practical-costume direction supersedes the initial universally ornate cast, while retaining the approved drawing/proportion treatment.

Current images (1024x1536 RGBA each, actual alpha verified) are assets/art/party_20261020/{kain,lena,erin,garr,sera,lucian}.png. Roles/visual identities: Kain human male Sword; Lena human female Axe; Erin female elf Bow; Garr male elf Water Mage; Elder Sera human grandfather Holy; Lucian male silver-wolf beastfolk Fire Mage. These map to the six existing names/roles and checked permanent keys (guard remains Garr's key). Existing runtime UnitDefinitions, stats, saved XP, portrait crops and story have NOT been reassigned; these are the completed cast-art proposal for review. Future integration must update portrait/full-body references and any gender/species wording (Sera/Garr/Lucian) consistently, preserving keys and saves.

Beastfolk research: official 2020 Pokémon popularity results rank Lucario second overall (102,259 votes); Lycanroc 24th. Used as historical canine-character appeal evidence, not a universal/current beastfolk ranking. Original silver-wolf design with gray/ivory fur, red clothing, wolf muzzle/paws/tail and fire role, avoiding a replica of existing character identity. Sources and concept memory: docs/art/HERO_PARTY_STYLE_20261020.md. Reference approved mage remains docs/previews/character-style-mage-refined-20261020.png.

Exact pre-generation prompts: docs/art/hero_party_20261020_prompts_1.json / _2.json and hero_party_practical_20261020_prompts_1.json / _2.json. Final source paths, dimensions, alpha and hashes: hero_party_practical_20261020_manifest.json. Initial ornate variants archived outside runtime export under docs/art/hero_party_ornate_20261020; their separate manifest was updated to those archived paths. New active proposal imports retain full resolution, use mipmaps and GPU compression (desktop/mobile variants); no duplicated ornate set remains under assets.

Final contact-sheet preview docs/previews/hero-party-20261020.png was rendered with tests/tools/preview_hero_party.gd in an isolated OpenGL SubViewport and visually checked: all six complete figures and names fit. Authoritative preview log: .godot/hero_party_preview_fixed.log (earlier TextureRect layout/source-image warnings were fixed in the tool). Final import log hero_party_import_final.log; content_test passes in hero_party_content_test.log. Existing Windows root-certificate error remains environment-only. No gameplay logic changes, real saves/settings or Android build/export. All validation user directories are isolated under .godot/validation.


## 2026-10-20: Compact ornate mage — latest proportion edit

Latest user direction: restore fine linework and ornaments to the compact 5-6-head mage, then reduce the oversized face/head and give the adult character a naturally fuller bust beneath the same closed ivory blouse. Two built-in image_gen edits retain the recognisable identity, pose, navy/ivory/gold palette and compact silhouette. Current approval image is docs/previews/character-style-mage-refined-20261020.png; ornament-only intermediate is character-style-mage-cute-ornate-20261020.png. Fine hair lines, gold embroidery, book/boot trim and carved staff are restored. Prompts/manifests: docs/art/character_style_cute_ornate_20261020_prompt.txt and character_style_refined_20261020*. Original/cute/simple alternatives are retained. No runtime illustration, unit definition or game logic changed; awaiting art-direction feedback. No gameplay tests required for docs-only sample output.


## 2026-10-20: Character style revised toward simpler, cuter proportions

Latest user art direction supersedes the first ornate mage sample: too many lines/details, and the tall approximately eight-head figure should become cuter and more compact. Generated a cleaner intermediate with plain trim, fewer folds/strands and a simplified staff, then a second edit with a visibly larger head, shorter limbs and approximately 5-6-head stylized proportions. Same mage identity, navy/ivory outfit, glasses, side braid and staff remain recognizable. Current approval image: docs/previews/character-style-mage-cute-20261020.png. Intermediate: character-style-mage-simple-20261020.png. Built-in image_gen; prompts/manifests under docs/art/character_style_*_20261020*. Earlier original remains for comparison. No runtime unit art or definitions replaced. Use the latest simple/cute direction when continuing after user approval; do not return to dense embroidery, scratchy linework or elongated fashion proportions. Concept-only output, no gameplay tests needed.


## 2026-10-20: New character style approval sample

User supplied six fantasy illustration screenshots and requested a new drawing in that direction. Generated one original adult female elf scholar-mage full-body sample using built-in image_gen, referencing five of the supplied images (tool limit five): clean ink contours, restrained cel colors, navy/ivory traveling outfit, glasses, staff and water accent. This is an approval sample; no allied definitions, runtime art or crop references were replaced. Output copied into docs/previews/character-style-mage-20261020.png (1024x1536 RGBA, real alpha). Exact prompt, inputs, source and hash: docs/art/character_style_20261020_manifest.json; readable prompt next to it. The generated result was shown inline and visually inspected. Await user art-direction feedback before producing/integrating a full cast. No gameplay tests needed for docs-only concept output.


## 2026-10-20: Continue is hidden for first-time players

TitleScreen previously kept Continue visible but disabled when no supported campaign save existed. It now hides that button entirely until GameSession.has_save() is true. New Game receives initial focus without a save; Continue receives focus with a save. A started campaign with zero cleared stages is still resumable, including an interrupted tutorial; zero clears does not mean no save. Existing progress is never deleted to change visibility. Hiding the VBox child removes its menu space automatically.

campaign_menu_save_test now exercises no-save hidden/focus and an existing zero-clear save visible/enabled before its prior reset/resume/practice tests. story_layout_test checks only visible menu controls. Both suites and content_test pass (.godot/continue_visibility_*_test.log). Tests isolate user directories; real player save/settings are untouched.


## 2026-10-20: Matching square speed/pause controls

Corrected the different top-right button footprints reported in the screenshot. PauseButton and SpeedButton now both use 72x72 design units, 28-unit text, the same pause theme/border/corner states, aligned tops and a 12-unit gap. Layout assigns the same explicit size on resize; 1x/2x/3x labels retain the square. pause_layout_test now checks both dimensions, alignment, gap and every speed across EN/KO/three portrait sizes. Mobile touch and content regressions also pass (.godot/header_buttons_*_test.log). No combat/input rule or real save change.


## 2026-10-20: Combat impact typography, local VFX and new foley-based audio

Implemented the user's requested damage-number, hit-effect and hit-sound refresh. DamageNumber now uses Barlow Condensed Black Italic through damage_font.tres (OFL license retained). Numbers have a faster overshoot/compress/settle, eased rise, darker outline and untinted shadow. Non-numeric Korean/English status notices explicitly keep the existing readable body font. Same-recipient number stacking and existing numeric lifetimes remain.

CombatEffect draws short weapon/element-specific contact effects: tapered Sword slash, heavy crossed Axe burst, narrow Bow impact, Fire shards, Water arcs, Lightning forks and Holy cross. Numeric healing gets gentler rising glints. _hurt supplies the actual attack's sound/style key and source-to-target direction. UnitView applies a 0.16-second local portrait flash/recoil with exact recovery to the original visual origin; gameplay grid positions are unchanged. Proportional intensity is presentation only, not a critical-hit mechanic or damage multiplier. Periodic Poison/Burn uses reduced feedback and no extra camera kick. Global board flash/shake is reduced in favor of the target-local hit. No hitstop/global time-scale changes were introduced; playback speed/pause still drive the effects.

Seven combat/recovery sound keys now use editable AudioStreamRandomizer resources in assets/audio/combat_v2: three variants each, 21 mono 44.1kHz short layered clips totaling 583,044 source-WAV bytes, with small pitch/volume variation and existing event cooldown/polyphony. These are edited derivatives of Kenney Impact Sounds and RPG Audio (CC0), not extracted game assets. Exact sources, layers, gains, seed and hashes: docs/audio_combat_v2_manifest.json. Selected originals: docs/audio_sources/combat_v2; reproducible offline recipe: tests/tools/build_combat_audio.py (NumPy + SoundFile; local work dependencies under .godot/audio_dsp). The original source/license links and design rationale are in docs/COMBAT_FEEDBACK.md. Old files remain available but are no longer the seven combat-player streams. Existing music, UI/drag sounds and slider save paths remain.

Fixed the configured bus-layout key to audio/buses/default_bus_layout so the actual editable layout loads at startup (the previous audio/default_bus_layout key was ignored, and script-side fallback had created buses). Its Master AudioEffectHardLimiter has a -1dB ceiling for overlapping effects; existing Music/SFX controls remain independent. Audio license text paths are included in the existing Android export include filter; no build/export was made.

Validation: final logs .godot/impact_final_*_test.log cover hit feedback, audio assets/routing, combat sequencing, unit reload, mobile cards, range/speed and content. Earlier applicable drag and pause suites: impact_drag_test.log (27 checks), impact_pause_log_test.log. Warning-as-error runtime audit: impact_warnings.log. New regression verifies exact damage, actual impact font/style, local recoil/flash recovery, pause freeze, stable grid coordinates, bounded sample lengths, three variants, Korean notice font and the real configured Master limiter. Real OpenGL/audio-device tests pass: impact_real_audio_assets_test.log (actual output and SFX mute) and impact_final_real_routing.log (actual BGM attenuation/mute through sliders). Early missing-limiter test is superseded by the corrected bus-key run. Existing Windows root certificate store startup error remains unrelated.

Actual visual captures inspected: docs/previews/impact-weapons-ko.png and impact-magic-ko.png (the first three simultaneous hits are a deterministic preview arrangement, not a new wave). Audio audition: docs/previews/combat-impact-samples.wav; order Sword/Axe/Bow/Fire/Water/Lightning/Holy, timestamps in adjacent JSON. These tests verify output and behavior; subjective sound preference and phone-speaker mix still require user/device review. All tests isolate APPDATA/LOCALAPPDATA; no real player progress/settings reset. No APK/AAB or store upload.


## 2026-10-20: Pause menu button typography and complete borders

Pause Options/Help tabs, language selector/popup entries and Restart/Resume/Title Screen actions now share 28-unit text. Language and action controls have matching 80-unit minimum heights. The pause-local editable theme (assets/ui/themes/pause_theme.tres) adds two-unit full borders, rounded corners and explicit 20/12-unit content padding; the tab body has its own inset. This makes thin right/bottom button edges readable at the scaled phone viewport. Audio spacing was reduced slightly so the larger actions fit the panel. The shared global theme is unchanged. Existing language/audio save and pause/speed behavior remain.

Validation: pause_layout_test checks English/Korean at 720x1280, 720x1560 and 960x1280, equal tab/button/popup font sizes, touch heights, translated-label fitting, and complete button rectangles inside panel padding in both tabs. Localization, native mobile touch and content tests pass (.godot/pause_final_*_test.log). Actual OpenGL English/Korean screenshots were inspected: docs/previews/pause-options-en.png and pause-options-ko.png; preview log pause_final_preview.log. Existing Windows root certificate startup error remains unrelated. No real save/settings changed; validation user directories are isolated. No Android export/device test performed.


## 2026-10-20: Resumed optimization — GPU texture memory and load time

Supersedes yesterday's paused checkpoint. Confirmed the Board legacy String/null cache regression passes; the live user's editor was not directly inspected. Completed this measured optimization pass; whole-game/mobile release readiness is not implied.

The large painted textures reachable from the shared Battle scene were imported losslessly, which still expands them to uncompressed GPU pixels. Switched 53 existing large PNG imports to VRAM Compressed (compress/mode=2, standard quality), generating both desktop S3TC and mobile ETC2. Original PNGs, resolution, alpha, editable AtlasTexture crops, resource paths/UIDs and mipmap choices are preserved. Small role icons and fonts were not changed. Compression is lossy on the GPU; do not call the result pixel-identical. Actual OpenGL board/inspection captures were visually checked at game scale, and decoded alpha/crop/mipmap validation passed. Previous import settings and exact changed-file list are in docs/simulation/texture_import_changes.json. Both format files for all 53 textures exist (texture_formats_validation.json). Godot regenerates imported files from .import settings on another computer; include those settings when transferring the project.

Matched desktop OpenGL resource-load probe (NVIDIA GTX 1660 SUPER): full Battle texture memory 432,450,392 -> 107,672,931 bytes (~412.4 -> 102.7 MiB, 75% reduction). Campaign/catalog/scene sequential load-and-two-frame samples summed to 3331 -> 724ms. See tests/tools/resource_memory_probe.gd and docs/simulation/resource_memory_before.json / resource_memory_after.json. Static engine CPU allocation stayed about 111MB; this is NOT total process memory and must not be confused with texture memory. Sequential load times include two frame waits and OS cache effects; these are a single before/after sample, not statistical benchmarks.

Actual Continue regression after import: first entry 638.929ms, cached entry 72.644ms, max observed frame gaps 70.679/57.965ms (docs/simulation/continue_loading_after.json). Yesterday's corresponding uncompressed run was 2845.787/79.124ms. Startup script warmup precedes this measurement; these are desktop headless timings, not complete app startup or Android promises. LoadingOverlay remains useful for first load/slow storage and errors.

Tests: eleven applicable suites in .godot/texture_final_*_test.log cover character art, responsive loading, Board reload/terrain, range caching, saved menu flow, tutorial/story/campaign, mobile cards/touch, localization, content library and content. Runtime warning audit: texture_final_warnings.log. Additional real OpenGL character-art test: texture_gpu_character_art_test.log. The art test now decompresses compressed Image data before alpha pixel checks; it retains the original transparency/resolution/crop assertions. Preview log: texture_optimization_preview.log; captures docs/previews/optimized-*.png. Existing Windows root certificate startup error remains unrelated. Real saves/settings untouched; isolated APPDATA/LOCALAPPDATA under .godot/validation. No APK/AAB/export/store upload.

Remaining architectural limits: Campaign and editable catalog still eagerly reference all five stages and retained unit definitions. Their dependency graph was inspected but not redesigned; permanent keys/index compatibility and authoring workflows remain intact. Measured compression gave a substantial reduction without changing those rules. As content approaches 30 stages, profile staged dependencies and bounded texture residency rather than assuming this cache scales forever. Physical Android frame pacing, GPU memory reporting/format support, battery and visual quality are still untested. Compression import increases editor import work and can increase on-disk intermediate size; loading speed, GPU residency and download size are separate metrics.

Official reference: https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_images.html#compress-mode


## 2026-10-19 evening: Optimization checkpoint — paused at user request

Resume here tomorrow. User asked for a broad code/performance review, then explicitly stopped work for tomorrow. The optimization review is NOT complete. No automatic continuation/reminder was scheduled.

Implemented today:
- RangePreview caches targeting geometry while the same board formation is dragged; pulse time and interpolated card outlines still update every frame. Cache includes positions, alive state, team, domination, role, chain-extension eligibility, basic shape/reach/action, blockers, board dimensions, inspection and action targets. Explicit refresh remains available. Regression now checks unchanged-frame reuse, animation, movement, domination and obstacle invalidation.
- BasicAttackRules.targets computes attack offsets and healing mode once per call instead of once per candidate.
- BattleHUD avoids repeated translation/formatting/property updates when displayed state is unchanged; locale is part of its cache.
- Static board grid and tutorial markers redraw on state changes. Danger telegraphs keep animating and clear correctly. Board layout cache avoids per-frame string formatting.

Important follow-up fix: user screenshot reported board.gd:31 Array vs String comparison during live editor reload. The old running @tool node retained its string cache after its field changed to Array. _layout_signature now accepts legacy Variant state and checks the type before comparing. Draw caches also guard uninitialized reload state. terrain_preview_test explicitly injects old String and null caches and verifies recovery. This fixes the screenshot cause; an already-running external game process may need Stop/Run to load the changed source, and old debugger entries remain until cleared.

Measurements: tests/tools/frame_work_probe.gd, docs/simulation/frame_work_before.json and frame_work_after.json. Same desktop headless 18-unit wave, 1000 calls per measurement. Stable-drag preview 0.204837 -> 0.077718 ms (~62% less CPU); board callback 0.006350 -> 0.004460 ms; controller 0.539499 -> 0.493390 ms. Idle preview 0.001131 -> 0.002898 ms (small signature-check overhead; disclose rather than claiming every path improved). These are single microbenchmark runs, NOT Android FPS/GPU/battery measurements. Latest actual Continue test: cold 2846ms, warm 79ms, maximum frame gaps 73/58ms; first-load time is not substantially solved by these frame-loop changes.

Validation: eleven applicable suites pass in .godot/optimization_*_test.log: range_preview, basic_attack, terrain_preview, layout_reload, campaign_flow, localization, content, loading_responsiveness, campaign_menu_save, mobile_touch, unit_reload. Warning audit .godot/optimization_warnings.log has successful reloads; its explicit list does not include RangePreview. The final screenshot fix is separately checked by .godot/optimization_fixed_terrain_preview_test.log, optimization_fixed_layout_reload_test.log and optimization_fixed_content_test.log. Existing Windows root-certificate startup error is environment-only. All validation uses isolated APPDATA/LOCALAPPDATA under .godot/validation; real player saves were not reset.

Next work:
1. Confirm the screenshot error stops in the user's live editor/game after loading the fix. Preserve editor property editing and hot-reload behavior.
2. Investigate load dependency size and texture memory before redesigning: Battle references the full editable GameContentCatalog (including retired definitions/art), and Campaign references every stage/background. These eager dependencies remain unchanged. Do NOT simply delete retired definitions or replace catalog indexes: compatibility fixtures and editor workflows depend on them. Preserve permanent keys, editable Resources, saved XP/clears and Inspector test entry. Consider a validated runtime dependency set or staged loading only after measuring and testing authoring/export behavior.
3. Profile actual rendered GPU/texture/font/overdraw and Android device memory/frame times; current checks are headless desktop only. No new asset downscaling or visual degradation applied.
4. Review remaining per-frame controller warning/HUD/layout work if profiling warrants it. No speculative combat/AI rule changes.

No APK/AAB/export/store publication. Work is saved in the project; there is no Git repository in this workspace. Do not claim whole-project optimization or mobile release readiness complete.



## 2026-10-19: Responsive Continue loading and reusable battle resources

The first Continue previously synchronously loaded the entire campaign and Battle scene from the button callback. Measured on this desktop: campaign 1596ms, scene 2238ms, instantiation 12ms and ready 54ms (.godot/continue_loading_before.log). This was a loading stall, distinct from combat FPS or speed reset. The provided video was unavailable at its stated local path; this diagnosis is from code and measurements, not a claimed video observation.

GameSession now presents an editable LoadingOverlay immediately, waits for display frames, then polls ResourceLoader threaded loading without blocking on unfinished results. Campaign and PackedScene references are reused for subsequent transitions. Entry buttons cannot replace an in-flight request; a failed load exposes a large Return to Title button. Existing New Game confirmation, saved XP/clears, first-uncleared selection, tutorial practice and selected combat speed are preserved. LoadingOverlay is scenes/flow/loading_overlay.tscn, with translated text and a per-resource progress bar. The progress is for the current loading phase, not a fabricated overall percentage.

Scripts are compiled on the main thread before threaded resource loading. An isolated threaded campaign/Battle probe reproduced four native RefCounted shutdown leaks without this warmup; compiling the runtime scripts first removed those warnings. The explicit BATTLE_SCRIPT_PATHS list works with exported resource remaps; update it when adding runtime scripts. The loader is a frame-polled state machine; no background node mutation or synchronous get of unfinished requests is used. Cached resources remain resident during the app session to avoid repeated disk/texture preparation; this does not keep old battle nodes alive. They are released on application exit.

Final headless desktop measurement (docs/simulation/continue_loading_after.json): cold Continue callback 1.025ms, full first entry 2975ms with 393 processed frames; warm callback 0.967ms, full cached entry 85ms. Largest observed frame gaps were about 92ms cold / 67ms warm, so this does not claim zero frame hitch or Android timings. First-load bytes still need to be read. Cold/warm comparisons here include main-thread script warmup at startup, rather than moving script compilation into the click.

Validation: loading_responsiveness_test verifies immediate feedback, processing while loading, duplicate-request protection, stage correctness, overlay dismissal and resource reuse. campaign_menu_save_test waits for actual transition completion and exercises confirmation/cancel, XP/clear resume, tutorial practice save preservation and speed carryover. Other current logs: .godot/loading_final_*_test.log, loading_warnings_final.log and loading_preview_final.log. Actual loading UI preview: docs/previews/loading-screen-ko.png. Existing Windows root-certificate startup error remains unrelated. No real user save was modified; all validation user directories are under .godot/validation.


## 2026-10-19: Battle transition speed and runtime view performance

Fixed selected 2x/3x combat speed resetting to 1x after a story interlude creates the next Battle scene. GameSession retains the selected speed for menu-launched campaign/practice transitions and applies it to the next battle, cut-ins and effects. Inspector/direct Battle entry keeps its own defaults. The real-time movement budget is unchanged.

UnitView.sync previously scanned the entire UnitDefinition property schema on every frame for every unit and repeatedly reapplied the same countdown theme color. Runtime views now reuse validated definition state until definition assignment/reapplication; editor/hot-reload validation stays live, and invalid definition replacement clears cached state. Countdown color overrides are only changed when the tint changes. No combat rules, stats, allied positions or artwork changed.

CPU measurements: tests/tools/battle_performance_probe.gd, docs/simulation/performance_before.json and performance_after.json. Three repetitions of seven encounter entries, 200 view-sync/controller calls per entry. Twelve enemies plus six allies previously required about 4.7ms per sync and now about 0.4ms on this desktop. These are headless CPU microbenchmarks, not FPS or Android performance claims. Repeating the same encounters did not show growing node/resource/object counts; the same encounter returned to the same counts. A cumulative scene leak was not reproduced.

Regression logs: .godot/perf_fix_*_test.log and perf_fix_warnings.log. Actual menu/story scene-transition tests now assert that 3x survives into the next Battle and a wave spawn. Drag, native mobile input, cards/countdowns, range preview, start-wave continuity, reload recovery, tutorial, art and content checks were run. Windows root-certificate startup messages remain environment-only.


## 2026-10-19: Link-2 boosts use one attack stat

Corrected the unintended simultaneous ATK/MATK increase. Sword Mastery and Axe Mastery now increase only the caster's ATK by 10%; Bow Mastery increases only ATK by 5%; Arcane Mastery increases only MATK by 5%. Holy link 2 remains healing-to-regeneration conversion. Existing owner-side Linker gates, temporary per-pincer duration and caster-only scope remain unchanged. Basic attacks and link damage use the appropriate boosted stat; the other attack stat is unchanged.

SkillDefinition exports Attack Stat (Physical/Magical) under Pincer Modifiers, with explicit selections in the four role-link Resources. CombatRules keeps separate physical/magical bonus totals on a copied model. English/Korean inspection descriptions identify the affected stat and the unchanged stat. No permanent content keys, saved base stats or XP were changed. Earlier documentation describing both channels is superseded by this correction.

Validation logs: .godot/attack_stat_role_links_test.log (402 checks), attack_stat_combat_sequence_test.log, attack_stat_content_library_test.log, attack_stat_content_test.log and attack_stat_localization_test.log. The role-link regression checks all four Resources, boosted and unboosted damage channels, inspection wording and non-persistence. Runtime warning audit: .godot/attack_stat_warnings.log.


## 2026-10-19: Mobile-sized New Game confirmation

Replaced the native ConfirmationDialog with an editable in-scene modal in scenes/flow/title_screen.tscn. The old dialog used tiny OS-style buttons and an unwrapped message that overflowed the phone viewport. Main menu and modal buttons now have a 96-unit minimum height at the 720-unit design width. The modal uses a screen-bounded centered panel, wrapped 26-unit body text, 28-unit button labels and vertically stacked full-width Start New Journey / Cancel actions. Labels translate to English/Korean. A dim input-blocking overlay prevents touches reaching the menu; Cancel/Escape closes it without changing the save, and confirmation disables its button before starting the existing atomic New Game path.

Validation: story_layout_test covers both languages at 720x1280, 720x1560 and 960x1280, including modal bounds, large button bounds and message wrapping; campaign_menu_save_test now exercises the actual Cancel/Start buttons and verifies unchanged save bytes on cancel; content_test passes. Logs: .godot/mobile_confirm_final_*_test.log. Runtime warning audit: .godot/mobile_confirm_warnings.log. Actual OpenGL preview: docs/previews/new-game-confirm-mobile-ko.png. Desktop visual verification does not replace Android device testing.

## 2026-10-19: Title, practical tutorial, human Garr and story interludes (latest)

F5 now opens `scenes/flow/title_screen.tscn`. New Game explicitly replaces the campaign save after an in-game confirmation when a save exists, then starts the level-one practical tutorial. Continue preserves XP/clears and resumes the first uncleared numbered stage; old version-1 saves without a tutorial flag still work. Tutorial practice never writes the existing campaign save. Pause has a Title Screen button. Direct F6 on `scenes/battle/battle.tscn` retains Inspector stage/wave/testing behavior.

Stage 000 / First Resonance is a separate `CampaignDefinition.tutorial_stage`, not one of the five numbered stages. Three resource-authored lessons teach real drag/swap, two-Attacker pincer, and Garr as a remote Linker using production combat rules. Required moves must actually succeed before Next unlocks; wrong attempts restore the lesson checkpoint. Allies keep their positions between lessons. It uses harmless zero-XP echoes, a 20-second movement budget and level-one sandbox. Real editable nodes: Systems/TutorialDirector, TutorialOverlay and Battlefield/TutorialMarkers. Its guided positions/IDs assume the authored six-unit starter party.

Combat speed now cycles 1x -> 2x -> 3x -> 1x without changing the real-time movement budget. Garr is a fully human water mage, with an original transparent full-body asset in `assets/art/characters_v3/garr_human.png`, shared by the new portrait crop, inspection and cut-in. Permanent key `guard` and stats/skills are preserved; the old illustration remains. Prompt/source/hash/crop: `docs/art/garr_human_20261019_manifest.json`.

Stages 3/3, 4/3 and 5/4 contain 6/8/12 enemies. Crowded-wave HP multipliers are 0.80/0.65/0.55; added guards act every four phases. Stage 5 uses three staggered rows with two open approach columns, after a filled-row experiment caused long stalls. Summon Resources expose Random/Row/Column/Flanks. Cells are chosen once for warnings; occupied cells are skipped rather than silently rerolled. Configured caps still apply, and authored summons cannot exceed twelve living enemy units total, including a boss. Enemy level at each wave spawn is at least the median living party level, unless StageDefinition.scale_to_party is disabled; growth is locked into the spawned model and is not recalculated per hit. This prevents old high-level saves trivializing stage 1 while New Game starts at level one.

Enemy inspection uses a dark slate theme and the current encounter background. Empty enemy link slots and the editor-only Stored Link Skills explanation are hidden; real actions/countdown/statuses remain. Role/weapon/element None clutter is hidden where irrelevant. Ally inspection retains its ivory sanctuary theme. Skill rows and descriptions use larger text.

Story interludes are implemented after tutorial and each stage clear for menu-launched campaigns. English source pages are exported on each StageDefinition and translated in ko.po. They use that stage's background and advance only on Next. The final page returns to title; no unimplemented stage 6 is opened. Read `docs/STORY.md` for the setting and authoring notes, and `docs/story_ko_review.md` for the full Korean review copy. This first arc closes the valley conflict and leaves the larger seal mystery open. Replaying a stage shows its story again; quitting during a story resumes the first uncleared combat stage rather than a saved page cursor.

All validation uses isolated APPDATA/LOCALAPPDATA under .godot/validation; the user's real save/settings were not reset. No APK/AAB or store upload was produced. Android build-tools are still unavailable here, and physical Android performance/touch/safe-area checks plus human difficulty/teaching tests remain required before release. Automatic bot diagnostics are not human win rates. See the latest validation and balance addendum below; older five-stage reports describe the pre-title/pre-crowd build.

Validation of this latest build: all 48 regression scripts pass; authoritative selected logs/summaries are docs/flow_validation_results.json and .godot/validation/flow_final_test_audit.json. Thirty-four runtime scripts compile with warnings treated as errors (flow_warnings_recheck.log). The new tests execute real tutorial moves and links, actual menu/save/story scene changes, byte-identical practice saves, all 13 English/Korean story pages at three portrait extents, and pause-to-title. Actual OpenGL title/story/tutorial/enemy/Garr/12-enemy previews were inspected. Final import/title smoke logs: .godot/flow_import_release.log and flow_title_smoke.log.

Current balance diagnostics: matched seed-1000 fixed recommended-level linked play clears 4/5 stages; no-links clears 1/5. A real saved seed-1000 campaign clears all stages without retry, ending level 11; seed 1001 still loses stage 5 after one retained-XP retry, ending level 12. Full details and intermediate-report distinctions are in docs/SIMULATION_REPORT.md. Stage 4/5 human counterplay/difficulty are still release priorities; do not present bot results as finalized player balance or claim Android release readiness. New Game, Continue and practice never touched the user's actual save during validation.

## 2026-10-19: Five themed stages implemented and balance simulation (latest)

All five stages / 23 waves are now playable with the authored teaching sequence. Stages 3-5 use Skeleton Mage King, Goblin King and Goblin Mage King, nine new ordinary teachers, and three new habitat backgrounds. Read docs/FIVE_STAGE_COMBAT.md for actual wave lessons, six-phase boss cycles, Inspector resource paths, control rules and tuning. Earlier design-only/pending/old-boss statements below are historical and superseded. Stage/wave keys, six-allied-party limit, saved XP/clears, smooth drag, wave-continuous positions and no-rock content remain.

New EncounterAction resources under data/encounter_actions and the real Systems/EncounterDirector node implement editable phase schedules, tracked fire, fire lanes, warned capped summons, Heavy Smash, Fear, Domination, self-heal, shove and marked magic. Fear permits one random legal step after one player turn; Domination permits one hostile ordinary basic. Direct allied damage interrupts pending/active Domination. Two uncontrolled allies remain; recovery grants two committed turns of control immunity. Battle-local intent/relationships/cancellation/immunity are in existing deep snapshots, not saves. Enemy link slots remain None. The three replaced later bosses remain retired catalog entries with stable keys/art.

Balance: Sera MATK 4 -> 22; active ordinary HP growth 12% -> 8%; stage-3 recommended/ordinary/boss levels 6/6/7; Goblin King/Goblin Mage King base HP 880/840. Summons no longer grant permanent XP; authored kills and wave rewards still do, and defeat retains earned XP. Fixed-level simulation reports are docs/simulation/campaign_after.json (45 trials) and enemy_level_sensitivity.json (10). Recommended-level ordinary neutral basic budgets are 4-5 pincers; stationary linked boss reference budgets at recommended +1 are 5/7/9/10/10. Read docs/SIMULATION_REPORT.md for actual results and limitations. Bot success is NOT human win rate or proof of teaching comprehension.

Original art: assets/art/campaign_20261019 (nine teachers, three kings, three backgrounds); full-body sources and editable portrait crops. Exact built-in image_gen prompts/provenance/hashes: docs/art/campaign_20261019_manifest.json. Real Korean board/details/control/cut-in previews: docs/previews/campaign-*.png. All project-bound images are copied into the workspace with real alpha and mipmaps; no APK built.


Validation on 2026-10-19: all 45 scripts in tests/regression pass. The authoritative per-test log selection is .godot/validation/five_final_test_audit.json: prefer five_recheck_<test>, then five_retuned_<test>, then five_final_<test>. Important checks include encounter_actions_test (67), kings_test (458), enemy_roster_test (657), balance_test (415), controlled campaign health budgets, content/library, progression, saved resume, drag, mobile input/cards, inspection, localization, terrain, roles/links, combat sequencing and cut-in bounds. Final logs are checked for script/resource/shutdown errors as well as failure summaries. Twenty-five runtime scripts plus four test-tool scripts reload with warnings treated as errors (.godot/five_warnings_final.log and five_tool_warnings_final.log).

Measured balance reports: 45 fixed-party-level trials (42 unique combinations because stage 1 low offset clamps to level 1), ten enemy-level sensitivity trials, and three complete saved-progression campaigns with real XP, mid-stage growth, Next Stage and isolated validation saves. All final fixed-level trials ended before the 100-action cap: 52 clears and three defeats, which are bot diagnostics rather than human win probabilities. Three progression campaigns completed stages 1-5; seeds 1000/1002 needed no retry, seed 1001 failed stage 4 then cleared on one retry with retained XP. This produces 70 final stage-outcome records / 71 stage attempts. Saves keep version 1 and all five clear keys. First-clear levels without retry are 1 -> 3 -> 6 -> 7 -> 9 -> 11. See docs/SIMULATION_REPORT.md and docs/simulation/*.json / *.csv, including controlled_boss_budget.json. The pre-tuning exploratory run is retained separately and is not a matched experiment.

Original art contact sheet and actual Korean stage 3/4/5 board, details, Fear/Domination and full-body cut-in renders were visually inspected. Control notices now preserve the status ring on its true subject while shifting only small text at screen edges. A final graphical check caught font lookup on the HUD CanvasLayer; it now reads the actual header Label font, and the real preview/control tests were rerun without that script error. Final import/preview logs: .godot/five_import_final.log and five_preview_final.log. Early import exposed ext_resource ordering and new texture timing; the scene reference is now before subresources and final loads are clean. Initial old tests assumed all slimes had 160 HP, Sera MATK=4 and a retired Mage value 9; fixtures now assert the approved color tiers, tuned MATK=22 and actual role enum. A partial-reload telegraph stub exposed an unguarded has_terrain_art call; the optional method is guarded. No warnings are suppressed.

Existing environment-only Windows root certificate store startup errors remain, and editor import notes unavailable Android build-tools. No APK built. Human teaching comprehension, stage-5 pacing/control readability and physical-device difficulty are not validated by these tests; a saved-progression sample took 63 actions and finished stage 5 with two allies. Do not equate technical completeness with completed human balance. Real player saves/settings were not changed: all validation APPDATA/LOCALAPPDATA directories are under .godot/validation, and Inspector start/resume settings are preserved.

## 2026-10-19: Approved teaching waves implemented; stages 3-5 designed (latest)

Stages 1/2 now teach their bosses in ordinary waves. Dewdrop Marsh introduces Charging Blue Slime (one-cell physical charge, push/nearest-empty relocation, 20% one-turn Stun) in wave 2 and Budding Green Slime (one random Blue summon every 3 phases) in wave 3; wave 4 combines both. Both have new original transparent art and keep their color tier stats. Crownless Crypt introduces vertical Sword strikes with guaranteed Stun, horizontal Axe strikes, then the tracked 3x3 Fire Mage with guaranteed one-turn 4% Burn. Both stages have new habitat backgrounds and localized wave names. Read docs/STAGE_DESIGN.md for actual mappings. Earlier pending/unapproved statements below are historical and superseded.

All ordinary enemy link slots stay None. New Enemy Technique and Basic Shape exports are editable in UnitDefinition. Teachers share the kings' charge/target-cache/group-summon code, work with both AI modes, and resolve warned attacks before repositioning. Shared skeleton definitions also change their existing later-stage appearances; current stage-3/4/5 bosses remain untouched. No rocks, APK, progression or save-format changes.

The user's new stage-3 Skeleton Mage King, stage-4 Goblin King and stage-5 Goblin Mage King directions now have a concrete DESIGN-ONLY specification in docs/STAGES_003_005_DESIGN.md: teacher encounters, repeating boss phases, Fear/Domination rules, release/counterplay and immunity. Those new bosses/statuses/art are NOT implemented yet.


Validation on 2026-10-19: 21 applicable suites pass: stage_teaching_test (29 real action/preview checks, both AI modes), enemy_roster_test (677 including slime tiers through level 30), kings_test (455), character_art_test, localization_test, basic_attack_test (378), content_test, advanced_ai_test, expansion_test, battle_test, inspection_test (23), start_wave_test, combat_sequence_test, role_links_test (377), range_preview_test, campaign_resume_test, unit_details_layout_test, terrain_preview_test, content_library_test (173), progression_test and party_roles_test. Prefer .godot/teaching_final_<test>.log where present, otherwise .godot/teaching_<test>.log. Nineteen runtime scripts reload with warnings treated as errors (.godot/teaching_warnings_final.log). Logs are scanned for script/resource/shutdown failures, not only process exit codes.

Generated art contact sheet and actual Korean board/details renders were visually inspected: docs/previews/stage-teaching-art-20261019.png, teaching-stage-1-ko.png, teaching-stage-2-ko.png, teaching-details-1-ko.png and teaching-details-2-ko.png. Backgrounds: assets/art/backgrounds/slime_marsh_v1.png and skeleton_crypt_v1.png. Units: assets/art/enemies_20261019/slime_charger.png and slime_splitter.png. Exact built-in image_gen prompts, source paths, native dimensions, transparency, portrait crops and SHA-256: docs/art/stage_teaching_20261019_manifest.json. Original PNGs remain intact and all four imports generate mipmaps.

The first imports ran before new textures were ready and exposed an ext_resource ordering error in the new Budding resource; its dependency was moved before subresources. The final editor import has no resource/script errors. The environment still reports the existing Windows root certificate store startup error; editor import also notes unavailable Android build-tools. No APK built. Automated correctness does not validate human teaching comprehension or campaign difficulty; those remain playtest work. The user's Inspector start/resume settings are unchanged. Stages 3-5 new designs are documented only; do not confuse those planned bosses/statuses with current playable content.

## 2026-10-19: Two kings, slime tiers and required stage philosophy (latest)

Stages 1/2 now use Slime King and Skeleton King, with original full-body/portrait art. Their specified charge/displacement/group summons and dual-cadence physical/magic attacks are implemented; see `docs/BOSSES_001_002.md`. Stages 3-5 retain their existing mechanics. All bosses are classless; Argon/Veyra remain retired definitions. Boss turn choices are cached and included in existing undo state.

At equal levels, Blue < Green < Red Slime: base HP 160/180/200, ATK 10/12/14, MATK 8/9/10, DEF/MDEF 24/26/28. This hierarchy must survive level growth.

MANDATORY design reference: `docs/STAGE_DESIGN.md` (also linked in AGENTS.md). Keep ordinary enemies, boss and habitat coherent. Every boss rule must be practiced in an earlier ordinary encounter; increase familiar range/frequency/combinations rather than surprising players with new rules. Current stages 1-2 still have teaching/theme gaps and are NOT design-complete. The user chose to approve a supplementation proposal before ordinary-enemy ability, wave or background changes. Those proposals are documented but NOT implemented. Do not mistake them for completed content. No APK built.


Validation on 2026-10-19: 17 applicable suites passed: kings_test (455 checks), enemy_roster_test (611, including strict slime tier order at every level 1-30), content_test, character_art_test, advanced_ai_test, expansion_test, battle_test, inspection_test (23), start_wave_test, party_roles_test, combat_sequence_test, role_links_test (375), range_preview_test, localization_test, campaign_resume_test, unit_details_layout_test and terrain_preview_test. Logs prefer .godot/kings_final_<test>.log, otherwise .godot/kings_<test>.log. Nineteen runtime scripts reload with warnings treated as errors (.godot/kings_warnings_final.log). Final logs were scanned for script/resource/shutdown errors as well as failure summaries.

Actual Korean boss board/information previews were generated and visually inspected: docs/previews/king-stage-1-ko.png, king-stage-2-ko.png, king-details-1-ko.png and king-details-2-ko.png; the two-boss art contact sheet was also inspected. A self-typed summon array initially retained GDScript resources at shutdown; replacing it with a validated Resource array removed the leak without suppressing warnings. Stage-30 test fixtures now explicitly clone enemy/summon definitions before changing their allowed stages, so shared production resources stay untouched. The existing Windows root certificate store startup error remains. No APK built. Human difficulty testing and the unapproved teacher-wave/background supplementation remain outstanding; technical test success does not establish the user's stage-design learning contract.


## 2026-10-19: Rocks disabled (latest)

All five authored stages now start without terrain placements or random rocks. Stage 1 fixed rock reference is removed and Random Rock Count is 0, so movement and links are no longer blocked by those rocks. Terrain assets and the generator remain available for later authoring; terrain regression uses a private optional-rock fixture. Earlier five-rock instructions are historical.


Validation: terrain_preview_test and content_test passed with zero failures. Verified actual battle has no terrain nodes and all five authored stages have empty placements / random count 0; optional rock generation is tested only on a private stage clone. Logs: .godot/no_rocks_final_*.log. The existing environment root certificate store startup error remains.


## 2026-10-19: New ordinary enemy roster (latest)

Eleven new enemies now replace all ordinary wave spawns and boss summon references in stages 1-5; stage/wave keys, counts/positions and progression remain. See `docs/ENEMY_ROSTER.md` and `docs/new_enemy_roster.json` for the exact roster and wave assignments. Slimes are classless physical cross-1 attackers; skeletons use cross-2 physical/fire magic; armed goblins use physical cross-1 with 20% one-turn control-only Stun. Holy staff goblins are Mage/Holy cross-1 healers. Fire skeletons inflict 20% one-turn Burn at 4% max HP. These enemy-specific basics supersede the older statement that every enemy has one-cell damage basics. Allied basics and role links remain unchanged.

Editable definitions: `data/units/enemies/new_roster/`. Eleven generated transparent full-body images and portrait sources: `assets/art/enemies_20261019/`. Exact prompts/provenance/crops: `docs/art/enemy_roster_20261019_manifest.json`. Seven old ordinary definitions are retained with Encounter Enabled=false and cannot be used in validated waves/summons. Five bosses remain active with new summon types. No APK built.

Stun blocks only direct dragging for the next player turn; swaps/pincers/links still work. All-stunned parties auto-pass once through paced resolution. Burn ticks after the next committed player action, not on application. Existing poison and allied regeneration remain separate. Runtime statuses use the existing deep undo state and do not change saved progression. Initial stat tuning and device balance still need human playtesting.


Validation on 2026-10-19: 21 applicable regression suites passed with zero failures: enemy_roster_test (460 checks), content_test, basic_attack_test (376), party_roles_test, character_art_test, advanced_ai_test, role_links_test (375), content_library_test (163), combat_sequence_test, range_preview_test, localization_test, drag_test (27), inspection_test (23), terrain_preview_test, expansion_test, battle_test, mobile_touch_test, progression_test, campaign_resume_test, attacker_link_count_test (28), and unit_reload_test. All selected final logs were scanned for script/resource errors, not only exit codes. Seventeen runtime scripts reload with warnings treated as errors. Logs prefer .godot/new_enemies_final_<test>.log, otherwise .godot/new_enemies_<test>.log; import/warning/preview logs share that prefix.

Graphical previews were generated and visually inspected for actual stage-1/4 boards, status labels and the fire skeleton inspection sheet; the full eleven-character contact sheet was also inspected. All new images have real alpha, in-bounds editable portrait crops and mipmaps. The first editor scan preceded initial PNG import; subsequent complete imports have no resource/script errors. A null-definition AI fixture target was made safe through the existing role helper, and generic battle tests now clear random terrain before fixed link/pincer geometry. Environment startup still reports the Windows root certificate store error. No APK built; physical-device/human difficulty testing remains pending.


## 2026-10-19: Allied role links (latest)

Supersedes the earlier basic-only ally loadouts and old level-4 Link 2 progression. Non-boss enemies remain basic-only; boss patterns are unchanged. All six allies equip role links, with cumulative per-Attacker Linker gates 1 / 2 / 3+, at level 1. Mage slot 3 remains None. Basic attacks are still one adjacent cardinal cell and Holy basics still deal magic damage.

| Role | Slot 1 | Slot 2 | Slot 3 |
| --- | --- | --- | --- |
| Sword | Rising Slash: vertical 2 cells each | Sword Mastery: caster ATK/MATK +10% | Blade Column: full vertical line |
| Axe | Cleave: horizontal 2 cells each | Axe Mastery: caster ATK/MATK +10% | Axe Horizon: full horizontal line |
| Bow | Cross Shot: cardinal 1 cell each | Bow Mastery: caster ATK/MATK +5% | Crossfire: full cardinal cross |
| Mage | Arcane Field: complete 3x3 square | Arcane Mastery: caster ATK/MATK +5% | None |
| Holy | Cross Mend: cardinal 1-cell allied heal | Renewal: convert own link healing to 3 ticks | Radiant Cross: full cardinal allied heal |

Offensive/healing areas are centered on the assigned Attacker and use the caster's stats. Physical skills use their role weapon; Mage skill inherits the caster's element; Holy recovery is neutral. Line/cross skills exclude the center Attacker cell, while Mage's square includes its center geometrically. Damage power and Holy healing multiplier are 1.0; previous unit stats and damage affinities remain unchanged.

Approved clarification: slot 2 modifies only the skill holder for this pincer, including a direct Attacker's own basic if its side unlocks slot 2. It never boosts the owning Attacker on behalf of a remote Linker. Modifiers are rolled with other slots before basics and applied using transient stat copies, with no mutation of content, saved growth or later pincers. They appear in the attacker cut skill list and do not inflict a separate hit.

Approved Holy clarification: basic magic damage remains unchanged. When Renewal activates, each of the holder's healing links creates an independent recipient recovery pool with exactly the rolled healing total, split over three ticks. Tick 1 occurs at the end of the current committed player resolution, before enemy actions/wave transitions; the next two occur at subsequent player resolution ends. Integer remainders are preserved. Full-HP recovery is wasted normally. Multiple casters, reapplications and overlapping slots 1/3 stack as separate pools. Dead recipients cannot revive; pools carry across waves, reset on restart, and are included in existing deep undo snapshots. These are battle statuses, not persistent save additions.

Authoring: `data/skills/role_links/*.tres`, the six `data/units/allies/*.tres` loadouts and `data/catalogs/game_content.tres`. SkillDefinition exposes Attack Bonus, Regeneration Turns and Inherit Caster Element; Area Pattern adds Square. Existing skill keys/files are retained unequipped for editor compatibility. All skill names and effect explanations support English/Korean. Balance and device playthrough remain pending.


Validation on 2026-10-19: 19 applicable regression suites passed: role_links_test (364 checks), basic_attack_test (308), party_roles_test, content_test, content_library_test (130), combat_sequence_test, range_preview_test, localization_test, affinity_test (59), advanced_ai_test, link_one_test (412; retained legacy resource compatibility), link_slot_test (37), attacker_link_cuts_test, progression_test, expansion_test (retained legacy resource compatibility), attacker_link_count_test (28), unit_details_layout_test, inspection_test (23), and campaign_resume_test. Twelve runtime scripts reload successfully with warnings treated as errors. Final logs use .godot/role_links_final_* where present, otherwise .godot/role_links_*.

Initial additional suite failures came from random rocks crossing fixed link fixtures, an obsolete Holy-healing assertion, the former authored level-4 lock, and the user's current Resume Campaign=false Inspector setting. Fixtures now clear terrain, assert offensive Holy basics, use a private locked skill copy to test editable level conditions, and explicitly enable campaign resume in resume scenarios. Production Inspector test settings were not changed.

Actual Korean information-sheet renders were generated and visually inspected: docs/previews/role-links-holy-renewal-ko.png and docs/previews/role-links-mage-square-ko.png. New skill rows and descriptions are readable. Headless/graphical startup continues to log the environment's root certificate store error; no resource/script errors remain in final validation. No APK built. Human campaign balance and physical-device testing remain unverified.


## 2026-10-19: Non-boss basic-only combat (latest)

All five non-boss roles on both teams now attack exactly one adjacent cell in each cardinal direction. Sword/Axe/Bow use ATK versus DEF; Mage/Holy use MATK versus MDEF. Holy basic attacks damage opponents and no longer heal. Allied pincer eligibility and Linker ownership are unchanged. All 13 non-boss definitions equip None in all three slots, including level-4 slot 2. Ordinary enemy poison and push exports are reset to zero. Boss patterns and summons remain; summoned ordinary units follow the new basics. Existing skill definitions are retained unequipped for future editing. Existing stats, affinities, growth and saves are unchanged; Holy currently has low MATK, so balance is not retuned.


Validation on 2026-10-19: basic_attack_test (308 checks), affinity_test (59 checks), content_test, party_roles_test, range_preview_test, localization_test, combat_sequence_test and advanced_ai_test all passed with zero failures. Windows headless startup still reports Failed to read the root certificate store; no gameplay/resource/script errors remain in these runs. Initial resource declaration ordering was corrected before the successful runs. Logs: .godot/reset_final_*.log and .godot/reset_*_test.log. No APK built; human balance and device testing remain pending.


## Start here — consolidated handoff, 2026-10-18

This section is the current source of truth. Entries below are chronological history and can describe superseded experiments. In particular, ignore older two-tile allied basic ranges, separate elemental Mage classes, dimmed cutscene backgrounds and paged skill lists.

### Project and working preferences

- Continue the classic pincer/link game in `D:/GodotGames/tarra-like`; open its `project.godot` in Godot 4.7.2 standard. The separate adjacency-combat experiment was abandoned.
- Communicate in Korean. Keep source/comments/project documentation in English; runtime supports English/Korean.
- Do not build APKs automatically. The user exports from Godot. No APK was produced for these changes.
- Preserve editable scenes, Inspector properties, stable resource/unit keys, smooth native drag, growth and saved XP. Current campaign: five stages, 23 waves; the long-term target remains 30 stages.

### Current basic attacks and classes

- Every ALLIED basic action reaches exactly ONE adjacent tile up, down, left and right; no diagonals or two-tile splash. Holy basic healing uses the same one-tile cross, without self-heal.
- Basic actions still require the existing pincer/corner rules and are performed by the direct Attackers; this is not the abandoned free-adjacency combat system. Linkers use their unlocked link skills. Link skill ranges remain independently authored.
- Five classes: Sword, Axe, Bow, Mage and Holy. Inspector enum values are 0, 7, 1, 8, 11 respectively. Former Water/Lightning class values 9/10 were migrated to Mage 8 in authored unit resources.
- Mage is one class displayed as `Mage` / `법사`. Units can retain different elements and learned skills. Basic magic uses the unit's element; a link skill keeps its own element. Physical/magic defenses and existing affinities remain active.
- Enemy countdowns and authored attack ranges remain separate; enemy Mage patterns use their element to retain the earlier geometry. Boss patterns remain separate.
- All Mage cards and inspection views share `assets/ui/icons/roles/mage.svg`. Latest user-approved reference: round open staff head, curved highlight, diagonal handle and sparkles; ivory stroke matches the other class marks. Element icons still belong in the affinity diagram.
- Relevant files: `scripts/battle/basic_attack_rules.gd`, `scripts/content/unit_definition.gd`, `scripts/units/unit_view.gd`, `scripts/ui/unit_details.gd`, `data/units/`, `scenes/ui/pause_menu.tscn`, `assets/localization/ko.po`.

### Current combat presentation

- Resolve the two Attackers' damaging basics sequentially with separate floating numbers. Then present the attacker LINK cut; it must fully disappear before link damage starts. Recovery follows damaging links, with existing status processing afterward.
- Show the ATTACKER's own large illustration. When both attackers have eligible links, show both simultaneously: first upper-left, second lower-right. A second-only cut retains the lower-right slot.
- Each cut lists all queued caster/skill names at once. Do not page them or open a separate illustration for each Linker.
- Portrait Size is 340x500 board units, scaled to field bounds. The battlefield is not darkened during cuts. Entrance/exit geometry is clamped to prevent clipping; caption sizing measures actual text and fits long lists.
- Caption backgrounds are below both illustrations; text stays above both at absolute Z 80. Owner/Skill labels have six-pixel near-black outlines and a small dark shadow for readability across artwork.
- Inspector pacing defaults: Basic Hit Interval 0.32, Link Text Lead 0.30, Link Hit Interval 0.55, Link Cut Hold 0.65, Link Cut Before Damage 0.50 seconds. Existing pause/live speed behavior applies.
- Relevant files: `scripts/battle/battle_controller.gd`, `scripts/effects/attacker_link_cuts.gd`, `scripts/effects/effects_layer.gd`, `scenes/effects/attacker_link_cuts.tscn`, `scenes/effects/attacker_link_panel.tscn`.

### Other retained changes

- Stage-one terrain uses only rocks: one fixed interior rock at zero-based (2,3), plus four random rocks. Other sample terrain assets remain for future use. Random rocks avoid borders/spawns, preserve connectivity and reject geometry that removes all valid pincer approaches. Layout persists between waves; restart generates a new layout when seed is zero.
- Typography uses Pretendard body text, Cinzel Latin headings and Noto Serif KR Korean headings, with bundled licenses.
- GDScript warning cleanup renamed shadowing local owner/material names, made terrain-signature conditional types consistent, and added explicit HUD request methods for retained debug signals. No warning suppression was added.

### Verification and limits

These are recorded targeted results from this session, not a claim that the complete campaign or every regression was rerun after every change:

- Latest one-tile/Mage checks: basic_attack_test — 308 checks, zero failures; affinity_test — 59 checks, zero failures.
- party_roles_test, combat_sequence_test, content_test, range_preview_test and localization_test — zero failures.
- Earlier cutscene checks: attacker_link_cuts_test passed; attacker_cuts_bounds_test passed 816 checks across multiple aspect ratios and both languages. Warning audit successfully reloaded the eight changed scripts with warnings treated as errors.
- Controlled range/party fixtures now clear stage rocks before placing their own units/obstacles. The combat-sequence fixture has an adjacent Holy recovery target matching the one-tile rule.
- Actual Godot renders inspected: `docs/previews/preview-ko.png` (latest staff marks), `docs/previews/attacker-link-cuts-ko.png` and `docs/previews/attacker-cuts-long-en.png`. Extreme lists fit bounds but can require smaller text.
- Current one-tile/Mage logs: `.godot/mage_basic_attack_final.log`, `mage_party_roles.log`, `mage_affinity.log`, `mage_combat_sequence.log`, `mage_content.log`, `mage_range_preview.log`, `mage_localization_final.log`.
- Physical Android/touch playback and full human campaign balance remain unverified for these latest changes. Equipment/recruitment and the full 30-stage campaign are future work.

### Resume workflow

Read this snapshot, then `README.md`, `docs/PROJECT_HANDOFF.md`, `docs/EDITOR_GUIDE.md`, `docs/TERRA_RULES.md` and `docs/ARCHITECTURE.md`. Treat historical sections as superseded where they disagree with this snapshot. Ask for the user's next gameplay or presentation change; do not revive the tactical copy, expand basic range or export an APK on your own.

## Detailed change history

## 2026-10-18: Reference-based Mage staff mark

Replaced assets/ui/icons/roles/mage.svg with an ivory outline staff matching the user's provided reference silhouette: diagonal handle, round open head, inner curved glint, diamond sparkles and small cross sparkles. The same resource is shared by Mage cards and inspection. Gameplay rules unchanged.

Godot import and actual Korean battle preview completed without errors; inspected docs/previews/preview-ko.png. No APK built.

## 2026-10-18: Adjacent basics and unified Mage class

Supersedes the earlier two-tile allied basics. Every allied basic action reaches exactly one tile up/down/left/right, including Holy recovery (still no self-heal). Pincer leader eligibility and link skill ranges remain as authored.

UnitDefinition now exposes five roles: Sword, Axe, Bow, Mage and Holy. Mage uses value 8; all authored former Water/Lightning unit resources migrated from 9/10 to 8. Unit keys, growth saves, elements and learned skills are preserved. Basic magic takes its element from the unit's element field rather than an elemental class. Enemy basic patterns retain their previous ranges, selected using role plus element. Boss patterns remain separate.

All Mage cards and inspection icons use assets/ui/icons/roles/mage.svg, a matching ivory staff mark. Role names, Korean translation (법사), basic descriptions and English/Korean Help are updated. Fire/Water/Lightning symbols remain in the elemental affinity legend because those represent elements, not classes.

Validation: basic actions 308 checks, party roles/spell resolution, affinity 59 checks, combat sequence, content, range preview and localization all pass. Imported and inspected actual Korean battle render at docs/previews/preview-ko.png. Party spell tests clear stage terrain before placing their controlled link formation; the Holy sequence fixture now includes an adjacent recovery target. No APK built; physical-device testing remains pending.

## 2026-10-18: Four-direction allied basic actions

Allied Sword, Axe, Fire and Water basics now cover up/down/left/right, two tiles per direction. Bow and Lightning retain one tile in all four directions; Holy retains two-tile cross healing without self-heal. Existing pincer eligibility, leader-only basic actions, link skills, damage channels and enemy role patterns remain unchanged. Shared targeting updates range previews and localized unit descriptions automatically.

Validation: basic_attack_test passes 436 checks, including horizontal Sword victims, vertical splash, one hit per 2x2 target and unchanged enemy patterns. Range preview, combat sequence and content tests pass. The range preview fixture now clears stage terrain before placing its own obstacle; its former coordinates overlapped the authored stage-one rock. No APK built.

## 2026-10-18: GDScript warning cleanup

Renamed local owner parameters/variables to attacker and local material variables to shader_material, preserving Node.owner, CanvasItem.material, and dictionary ownership keys. Board terrain signatures now use an empty Array for missing entries instead of mixing Array and null in a conditional. Added explicit HUD request methods that emit the retained debug signals, preserving existing connections without unused-signal warnings.

Validation: all eight changed scripts reload successfully with warnings treated as errors (tests/tools/audit_script_warnings.gd); content and combat sequence regressions report zero failures. Editor import succeeds. Existing editor debugger entries may need clearing before a fresh run. No APK was built.

## 2026-10-18: Readable cutscene text over illustrations

Cut captions now use a six-pixel near-black outline, a small dark shadow, and brighter owner text. Both Owner and Skill labels use absolute canvas Z 80 so either attacker illustration cannot cover the other caption. Battlefield brightness and large portrait sizes are unchanged.

Verified the actual Korean render at docs/previews/attacker-link-cuts-ko.png. Simultaneous attacker cuts and 816 viewport/list bounds checks pass; combat sequence validation also passes. No APK was built.

## 2026-10-18: Undimmed field and clipping-safe cut layout

Removed the full-field Dimmer node and Backdrop Opacity export at the user's request. The battle remains normally visible behind the two portrait cuts; only the existing local caption backgrounds remain. Kept 340x500 artwork and diagonal attacker slots.

Fixed clipping mechanisms: entrance/exit translation is clamped against the complete combined bounds of portrait and caption, so large assets no longer slide outside the visible field. Layout now measures real Label lines/fonts before placing caption windows; two cuts receive separate vertical regions, and long lists gain width and shrink font only as needed. Single lower cuts move upward when their actual caption height requires it. Portraits retain independent top/bottom alignment instead of being dragged out of bounds when a caption shifts. Owner headings fit their allocated width. Full lists remain simultaneous with no two-line truncation.

Moved both caption background layers below BOTH illustrations, preventing a later panel's opaque rectangle from slicing through another character. Text remains above art with dark outlines. This preserves illustration silhouettes without adding a full-screen dim layer. Reading size for extreme 15-line stress lists can be smaller; tested bounds do not guarantee ideal visual readability for arbitrary authored text.

Validation passed: attacker_link_cuts_test, combat_sequence_test, and new attacker_cuts_bounds_test (816 checks). Bounds coverage: 720x1080, 720x1560, 900x1280, 480x800; English/Korean; 3/15 rows per owner; start/mid/full entrance and mid exit; all Portrait/Backdrop/TextPlate/Owner/Skill rectangles inside viewport and all rows visible. Korean normal and English 480x800 long-list previews rendered/inspected at docs/previews/attacker-link-cuts-ko.png and attacker-cuts-long-en.png. Content log: .godot/clip_content_final.log. No physical phone validation or APK export. Cut fully disappearing before damage is unchanged.

## 2026-10-18: Illustration-first large portrait showcase

The user wants the illustration to dominate, even if the battlefield is obscured. Portraits increased from 230x320 to 340x500 board units. Added a shared dimmer (opacity 0.82) behind both attacker cuts, fading with entrance/exit. Upper-left attacker and lower-right attacker remain; full portrait rectangles align to a 12-unit top/bottom inset independently of the skill-strip position. The upper text strip moved toward the top (Upper Anchor Ratio 0.04) so it does not cover the lower character's face in the inspected preview. Lower strip remains near the bottom (0.70). Both are visible together.

Text column allocation is now independent of art width (Text Column Offset 230), preserving the 208-unit list width rather than squeezing names when enlarging art. Each panel has a dark TextPlate behind the owner/list, above artwork; Owner/Skill labels use a higher z-index so another illustration cannot obscure them. Lists remain simultaneous and the entire showcase still exits before damage. Inspector: Portrait Size, Portrait Top (absolute top inset), Portrait Bottom (bottom inset), Text Column Offset, Backdrop Opacity and anchor ratios. Earlier negative portrait offsets are superseded. No battle/terrain/rules/export changes; no APK generated.

Validation: attacker_link_cuts_test and combat_sequence_test passed. Tests verify the larger size/bounds, diagonal placement, retained list width, dimmer, simultaneous ownership and exit-before-damage. Korean preview docs/previews/attacker-link-cuts-ko.png was rendered and inspected after moving text clear of character faces. Content validation log: .godot/showcase_content.log. Physical device playback remains unverified.

## 2026-10-18: Prevent rock-created invulnerable enemy cells

The user's screenshot showed an enemy in the top-right corner with its only horizontal neighbor blocked by rock. Connectivity alone was insufficient. Random rocks now exclude the outer border, and every candidate is checked for pincer geometry across the entire remaining field. Each free 1x1 cell must retain either an unobstructed opposing pair of adjacent cells or, at a real board corner, both inward adjacent cells, matching PincerRules. This also rejects interior L-shaped blocking that removes both axes. For free 2x2 footprints which could be pincered on an empty board, at least one pincer lane must remain; pre-existing boss-at-corner limitations are not changed by this terrain patch.

Moved the authored fixed Stage 1 rock from (0,3) to interior (2,3); retain one fixed plus four random rocks. Spawn reservations, connectivity, deterministic seed option and wave-persistent layouts remain. Newly generated layouts take effect on battle restart/new play, not as an in-progress relocation. Manual authored obstacles remain under author control. No combat rule/damage/AI changes and no APK export.

Validation: terrain_preview_test passed 100 seeds, each with five rocks and no border rocks, connected floor and preserved spawns. Every free cell was independently checked through actual PincerRules with adjacent allied test units. Explicit screenshot corner and interior cross-blocking fixtures were rejected. These prove geometry, not arbitrary party/job composition or full human campaign balance. Content test log: .godot/pincer_safe_content.log.

## 2026-10-18: All link names listed simultaneously

The user requested listing every active link skill at once instead of cycling them individually. Each attacker cut now renders the complete caster + skill list immediately; legacy announce/page entry points cannot replace the full list. Skill labels wrap without the old two-line cap or ellipsis, and text/plate height follows actual Label line count/height. Font size adapts for longer lists. Panel Width increased to 460 board units for more text space; large portraits and fixed upper-left/lower-right positions remain.

The list stays visible for Link Cut Before Damage + Link Cut Hold plus 0.20s per additional row in the longer list. Then cuts fully fade/slide away before any link damage or recovery. Existing sequential damage execution is unchanged; only the list presentation is simultaneous. No APK export.

Validation: attacker_link_cuts_test and combat_sequence_test passed. Added checks verify multiple named skills are present immediately, page calls do not replace rows, and all list lines fit vertically. Korean 3-row/2-row simultaneous list preview was rendered and inspected at docs/previews/attacker-link-cuts-ko.png. Earlier cycling-name guidance is superseded.

## 2026-10-18: Cut fully exits BEFORE link damage (latest timing)

User clarified that damage must occur after the portrait cut disappears, not while it is displayed. The sequence is now offensive basics and their numbers -> simultaneous attacker cuts enter -> queued caster/skill names cycle on each cut -> reading hold -> fade/slide exit -> actual link damage -> recovery. Each pincer presents its queued damaging/healing skills once; the recovery pass no longer reopens the same cut. Skill rolls/targeting/power remain unchanged.

AttackerLinkCuts exports Exit Duration = 0.20s and tracks actual exit progress. Battle waits until visible is false and exit state is cleared before applying links. Link Cut Hold (0.65s) now holds each skill-name page before exit; Link Cut Before Damage (0.50s) remains the initial reading hold after entry. The existing per-link text lead/spacing remains a short gap during subsequent damage resolution. Pause/live speed affect both entrance and exit. No APK export.

Validation: combat_sequence_test and attacker_link_cuts_test passed. Added checks assert cuts are fully hidden/not exiting before link execution, and that fade-out is visible midway but cleared on completion. Earlier while-cut-damage timing notes are superseded.

## 2026-10-18: Portrait first, link damage afterward

At the user's request the new portrait cut now explicitly precedes link damage. Before a different owner group is presented, prior hit/heal figures finish their remaining lifetime. Then the controller waits for the actual cut entrance progress (AttackerLinkCuts.age >= enter_duration), followed by new Battle > Combat Text > Link Cut Before Damage = 0.50s, before link announcements and their existing text lead/damage. This avoids a wall-clock-only entrance estimate and separates lingering basic damage figures from the link cut. Offensive basic damage remains before the portrait phase. Pausing still suspends the cut/damage sequence; waits respect combat speed. No damage/range/turn rule changes and no APK export.

Validation: combat_sequence_test passed, including added checks that link announcements occur after the visual entrance and reading hold. Existing sequential basics, damage-before-heal, owner identity and no-number-overlap checks also passed.

## 2026-10-18: Slower readable combat text pacing

Following feedback that the compact/two-portrait battle became too fast, Combat Text defaults are now Basic Hit Interval 0.32s (was 0.18), Link Text Lead 0.30s (was 0.12), Link Hit Interval 0.55s (was 0.22), and new Link Cut Hold 0.65s (was hardcoded 0.18). Applies to normal turn resolution and the single-pincer compatibility path. All waits use existing pause/live 1x/2x playback; movement budget, damage, targeting, RNG and phase order are unchanged. These values remain Inspector-editable on Battle > Combat Text. No APK export.

## 2026-10-18: Large diagonal attacker illustrations

The user requested the original large-cut-in feel: first attacker upper-left, second attacker lower-right. AttackerLinkCuts now uses fixed diagonal board-relative anchors instead of following unit positions. Portrait rectangles increased from 140x142 to 230x320 board units, with a -110 vertical offset extending above/below a 100-high strip. First portrait is on the left with text to its right; second portrait is on the right with text to its left. The character illustration is still the attacker, and both appear together when both sides have active links. World-space board scaling keeps the layout proportional on mobile.

Each pincer entry now retains its leader slot, so a lone second-attacker cut remains lower-right rather than becoming the first slot. Directions of entry follow the retained slot. Existing basic/link/recovery order, owner-specific skill text, pause/speed and cleanup are unchanged. Inspector: AttackerLinkCuts > Portrait Size, Portrait Top, Upper/Lower Anchor Ratio; existing panel width/height and slide controls remain. No APK export.

Validation: attacker_link_cuts_test and combat_sequence_test passed; added checks cover diagonal anchors, opposite portrait sides, large size/vertical bounds and second-only placement. Korean screenshot docs/previews/attacker-link-cuts-ko.png was rerendered and visually inspected with both large illustrations. Physical device playback remains unverified.

## 2026-10-18: Simultaneous attacker portrait cuts (clarified design)

The user clarified that LINK presentation must show the ATTACKER's own illustration, not the remote Linker's portrait, and both attackers' cuts must be visible together when both sides have active links. This supersedes the earlier text-only floating-callout design.

Added Battlefield/AttackerLinkCuts (scenes/effects/attacker_link_cuts.tscn) with two real editable instances of attacker_link_panel.tscn. After offensive basics, each pincer builds eligible owner entries from actual rolled link activations and valid targets. One eligible owner shows one cut; two owners show both together. The portrait is owner.definition.full_body (portrait fallback), while text shows owner name and the currently executing Linker name + skill. Initial text lists queued skills. Each strip is positioned near its owner, constrained to the board, separated vertically if they would overlap, and enters from opposite sides. Skill text updates only its assigned owner. Healing text is green. Old full-screen/per-caster SkillCutin is not called for these links, and standalone floating link callouts are no longer spawned by pincer resolution. The old callout asset/tool is retained as history.

Basic damage -> damaging links -> recovery remains globally phased, including multiple pincers. Two cuts coexist while their links resolve; damage/healing numbers remain on actual recipients. Cutins Enabled controls these owner portrait cuts. Cuts share live combat speed, pause with the battlefield, localize live and clear after resolution/restart. Inspector tuning: AttackerLinkCuts root enter duration, slide distance, panel width/height; child Backdrop/Accent/Portrait/Owner/Skill nodes are editable. Existing rules, skill ownership/ranges and terrain/growth remain unchanged. No APK export.

Validation: attacker_link_cuts_test and combat_sequence_test passed. Tests cover one/two panels, attacker-versus-caster portrait identity, owner-specific skill updates, strip separation, pause/speed/language/restart and phased resolution. Korean preview rendered and inspected at docs/previews/attacker-link-cuts-ko.png via tests/tools/preview_attacker_cuts.gd. No physical device playback validation claimed. content_test result is recorded in .godot/attacker_cuts_content.log.

## 2026-10-18: Sequential basics, owner-side link text, recovery last

Applied the user's annotated battle-resolution request. _resolve_turn now prepares pincer plans/one-time activation rolls, resolves all non-healing leader basics, all damaging link activations, then healing basics and healing links, before the existing post-action poison/enemy-phase handling. This global phase order also applies across multiple pincers; Holy leader basics are deferred to recovery. _perform_pincer remains a single-group compatibility/test entry with the same order. Existing targeting, leader/Linker ownership, eligibility, skill slot gates, damage formulas and separate Holy overlap zones remain. Phase ordering changes RNG consumption order when multiple pincers/healing are mixed; no promise of identical historical random outcomes. Dead targets are excluded before each action. Existing early wave-clear behavior remains; no new DoT skill system was added.

Two offensive leader basics use short sequential beats (Battle > Combat Text > Basic Hit Interval default 0.18s). Link portrait cut-ins are no longer invoked by allied pincer resolution. Each activation instead creates scenes/effects/link_callout.tscn near its actual assigned Attacker: small owner LINK line and caster + skill name, localized via GameText. Each owner has an independent rising stack capped at three live rows; nearby opposite-owner panels receive a vertical separation. Rectangles are horizontally clamped to board bounds. Individual target damage/heal numbers remain over recipients. New same-recipient numbers push earlier figures upward (Effects > Number Stack Gap 48), preventing the previous alternating offsets from overlapping successive hits.

Editable presentation: scripts/effects/link_callout.gd and scenes/effects/link_callout.tscn (Plate, Owner, Skill); Effects > Link Callout Scene; Battle > Combat Text > Link Text Lead (0.12s), Link Hit Interval (0.22s). Callouts use the shared body font, preserve translated caster/skill labels, pause with the battlefield, follow live 1x/2x and clear with other effects on restart. The retained SkillCutin scene is available for non-link/boss/debug presentation. No APK export, wave/terrain/start/save changes.

Validation passed: combat_sequence_test (new: two basics before link damage/recovery, owner identity, no link cutin with Cutins Enabled on, independent stacks, number separation, speed/cleanup and global multi-pincer recovery order); basic_attack_test (413 checks); link_one_test (412 checks); target_pulse_test; pause_log_test; content_test. Korean world-space text preview was rendered and inspected at docs/previews/combat-text-ko.png via tests/tools/preview_combat_text.gd. This verifies placement/readability in a controlled scene; physical phone feel and player preference still need review.

## 2026-10-18: Approved A typography installed

User approved the recommended classic-fantasy headings plus readable sans-serif body. Runtime fonts are now bundled Pretendard Regular for descriptions/buttons/HP/turn counters/damage/timer, with Noto Sans KR retained as the fallback. The shared heading_font.tres uses Cinzel weight 600 for Latin and Noto Serif KR weight 600 for Hangul fallback. Applied as editable scene font overrides to battle brand/stage title, details toolbar/unit name/skill heading, pause/help headings and skill cut-in name/skill. No dependence on an OS SystemFont remains in these themes. Body theme and details theme both use body_font.tres. Existing font sizes, colors, battle/terrain/start/save rules remain.

Original font binaries were copied from the approved study to assets/fonts. Original OFL/copyright files for the three added families are in assets/fonts/licenses; export_presets.cfg includes assets/fonts/licenses/*.txt for future manual exports. No APK was built. The large Noto Serif KR source font is retained unmodified; APK/font import size optimization is not part of this change. Current runtime font resources are assets/ui/themes/{body_font,heading_font}.tres; original study remains under docs/font_studies/2026-10-18 as design history.

Validation: typography_test and localization_test passed. Typography checks actual resource assignments, Korean/numeric coverage, runtime language switching, unit HP/timer/body roles, headings and license presence. Korean cut-in and English details screens were rendered and inspected (docs/previews/preview-cutin-ko.png and unit-details-live-en.png). No physical Android font validation or export claimed. content_test and unit_details_layout_test also passed (four applicable suites total).

## 2026-10-18: Font comparison proposal (not applied)

The user requested commercially usable free Korean/English font options and visual samples. Official binaries and OFL 1.1 licenses for Pretendard, SUIT, Noto Serif KR, Cinzel, Rajdhani, Gowun Batang and Lora are saved only under docs/font_studies/2026-10-18. Three real-font UI specimens: A classic fantasy (Noto Serif KR/Cinzel headings, Pretendard body); B clean combat (Pretendard/Rajdhani); C soft narrative (Gowun Batang/Lora headings, SUIT body). font-comparison.png and font-option-A/B/C.png were rendered with Pillow and visually checked; sample Hangul/numeral cmap checks passed. README, manifest, original licenses and reproducible render script are included. Current runtime fonts/themes remain unchanged; no APK export or OS font installation. Wait for the user's direction before applying a family. Preview rendering is not Godot/device font validation.

## 2026-10-18: Raised rocks only, randomized Stage 1

Removed water/forest/swamp/lava references from Stage 1; their unreferenced art/resources are retained for future exploration. Stage 1 now deploys the original rock at (0,3) plus four random rocks, five total. A new layout is generated on battle restart (including retry/boss practice) using a dedicated RNG; regular wave changes keep the layout. Shared TerrainPlacement Resources are never mutated. Positive StageDefinition.terrain_seed reproduces layouts; zero randomizes. Inspector: Stage 1 > Random Rocks > Random Rock Count, Random Rock Template, Terrain Seed.

TerrainLayout reserves all allied start cells and every authored enemy footprint across all five waves, including the 2x2 boss. Candidates exclude manual obstacles and existing placements. Each added rock must preserve four-direction connectivity of all remaining walkable cells. This prevents isolated free pockets, but does not prove human tactical balance or full boss movement freedom. Layout randomness is independent of battle combat RNG/Undo.

Terrain visuals now instantiate scenes/board/terrain_piece.tscn with editable Shadow, Side, Face and Surface nodes. This reuses the unit rounded-portrait and chip-surface shaders with a dark side, contact shadow, rounded corners and directional rim/sheen. scripts/board/terrain_piece.gd exposes thickness, shadow size/opacity and corner radius. Board > Terrain Piece Scene selects the reusable presentation. Original artwork was not regenerated or repainted.

Validation: terrain_preview_test passed, including 40 reproducible seeds, five rocks, varied layouts, connected walkable cells, reserved party/all-wave boss spawns and stage cleanup; content_test passed; drag_test passed 27 checks. Drag fixtures explicitly clear authored terrain before applying their own obstacle cases. Korean screenshot docs/previews/preview-ko.png was rendered/inspected. No APK was built; user exports manually.

## 2026-10-18: Five terrain sample tiles in legacy Stage 1

The user chose to continue the original pincer/link battle, abandoning the separate tactical trial. This project is D:/GodotGames/tarra-like. A generated terrain concept sheet is now installed at assets/art/terrain/terrain_samples_v1.png. Five Inspector-editable TerrainPlacement Resources under data/terrain/stage_001 reference AtlasTexture regions of the unmodified sheet (rock, water, forest, swamp, lava). Art provenance/prompt notes: docs/art/terrain_samples/README.md.

StageDefinition now exports Terrain Preview > Terrain. Stage 001 references all five placements: zero-based row 3, rock column 0, water 2, forest 3, swamp 4, lava 5. This deliberately puts the samples in one visible demonstration row, leaving column 1 open. All five persist across Stage 1's five waves. Other stages have no sample terrain. Board/Terrain is a real layer containing TextureRects behind units and telegraphs; cell positions/size follow the board. Stage terrain applies on restart/stage change before spawning. Terrain-owned blocking is removed when the stage changes; existing manual blocked cells are preserved.

This is a visual/placement trial, not the full terrain damage system. Rock blocks player/enemy movement and pincer/link paths via the existing blocked_cells logic. Water/forest/swamp/lava remain passable with no elemental multipliers, periodic lava damage or special status effects yet. Existing party size, enemy countdowns, original battle rules, progress, start options and audio remain unchanged. No APK or source ZIP was built; the user handles exports.

Validation: terrain_preview_test, content_test and drag_test (27 checks) passed. New terrain tests verify five visible types, rock blocking and drag rejection, four passable types, all five wave entries including boss footprint, stage-two removal and preservation of manual obstacles. Korean Stage 1 was rendered and visually inspected at docs/previews/preview-ko.png; all five tiles are visible. No physical Android or full human campaign validation claimed.

Updated: 2026-10-17 (Asia/Seoul). This file is the entry point for continuing on another computer.

## Latest source review (2026-10-17)

This is a documentation refresh against the installed source, not a new gameplay implementation. Preserve the October 16 progression, redesigned art, raised chips, localization and approved unit-details implementation. Do not revert to the older single-stage/no-growth/proposal-only state.

- The campaign lists stages 001-005 and contains 23 authored wave Resources. Thirty stages remains a future target.
- Corrected the stale stage-3/wave-4 entry guidance against the saved scene and inherited script defaults, listed below. Launch/gameplay/save settings were not changed.
- There are 32 regression scripts on disk. Earlier full and targeted results below are historical evidence; no new tests were run for this documentation-only refresh.
- Keep 18 redesigned character illustrations and full-body cut-ins, ivory allied/dark enemy raised chips, recessed HP gauges and the implemented interactive unit-details screen. Earlier translucent-card-only and proposal-only history is superseded.
- Player Battle Log UI is removed; internal diagnostics remain. Conversation stays Korean, source strings/comments/docs English, runtime text English/Korean.
- Existing ZIPs and manifest hashes describe earlier snapshots. Updating Markdown does not rebuild archives. Regenerate a newly named ZIP before transferring current source.

## Read first

Communicate with the user in Korean. Keep source strings, comments and documentation in English; runtime text supports English/Korean. Read AGENTS.md, docs/PROJECT_HANDOFF.md (newest entries first), README.md, docs/EDITOR_GUIDE.md, docs/TERRA_RULES.md and docs/ARCHITECTURE.md before extending. Older one-stage/no-growth/old-art/proposal-only notes are historical.

## Current project and launch settings

- Godot 4.7.2 standard, GL Compatibility. Open project.godot, let imports finish, then F5.
- Five authored stages, 23 waves, six deployed allies, seven ordinary enemy types and five bosses. Target 30 stages is future scope; do not expose unauthored stages or duplicate battle scenes.
- Reuse scenes/battle/battle.tscn; stage/wave content remains Resources under data/stages.
- IMPORTANT: verified on 2026-10-17: the saved Battle scene overrides Resume Campaign = false. Stage Number = 1, Start Wave = 1, Test Party Level = 0, Progression Enabled = true and Advanced AI Enabled = true inherit controller defaults without scene overrides. F5 enters stage 1/wave 1 using saved levels; automatic first-uncleared-stage resume is currently disabled. The previous stage-3/wave-4 handoff is stale. No launch settings were changed during this documentation update.
- For normal saved progression, enable Resume Campaign and leave Test Party Level = 0. Runtime chooses the first uncleared authored stage at wave 1. All five cleared: replay stage 5. Existing saved XP remains; in-progress wave/HP/positions are not restored.
- For direct testing, disable Resume Campaign and set Stage Number / Start Wave. Boss entries: 1/5, 2/5, 3/4, 4/4, 5/5. A positive Test Party Level supplies an isolated level and disables XP awards/saving; it also bypasses resume. Keep Advanced AI Enabled on for production behavior.

## Implemented work through 2026-10-16

### Campaign, growth, AI and controls

- Stages 1-5 and their different backgrounds are authored. Six heroes earn saved EXP and learn full-line link 2 at level 4; cap 30. XP remains after defeat/retry, as the user explicitly chose. Next Stage advances after victory.
- Link 2 uses full vertical/horizontal/cross lines from the assigned Attacker. Ordinary enemies use role-aware movement/healing; bosses use telegraphed attacks, finite poison, collision-safe pushes, repositioning and capped summons with unique IDs/delayed first action.
- Player Battle Log is removed; internal diagnostic recording remains. Options is tab 0, Help tab 1.
- English/Korean selection persists independently of audio. Music/SFX routing was repaired and actual graphical audio output was checked. Stage/wave testing is Inspector-based, not an Options selector.
- First-uncleared-stage resume was added using existing permanent clear keys and the existing version-1 save.
- Rules, tuning and boundaries: docs/FIVE_STAGE_GUIDE.md; benchmark evidence: docs/campaign_balance_results.json.

### Character redesign — 18 production illustrations

The earlier expansion characters were rejected as insufficiently different. The user supplied two Pinterest references, which were opened and visually inspected:
- https://kr.pinterest.com/ronbbang/%ED%85%8C%EB%9D%BC%EB%B0%B0%ED%8B%80/
- https://kr.pinterest.com/search/pins/?q=terra%20battle&rs=typed

All six allies, seven ordinary enemies and five bosses were newly generated as original designs with clean linework, distinct silhouettes, asymmetric equipment and expressive poses. Production PNGs: assets/art/characters_v2. Existing UnitDefinition files under data/units point Full Body and individually adjusted Portrait AtlasTexture crops to the new images. Full-body skill cut-ins use the same character. Old assets/art/expansion character images remain for rollback; stage backgrounds were retained.

Editing/provenance/prompts/hashes: docs/art/character_redesign/README.md and manifest.json. Reference thumbnails are not runtime game assets.

### Thin raised chips, team colors and recessed HP gauges

The user approved the raised-piece appearance, then requested ivory allies while explicitly retaining dark enemies.

- Shared scene: scenes/units/unit.tscn; controller: scripts/units/unit_view.gd.
- Editable Visuals/ChipBase / ChipEdge / ChipSurface add a translucent face, thin lower lip and directional reflection above a stronger offset shadow. Keep Frame Border Width = 0; avoid thick frames.
- Unit > Thin Chip Surface: Ally Chip Tint / Ally Chip Edge Tint control ivory allies. Chip Tint / Chip Edge Tint retain dark enemies. Thickness, rim, sheen and shadow are independently editable.
- HP now sits in Visuals/HealthGroove, a recessed capsule track with dark inner well and a lit lower lip. Live allied HP stays green; enemy HP stays red.
- Unit > Health Gauge exposes groove padding/well/lip. Shaders: assets/shaders/chip_surface.gdshader and health_groove.gdshader.
- Character alpha, full-body cut-ins, movement and combat rules were preserved.

### Approved unit details design — IMPLEMENTED

The user requested a preview and then explicitly approved applying it. The generated concept is now a real interactive Godot scene, not a flat screenshot.

- Scene: scenes/ui/unit_details.tscn; controller: scripts/ui/unit_details.gd.
- Full-body character and sanctuary background at left. Actual identity, level/EXP, five selectable stats and basic/link/boss actions at right. Fixed selected-item explanation below, with its own scrolling.
- Ability/stat taps change the lower explanation. Locked skills remain inspectable and show their learning level. Language changes preserve the chosen stat/action/exact skill slot.
- Enemy EXP is hidden. EXP values come from actual progression thresholds; mock proposal values are not hardcoded.
- Top close, footer Back to Battle and Escape work. Existing long-press/right-click inspection entry remains. CanvasLayer 45 covers pause/speed controls at layer 40.
- Root Design Size / Screen Margin fit the sheet to portrait viewports. All backgrounds, controls, decorations and text remain editable nodes/Resources.
- Theme: assets/ui/themes/details_theme.tres. Background/decorations: assets/ui/details/sanctuary.png, corner.svg, sigil.svg. Source English and new Korean translations are in assets/localization/ko.po.
- Authoritative implementation/editing notes: docs/ui/unit_details_implementation.md. Exact generated background prompt: docs/ui/unit_details_background_prompt.txt.
- Original proposal: docs/ui/unit_details_concept.md and docs/previews/unit-details-concept-ivory.png; proposal-only status is superseded.

## Rules to preserve

- At most six deployed allies; an owned roster is separate. Do not mutate shared definitions with owned XP/equipment/save state. Preserve permanent keys and .uid files.
- Direct pincer units are Attackers. Other connected allies are Linkers. Count Linkers separately per owning Attacker: 1 unlocks slot 1; 2 unlock slots 1-2; 3+ unlock all three. Empty straight cells do not block links; enemies do. Remote Linkers do not perform basic actions.
- Basic actions are centered on the acting unit. Weapon cycle: Sword > Axe > Bow > Sword; magic cycle: Lightning > Water > Fire > Lightning; advantage x1.5, disadvantage x0.5; Holy is neutral. Existing Holy overlapping zones apply separately.
- Keep smooth pointer following, no movement trail, continuous-wave allied positions, readable cut-ins, six-second movement, pause and 1x/2x.
- Keep editable scenes/instances/exported properties/content Resources. Fix warnings at their causes. Do not present recruitment, equipment, duplicate-owned-unit inventory or all 30 stages as implemented.

## Actual validation and remaining limits

The earlier five-stage expansion received a full 29-suite pass. Later changes received targeted validation, not a new full 32-suite run:
- Resume: campaign_resume_test, progression_test, start_wave_test, content_test, expansion_test passed.
- Character art: character_art_test, content_test, landscape_test, party_roles_test, mobile_cards_test, inspection_test, expansion_test passed.
- Chip/gauge refinements: landscape_test, unit_reload_test, mobile_cards_test, content_test passed.
- Final unit-details UI: unit_details_layout_test, inspection_test (23 checks), localization_test, content_library_test (116 checks), content_test, party_roles_test passed. Final content/layout reruns also passed.
- Layout coverage includes 720x1080, 720x1560, 900x1280 and 480x800; graphical Korean/English, boss and selected-stat screens were inspected.
- Tests now explicitly set fixture entry waves where necessary instead of inheriting an author's saved boss-test wave.
- Successful runs have no project script/shader errors/warnings; the existing Windows root-certificate-store startup message remains an environment issue.
- Human balance feedback and real Android/exported-APK validation remain necessary. Controlled offense benchmarks exclude enemy turns and are not a completed human playthrough.

Useful graphical previews (optional generated files, excluded by the ZIP script):
- docs/previews/character-redesign-allies.png / character-redesign-all.png
- docs/previews/stage-1-boss-gauge.png
- docs/previews/unit-details-live-ko.png / unit-details-live-en.png
- docs/previews/unit-details-live-ko-boss.png / unit-details-live-ko-stat.png

Preview tools: tests/tools/preview_character_redesign.gd, preview_expansion.gd (--partial-hp), preview_unit_details.gd (--english / --boss / --stat=MATK).

## Moving to another computer

Copy the CURRENT updated project source, not just this Markdown file. Include project.godot, AGENTS.md, README.md, CONTINUE_HERE.md and the addons/assets/data/docs/scenes/scripts/tests folders, including fonts/licenses, source imports and .uid files. Exclude .godot, build caches and signing material. Tests/docs use .gdignore for the source asset browser but must stay on disk.

IMPORTANT: transfer/TarraChronicle_20261016_5stages.zip was built on 2026-10-16 at 11:55 and does NOT contain the later resume, Pinterest redesign, chip/gauge or approved information-window work. Older ZIPs are also stale. This handoff update does not rebuild or upload a ZIP. tests/tools/create_transfer.ps1 can create a new archive with an explicitly new filename if requested; never replace current source with an older archive.

Runtime progress is separate from source: campaign_progress_v1.json (XP/clears), preferences.cfg (language) and audio_settings.cfg (audio) live under user://. On a normal Windows installation, use Godot's Open User Data Folder (project name Tarra Chronicle) to locate/copy these files separately if saved progress/settings must continue. Source ZIPs do not contain them. Tests used isolated profiles; do not copy validation profiles as the player's actual save.

On the destination computer, import project.godot with Godot 4.7.2 standard, let imports complete, verify the saved Inspector entry above, then run tests/regression/content_test.gd and relevant regressions before extending. Preview files can be regenerated. Local machine executables/tools and complete chat history are not transferred by the project backup.

Suggested next-chat instruction: Read CONTINUE_HERE.md and the newest docs/PROJECT_HANDOFF.md entries, confirm the current Inspector entry and source/art/UI state, then continue from the user's next requested change.

## Ready-to-use next-chat prompt

> Continue Tarra Chronicle from this extracted project folder. Read AGENTS.md, CONTINUE_HERE.md, docs/TRANSFER_STATUS.md and the newest docs/PROJECT_HANDOFF.md sections first, then README.md, docs/EDITOR_GUIDE.md, docs/TERRA_RULES.md, docs/ARCHITECTURE.md, docs/FIVE_STAGE_GUIDE.md and docs/ui/unit_details_implementation.md. Communicate in Korean; keep source strings/comments/docs English and preserve English/Korean runtime localization. Verify the actual Battle Inspector entry before running: this source has Resume Campaign off and inherited stage 1/wave 1 defaults. Preserve five stages/23 waves, saved growth, level-4 link 2, tactical AI/bosses, redesigned art, ivory ally/dark enemy chips, recessed HP and the implemented interactive details screen. Historical instructions may be superseded. Do not reset launch options or user progress without a request. Ask for the next intended change if no task is provided.


## Audio draft installed for in-game trial (2026-10-17)

The user requested applying draft 01. The full 64-second Glassbound March now loops on Battle/Audio/Music from assets/audio/bgm/glassbound_march.wav. Twelve individual effects in assets/audio/sfx are connected to movement, link activation, weapon/element attacks, healing, bosses and UI through editable Audio/Effects players. Music/SFX settings persist; combat sounds pause, UI sounds remain available, and a same-effect cooldown limits multi-target stacking. The previous BGM is retained for rollback. The reference MP3 is not a game asset.

Eight applicable suites passed, including a new audio asset/event test. Graphics/audio runs measured actual music/effect output, slider attenuation and mute. This is technical verification, not direct listening/aesthetic validation or Android testing. No gameplay/progression/start options changed. Original draft previews/source/analysis notes remain in docs/audio_drafts/2026-10-17; their pre-installation README/ZIP describes the earlier listening package, while assets/audio is the installed source of truth. Existing project-transfer archives are stale and must be rebuilt for this revision.

## Android export now configured (2026-10-17)

export_presets.cfg now contains the Android preset. ETC2/ASTC imports are enabled in project.godot. A real signed debug build succeeded at builds/TarraChronicle-debug.apk (about 165 MB), with the new BGM and all 12 effects verified inside. Package com.krjus.tarrachronicle; arm64-v8a; min SDK 24 / target 36; standard export without Gradle. This is for testing, not store release. Phone installation/execution/audio remain unverified.

Open Project > Export > Android, keep Export With Debug for a test APK, and choose an output path. If an already-open editor does not show the newly added preset, reopen the project. On a different PC install matching Godot 4.7.2 export templates and configure Android SDK/JDK locally; signing keys are not transferred. tests/tools/create_transfer.ps1 now includes the preset; old source ZIPs still lack this revision and must be regenerated. Never package the debug key or passwords.


## Latest APK installation fix (2026-10-17)

The root Tarra Chronicle.apk left by a failed release export was unsigned and failed apksigner verification; do not use that old transferred/downloaded copy. A new verified signed debug artifact is builds/TarraChronicle-test-v2.apk, package com.krjus.tarrachronicle, version 0.1.1/code 2. It also replaces the root APK after verification. The failed file is preserved only in .godot/failed_exports with .apk.bad suffix. Source ZIPs are still older. GUI exports need Export With Debug checked; test-script helper tests/tools/export_android_debug.ps1 enforces --export-debug and apksigner verification with explicit local tool paths. Current arm64-v8a / min SDK 24 / target 36 settings remain; no USB phone was attached and actual device installation is unverified. If the correctly signed file still fails, obtain the device model or Android install error code before changing compatibility or user data.


## Latest Android touch update (2026-10-17)

Install builds/TarraChronicle-touch-v3.apk (0.1.2/code 3), not older v2 exports, to test this revision. The 1x/2x button now handles native screen touches with duplicate touch/mouse protection. Held units track the constrained pointer immediately (Unit > Movement Feel > Direct Drag Tracking), while displaced units remain eased. Active-drag input accumulation is temporarily disabled/restored and emulated mouse events cannot duplicate battle gestures. Combat waits react to live speed changes and pause; six-second dragging and music are unchanged. Ten targeted suites passed, including viewport touch dispatch in headless/graphical modes; APK signature and ZIP integrity passed. Physical Android behavior/latency is not yet confirmed. Root APK matches this v3 build; source ZIPs remain older. Preserve these changes when continuing on another PC.


## Latest movement gauge UI (2026-10-17)

The movement timer now uses the same recessed capsule styling as unit HP, with a round remaining-seconds dial to the LEFT of the bar. Numbers use ceiling whole seconds, bar fill remains continuous, busy is an ellipsis/empty bar and finished is 0/empty. Existing MoveTimer/TimerText nodes remain; TimerGroove/TimerDial and their local materials are editable. Status row stays above the board. Six affected suites passed and a Korean graphical preview was checked. New Android build: builds/TarraChronicle-gauge-v4.apk, version 0.1.3/code 4, same package, signed/ZIP verified. Root APK matches v4. Native touch/direct-drag improvements from v3 remain. Phone review and source-ZIP regeneration are still pending.
