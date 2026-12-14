# Runtime localization

## Active languages (2026-10-21)

English (en), Korean (ko), Traditional Chinese (zh_TW), Spanish (es) and Brazilian Portuguese (pt_BR) are available. Pause > Options has five native-name choices; the title language button cycles through the same five. Selection applies immediately and persists in user://preferences.cfg. No progression reset or combat restart is required.

Each new catalog contains all 482 existing English lookup keys, including skills, tutorial and story. Edit assets/localization/{ko,zh_TW,es,pt_BR}.po as standard gettext files. New content requires explicit translations in every catalog; it is not translated automatically. Preserve ordered format tokens and permanent content keys.

The initial three-language authoring data is docs/localization/extra_languages_20261021.tsv, indexed against source_keys_20261021.json. Run Python tests/tools/build_extra_translations.py to regenerate the three PO files after editing that table. Direct PO edits must also be mirrored into the table before rebuilding. The builder intentionally rejects changed English keys, missing rows and reordered formatting tokens; update the reviewed snapshot/table together when adding content. No network translator is contacted.

NotoSansTC.ttf is bundled under the SIL Open Font License; license: assets/fonts/licenses/NotoSansTC-OFL.txt. Source: https://github.com/google/fonts/tree/main/ofl/notosanstc (2026-10-21). SHA256: 864727d210d54f2537bbe23b3a839436c3992af72de9322af5270897246bd44f. Shared font fallbacks retain Korean first and Traditional Chinese second; Latin accents use the existing body font. No system font installation is required.

Run extra_languages_test and localization_test with tests/run_checks.ps1. The new test checks all catalog entries, glyph coverage, preference reload, selectors, inspection and battle-state/RNG preservation. tests/tools/preview_extra_languages.gd renders all three locales and checks the bottom button across every authored story page. Final five-suite evidence: .godot/validation/checks-20261021-152357-388/results.json. Actual desktop previews: docs/previews/locale-*.png; story layout reports zero overflows. Native-speaker proofreading and Android-device rendering remain pending. Earlier sections below describe the original Korean integration and historical preview workflow.

Current expansion note: the player Battle Log/Copy Log controls are removed. Only the internal diagnostic formatter remains for tests/debugging. Pause tab indices are now Options 0 and Help 1. New stage/unit/boss/skill/growth messages are in the same ko.po file.

Open Pause (II / Esc), select Options, then choose English or 한국어. Menus and visible presentation change immediately. The preference is saved in `user://preferences.cfg` and restored on the next launch. English is the initial default. Audio preferences keep their separate file; this is an interface preference, not a progression save.

## Translation authoring

The standard Godot translation file is `assets/localization/ko.po`, registered under Project Settings > Localization > Translations. Each `msgid` is the English source string and `msgstr` is its Korean translation. Edit it in a text editor or gettext editor. No custom generator or online translation service is needed. See [Godot gettext documentation](https://docs.godotengine.org/en/stable/tutorials/i18n/localization_using_gettext.html).

Preserve format placeholders (`%s`, `%d`, `%.1f`, `%%`) and their order, including spaces/newlines where text is joined. Keep permanent unit/skill/stage keys, node names, filenames and source data in English. An authored display name missing from the translation file falls back to that English text; new content is not translated automatically. Add a matching message entry when authoring new names and titles. Both Korean and English versions use the same Resources and battle state.

Static scene Controls use Godot translation. Runtime strings translate templates before inserting numbers or names; static rule-description helpers use GameText. LanguageSettings emits a presentation refresh signal for the pause log, open inspection and active cut-in. The inspection refresh rebuilds descriptions from current models and preserves the selected skill/action. New dynamic screens should follow that pattern without restarting combat or consuming RNG.

Readable battle logs are generated from the same English structured events using the selected locale, so previous entries can change languages and Copy Battle Log matches the visible language. On-disk diagnostic records retain English event names, source data and formulas. Editor-plugin/Inspector labels, code comments and documentation remain English.

## Korean font

`assets/fonts/NotoSansKR.ttf` is bundled as a fallback in the shared battle theme, through a FontVariation with weight 450. It covers the Korean text independently of machine-installed fonts. Existing English font preferences remain. Keep `assets/fonts/OFL.txt` beside the font when packaging.

Source: [Google Fonts Noto Sans KR](https://github.com/google/fonts/tree/main/ofl/notosanskr), fetched 2026-10-16. Runtime needs no network connection. Do not substitute an unredistributable system font.

## Validation

Run `tests/regression/localization_test.gd`: language selection while paused, persistent reload, invalid locale rejection, English fallback, existing log refresh, inspection selection, basic/boss descriptions, active cut-ins, Korean glyph coverage and unchanged combat state/RNG. The test restores the original preference file and locale. Use an isolated APPDATA/LOCALAPPDATA folder for English assertion suites if a local saved preference is Korean.

Graphical preview options: `-- --ko --options`, `-- --ko --help`, `-- --ko --details`, `-- --ko --pause`, `-- --ko --cutin`. These select Korean only for that preview process without saving it. Generated captures stay under docs/previews. Android-device rendering and an exported APK remain unverified.


Camp UI (2026-10-21): additional camp_{ko,zh_TW,es,pt_BR}.po catalogs are registered beside existing catalogs, without changing their482-key snapshot. Author new camp translations in tests/tools/build_camp_translations.py and regenerate offline. All four catalogs share the same English keys and exact ordered format tokens. Camp layout is tested in five languages at three portrait extents.
