# Current allied link skills — 2026-10-22

This supersedes earlier Mage Link3=None and Cleric full-cross Link3 notes. Six deployed characters each have three authored skills. Learned slots activate cumulatively with1/2/3 Linkers on the SAME Attacker side; buying a slot does not bypass the formation condition. Link1 starts learned. Link2/3 each require three fragments for that unit/skill. Twelve purchases of complete skills /36 fragments are now possible, versus the earlier10/30. Existing economy keys, XP, gold and ownership are preserved; newly added Mage Link3 skills start unlearned in existing economy saves.

All listed attack/heal areas are centered on the assigned Attacker, unless specified. Damage power stays1.0; healing MATK multiplier stays1.0/cap700. Link2 bonuses belong to their caster for that pincer and modify the appropriate basic and link damage; they never modify the other attack stat or become permanent level growth.

| Character | Link1 | Link2 | Link3 |
| --- | --- | --- | --- |
| Kain / Sword | Physical,2 cells each up/down | Caster ATK+10% | Physical, full-height3-column strip |
| Lena / Axe | Physical,2 cells each left/right | Caster ATK+10% | Physical, full-width3-row strip |
| Erin / Bow | Physical,1 cell each in four cardinal directions | Caster ATK+5% | Physical, full cardinal cross |
| Lucian / Fire Mage | Fire magic,3x3 square | Caster MATK+5% | Inferno Cross, fire magic full cardinal cross |
| Garr / Water Mage | Water magic,3x3 square | Caster MATK+5% | Tidal Cross, water magic full cardinal cross |
| Walter / Cleric | Heal central Attacker AND allies1 cell each in four cardinal directions | Convert caster's link healing to equal-total3-tick recovery | Radiant Blessing, heal ALL living allied units anywhere, including caster and Attackers |

Kain/Lena strips include side-lane cells in the origin row/column but exclude the exact Attacker cell. They clip at board edges and multi-cell enemy footprints are hit once. Offensive full cardinal crosses exclude their origin. Cleric Link1 includes its central Attacker; this also applies to its Link2 regeneration. Mage Link1 retains its complete3x3 targeting; attack VFX exclude the two Attackers' footprints as before. Cleric Link3 does not revive defeated allies or heal enemies. When Cleric Link2 is active, both Link1 and Link3 recovery become separate3-tick pools; his basic recovery remains immediate.

## Link3 presentation

The existing FireScreenEffect node/scene/script remain in place to preserve references. It now selects six textures and is enabled only through actual learned third-slot activations: silver vertical slashes, amber horizontal cleaves, gold arrow volley, old fire, new water and green healing. There is no large presentation for Link1/2 or enemy actions. Ordinary local skill VFX continue.

Enabled=true; duration1.05s; contact_time0.48s; coverage0.32; softness2.5. The shader uses softened sampling, reduced saturation, gentle directional drift, mild0.85→1.12 scale and fade-in/out in place of the original0.23→1.85 zoom. Inspector exports control opacity, blur, timing and textures. Presentation contact precedes damage; completion waits keep overlays from stacking. The same kind plays at most once per player resolution (different kinds remain distinct); every skill damage/heal activation is still processed. Speed1x/2x/3x applies to presentation, and pause freezes progress. Restart/undo/reset clear the overlay and sequence gates. CanvasLayer is mouse-transparent and below menus.

New built-in image_gen assets: assets/art/effects/ultimate_20261022/{sword,axe,bow,water,heal}.png. Each is1024x1536 RGBA with real alpha; they were copied into the project, preserving source outputs. Fire reuses assets/art/effects/fire_engulf_v1.png. Exact prompts, source paths and hashes: art/ultimate_20261022_manifest.json. No external downloads, services or image-generation API credentials used. Actual OpenGL captures: previews/ultimate-{kain,lena,erin,lucian,guard,sera}-soft.png. These show actual compositing, not Android performance or temporal human acceptance.

## Tutorial buttons

TutorialOverlay now has matching72px touch-height buttons,24px type, full borders in normal/hover/pressed/disabled states, rounded corners and16px horizontal/12px vertical content padding. The next button still remains disabled until the exercise is completed, but retains its complete dim border. Panel height is derived from actual minimum content height, and battlefield reservation follows it. Language/lesson/completion refreshes request layout. Existing tutorial rules and progress are unchanged.

Before editing, tutorial_layout_test reproduced150 failed mobile sizing/border checks; after, all five locales, three portrait aspect sizes, first/final lessons and both completion states pass. Actual Korean OpenGL screenshot: previews/tutorial-buttons-ko.png. No physical Android test performed.

## Validation and limitations

Final12 suites PASS: ultimate_vfx_test, fire_screen_test, role_links_test, mage_link3_test, link_magic_vfx_test, link_weapon_vfx_test, camp_economy_test, range_preview_test, inspection_test, tutorial_layout_test, campaign_flow_test, content_test. Evidence: .godot/validation/checks-20261022-102026-496/results.json. Includes three-lane exact coverage/corner clipping/large-footprint dedup, Mage purchase/learning caps/real damage, Cleric all-living targeting and real remote/self recovery, six texture mappings/dedup and visual-toggle combat-log parity. Fire test verifies live speed and pause. Five-language name/range translations are present. Earlier localization/extra-languages suites also passed before final VFX changes. Actual import/render logs contain only the exact known Windows root-certificate diagnostic.

The previous completion simulation was run BEFORE these skill additions/range changes: its30-fragment completion and8–17h estimate are historical, not validation of the current36-fragment rules or updated strength/presentation duration. completion_simulation.gd now derives its target from actual purchasable slots; a new full run was not requested/performed in this change. At level1, buying all new slots now has an8,100G minimum rather than6,480G; actual prices still grow with each selected ally's level. Human balance, effect preference and Android GPU/frame cost remain unverified. No APK rebuilt.
