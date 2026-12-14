# Travelers' Camp — 2026-10-21

## Active player flow

Title New Game/Continue -> camp -> prologue or selected battle -> clear -> authored story -> camp. The final stage story also returns to camp; it does not invent stage6. Practice Tutorial still returns to title and does not modify the campaign save. The next uncleared stage is selected by default. The stage selector also offers already-cleared numbered stages for repeat gold farming. Departure is explicit; it never purchases automatically. Pausing a battle retains the existing return-to-title path, then Continue returns to camp.

The approved concept is docs/previews/camp-approved-concept.png. Actual Godot captures are docs/previews/camp-live-{ko,en,zh_TW,es,pt_BR}.png and camp-training-ko.png. These captures use an ISOLATED fixture (320G, level3, stage1 cleared), not a starting-wallet promise. New Game starts at level1 with zero gold. Existing saves retain earned XP/clears and start the added wallet at zero; no arbitrary compensation gold is minted.

## UI and authoring

scenes/flow/camp_screen.tscn contains real editable panels, labels, selector, fixed footer buttons, scroll container and purchase dialog. scenes/ui/camp_card.tscn is the reusable portrait touch target. It has no dark metadata band: role and level occupy small upper corners, with an outlined name directly over the art at the bottom. Runtime card instances show only the current six authored party members; this is not an owned-roster/equipment implementation. The original hero artwork is reused; runtime AtlasTexture crops show upper bodies without changing original images. Selection changes the selected ally's stats and purchase target. Detailed Stats reuses the real inspection sheet, showing learned skills only. Unlearned/None/level-locked slots are hidden with authored slot numbers retained; the shop can still preview purchases. The camp's options reuse working audio/language controls and hide battle restart/speed actions.

Background and shop objects are new built-in image_gen illustrations, with actual alpha on book/crystal and original code-authored coin/compass SVGs. Prompts, source hashes, dimensions and provenance: art/camp_20261021_manifest.json. GPU texture compression/mipmaps are enabled; shop icons import at256px, background at a2048px limit. Text/buttons are not baked into art. The offline tests/tools/build_camp_scene.py authoring helper generated the initial scene; it is not run at runtime or automatically. Edit native scenes directly; rerunning that helper replaces its generated layout, so reconcile manual edits first.

## Gold economy foundation

Normal New Game/Continue now use economy_version1 fields inside the existing version1 campaign JSON. No permanent content keys or definition Resources are mutated. Legacy saves are upgraded on camp entry: XP and clears are preserved, every previously available authored skill remains learned. New campaigns start with Link1; each real Link2/3 needs three selected-unit/selected-skill fragments. Mage slot3 remains None and is not sold. Shared same-role skills do not unlock other units. Fragments are merchandise/progress toward a skill, not another wallet currency. Learned skills cannot be repurchased. No separate skill-strength upgrade/equipment rules are implemented.

Edit data/campaigns/camp_shop.tres (CampShopDefinition) in the Inspector. Initial values:

| Item/reward | Gold or effect |
| --- | --- |
| Experience training | (100+25*(selected level-1))G ->100XP for selected ally |
| Link2 fragment | Base120G scaled by unit level and owned pieces,3 to learn |
| Link3 fragment | Base180G scaled by unit level and owned pieces,3 to learn |
| Ordinary authored kill | 6+2*stage |
| Boss authored kill | 40+20*stage |
| Wave completion | 20+10*stage |
| Stage completion | 100+40*stage |
| First clear only, additional | 100+20*stage |

Kills/waves/clears award GOLD, not direct party XP, in economy mode. Purchased training uses the existing role-aligned XP/level growth formulas and maxlevel30. There is no purchase during combat. Summoned enemies grant neither gold nor XP. Per-encounter reward keys block duplicate kill/wave payout; reward commits clear pre-reward Undo. Retrying a stage is intentionally a fresh encounter whose authored kills can earn gold again. First-clear bonuses use permanent cleared keys and cannot repeat. Defeat/returning to title does not roll back committed gold.

Purchases re-read the wallet, validate funds/cap/ownership, then atomically rename the complete temporary JSON. Cancel/insufficient funds do not write or spend. A hidden/completed confirmation cannot execute again from a duplicate touch signal. Battle saves preserve purchased fragment ownership. New Game confirmation now explicitly warns about resetting gold and learned skills. Historical non-economy saves/isolated regression and simulator fixtures remain supported through the legacy XP path; real Title Continue enters camp and upgrades them. Direct F6 battle testing can still exercise that compatibility path. Direct F6 on Camp redirects to title when no session campaign is prepared.

