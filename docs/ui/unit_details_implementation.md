# Unit details implementation — 2026-10-16

The user approved the ivory/gold proposal. It is now an interactive Godot scene, not the generated concept image displayed as a single flat interface.

## Editable sources

- Scene: scenes/ui/unit_details.tscn, reused for allies, ordinary enemies and bosses.
- Controller: scripts/ui/unit_details.gd. Existing inspection entry/close hooks and gameplay pause behavior remain.
- Theme: assets/ui/themes/details_theme.tres, with bundled Korean font, explicit readable weight, dark text, ivory buttons and lavender selection.
- Scenery: assets/ui/details/sanctuary.png, a new original background-only image generated with built-in image_gen. Prompt: unit_details_background_prompt.txt. Source: C:/Users/krjus/.codex/generated_images/01a13938-2476-77a2-9b0a-884ebee20fa2/exec-ca5e7723-d452-40c2-a509-777346e4f41d.png.
- Editable vector decoration: assets/ui/details/corner.svg and sigil.svg.
- Translations: assets/localization/ko.po. Authored source strings remain English.

The root exports Design Size (688x1048) and Screen Margin (16). The sheet uniformly fits and centers within the current viewport; controls remain real editable nodes. The conceptual portrait layout is preserved across tested portrait viewport sizes, rather than changing to an unrelated layout.

## Scene layout and behavior

Screen/Sheet/Margin/Content contains Toolbar, Header, Stats, SkillsScroll, SkillInfo and Footer. Header/Scenery is the sanctuary backdrop; Header/Portrait displays the definition's full_body with portrait fallback, keeping the full illustration visible. Header/Identity shows live name, allegiance/role/footprint, weapon/element, level and EXP. Enemy EXP is hidden; max-level allies display the maximum-level state. The EXP bar uses the actual current level's XP interval and clamps its value without changing save data.

Stats contains five full-row buttons plus live HP/ATK/DEF/MATK/MDEF values. Tapping a row fills the lower explanation panel and highlights the stat. SkillsScroll independently scrolls basic/boss actions and managed link slots. Slot 2 shows its learning level when locked but remains inspectable; None slots are also inspectable. Selection is identified by slot as well as skill reference so repeated None resources do not highlight multiple slots.

SkillInfo is fixed below both columns, with a role emblem and independently scrollable explanation. Existing detailed skill conditions, Holy overlap rules and deferred enemy link activation text remain. Both the top close button and Back to Battle close the sheet; Escape/right-click/long-press inspection entry behavior is preserved. The sheet's CanvasLayer is above the pause/speed button layer, preventing those controls from covering its title or close button.

Open-sheet language changes preserve the selected stat, exact link slot or special action and skill-list scroll offset. Opening the sheet or inspecting locked skills does not move units, consume a turn, award XP or modify content Resources.

## Verification

Passed targeted suites: unit_details_layout_test, inspection_test (23 checks), localization_test, content_library_test (116 checks), content_test and party_roles_test. The layout test covers 720x1080, 720x1560, 900x1280 and 480x800, full-body references, column separation, fixed description area, actual EXP threshold, stat selection/localization, locked-skill inspection/selection retention, enemy EXP, boss art and both close controls. The localization fixture now explicitly starts wave 1 instead of inheriting the author's saved boss-entry wave.

Actual graphical Godot previews, including final readable font treatment, were inspected at docs/previews/unit-details-live-ko.png, unit-details-live-en.png, unit-details-live-ko-boss.png and unit-details-live-ko-stat.png. Successful logs contain no project script/shader warnings/errors; the environment root-certificate-store startup message remains. No full-suite rerun or exported Android validation is claimed.

Regenerate previews with tests/tools/preview_unit_details.gd; optional arguments are --english, --boss and --stat=MATK. These use isolated preview state and do not alter normal campaign saves. The earlier generated concept remains a reference, not a claim of pixel-identical implementation.