Changing fragments_required after distributing saves can change existing unlock thresholds; keep it3 unless implementing an explicit content migration. Prices/rewards are initial tuning values, not a finalized economy.

## Validation and limitations

New camp_economy_test covers selected XP purchases, cancel, insufficient-fund byte preservation, duplicate confirmation safety, per-unit fragment ownership, learned caps, real battle slot gating, no direct kill/clear XP, summon exclusion, once-only reward commits, first-clear reward, save preservation, migration and camp options. camp_layout_test checks all five locales at720x1280,720x1560 and960x1280, including shop children, touch sizes and training/fragment dialogs. Long Portuguese shop wording was shortened after a detected overflow; no test boundary was removed.

GameSession keeps frame-polled threaded loading, now caches camp PackedScene as well as battle. All validation profiles are isolated; real user saves were not opened/reset for validation. Actual OpenGL captures inspected. No APK rebuilt, physical-device touch/performance or native-speaker review performed.

Initial gold-only greedy simulation (one retry, automatic between-attempt buyer, no explicit cleared-stage farming) clears stages1/2/3 in39/32/70 total actions and fails stage4 after101 actions across two attempts; simulation/camp_economy_20261021.json. Stage1 ends level1, illustrating that there is no automatic kill XP. The buyer trains toward recommended levels before buying fragments and is not an optimal spending strategy. This flags the new economy's later-stage growth/spending as unfinished human balance work. It does NOT establish a softlock or prove all5 gold-economy stages balanced. Older direct-XP simulation results are historical and must not be presented as current gold-economy verification. Repeat-stage farming is available, but its full player pacing has not been simulated here.


Final regression evidence: .godot/validation/checks-20261021-164308-228/results.json (camp layout/economy/menu/loading/pause/content all pass). Other current flow, combat, localization, touch and inspection results are recorded in the latest PROJECT_HANDOFF.md entry.


Inspection cleanup (2026-10-21): identity displays only side/class, without footprint/weapon/element. Holy class display is Cleric (성직자); internal element/role/icon keys remain Holy. Actual KO/Poison status remains. Validation and preview paths: latest PROJECT_HANDOFF.md entry.


Basic action update (2026-10-21): offensive allied Attackers hit the whole enclosed enemy group; Cleric participants (Attacker or Linker) instead heal cardinal1 around themselves immediately, with no self-heal or enemy damage. Learned link skills retain their own areas and Link2 regeneration applies to link healing only. No stat/price/reward changes. Latest tests and economy simulation caveats: PROJECT_HANDOFF.md.


## Current escalating prices (2026-10-22)

Main camp product cards display Buy with Gold (Korean: 골드 구입), without a fixed amount. Actual current selected-unit/skill prices appear before confirmation. Training price = base100 +25*(unit level-1); XP per purchase stays100. Examples: levels1/2/3/5/10 cost100/125/150/200/325G. Multiple purchases within one level share the same price; training another lower-level ally uses that ally's own level.

Fragment price = round UP to next10G of base*(1 +0.10*(unit level-1)+0.50*owned fragments for this unit/skill). Link2 base120, Link3 base180. For level1 Link2 the three individual pieces cost120/180/240G; at level2 they cost140/200/260G. No new skill levels, purchase counters or save keys are added; existing XP and per-skill fragments determine price. Existing ownership, wallet and rewards are unchanged. At cap/fully learned, purchases stay blocked.

Inspector tuning: data/campaigns/camp_shop.tres exposes Training Cost Per Level, Fragment Cost Per Level, and Fragment Cost Per Owned beside existing base costs. Both UI and transaction call the same pricing helpers. Commit re-reads saved state and rejects a stale quoted price without spending, so an intervening level-up/fragment purchase cannot silently charge more than shown. Offline simulator purchases also derive the current price. These are initial growth coefficients, not a verified human economy balance; earlier fixed-price simulations do not validate current pricing.

Before/after actual rendered evidence: previews/shop-pricing-before-ko.png, shop-training-before-ko.png and refreshed camp-live-ko.png/camp-training-ko.png/camp-fragments-ko.png. Isolated fixture has level3/320G, hence150G training and150G first Link2 piece. Actual five-language camp captures inspected; Android not tested or rebuilt.
