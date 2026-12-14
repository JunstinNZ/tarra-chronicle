# Five-stage authored combat — 2026-10-19

All five stages are playable in the same battle scene, with 23 waves total. Stage 1/2 use their approved teaching sequence; stage 3/4/5 now use the new themed encounters and kings. Permanent stage/wave keys, allied ownership keys and save format are unchanged. Historical Neris / Orun / Nyx definitions remain in the catalog with Encounter Enabled=false, alongside earlier retired units. The active catalog is six allies, 22 ordinary enemies and five bosses; 12 retired definitions retain their keys/art.

## Encounter sequence

| Stage / habitat | Ordinary-wave lessons | Boss |
| --- | --- | --- |
| 1 Dewdrop Marsh / pond meadow | Plain blue/green; Charging Blue; Budding Green; combined colony | Slime King: 2-4-cell charge with physical push/20% Stun; blue 2 + green 1 every two phases |
| 2 Crownless Crypt / burial courtyard | Sword vertical Stun; Axe horizontal Stun; tracked 3x3 fire/Burn; mixed guard | Skeleton King: full-length two-wide alternating physical lanes and tracked 3x3 fire |
| 3 Cinder Ossuary / charred burial hall | Fire Mage + Sword; Flame Warden + Bow/Axe; Bone Caller + Warden/Sword | Skeleton Mage King: fire lanes, marked fire and familiar skeleton summons |
| 4 Ironfang Stockade / goblin war camp | Brute + Sword/Bow; Drummer + Brute/Axe; Rally Caller + Drummer/Bow | Goblin King: Heavy Smash, Fear and familiar goblin summons |
| 5 Hexroot Sanctum / ritual forest ruin | Holy Shaman + Self-Mender/Caster Guard; Hexbinder + Sword/Axe; Formation Breaker + Rally Caller/Bow; Mender/Hexbinder/Breaker | Goblin Mage King: Domination, self-heal, shove, summons and a marked magic bolt |

The same-stage prerequisite map is validated by encounter_actions_test. The earlier stage-design philosophy still applies: technical presence is not proof of learning. Human playtests must confirm players have time to see/read teachers before killing them, understand target marks, and can respond to combined pressure. Do not claim human balance or teaching comprehension from automated passes.

## New ordinary techniques

These nine units occupy no link slots. All three enemy link slots remain None. Authored actions are their complete behavior; there is no hidden extra basic between scheduled casts.

| Unit | Class / channel | First phase / repeat | Action |
| --- | --- | --- | --- |
| Skeleton Flame Warden | Mage / Fire | 3 / 3 | One full fire lane, alternating vertical/horizontal; guaranteed one-turn 4% Burn |
| Skeleton Bone Caller | Mage | 2 / 4 | One warned Skeleton Archer summon |
| Goblin Brute | Axe / physical | 3 / 3 | Adjacent cross, power 1.4; reposition after the strike |
| Goblin War Drummer | None | 2 / 4 | One marked ally receives one-turn Fear |
| Goblin Rally Caller | None | 2 / 4 | One warned Goblin Swordsman summon; reposition afterward |
| Goblin Self-Mender | Mage / Holy | 4 / 4 | Self-heal 8% max HP; full-HP healing is wasted |
| Goblin Hexbinder | Mage | 2 / 4 | One marked ally receives interruptible Domination |
| Goblin Formation Breaker | Axe / physical | 2 / 3 | Adjacent cross, power 1; one-cell shove; reposition afterward |
| Goblin Caster Guard | Mage / neutral magic | 2 / 3 | One marked ally receives power-1 magic; reposition afterward |

Normal enemy defaults still use ATK/DEF or MATK/MDEF with affinities. No rocks were added. New summons are capped at six living ordinary enemies, spawn only at the advertised empty cells, and cannot act during their birth phase. An occupied advertised cell is skipped, never silently replaced. Summons now grant no permanent XP; authored kills and wave rewards still do, preventing infinite farming from renewable spawns. Defeat keeps already earned XP as before.

## New boss cycles

Every entry uses local enemy phases since spawn, cycling every six phases. No hidden low-HP transition is added. All new bosses are classless and use the same targeting/status implementations as their teachers.

| Phase | Skeleton Mage King | Goblin King | Goblin Mage King |
| --- | --- | --- | --- |
| 1 | Marked 3x3 fire, power 1.15 | Adjacent cross physical, power 1.5 | Cross physical/shove, power 1; reposition |
| 2 | Three vertical full fire lanes | Fear one marked eligible ally | Dominate one eligible ally |
| 3 | Summon two Skeleton Archers | Summon two Goblin Swordsmen; reposition | Summon two Goblin Swordsmen |
| 4 | Marked 3x3 fire, power 1.15 | Adjacent cross physical, power 1.5 | Self-heal 8% max HP |
| 5 | Three horizontal full fire lanes | Fear up to two eligible allies | Cross physical/shove, power 1; reposition |
| 6 | Marked 3x3 fire + one Sword skeleton | Physical cross power 1.3 + one Bow goblin | One Bow goblin + marked power-1 magic bolt |

Fire lanes are three distinct parallel lanes, with safe rows/columns, and hit each unit once per action. Fire always applies the existing one-turn Burn at 4% max HP. Marked fire follows the same target's current position; control/magic-bolt target IDs and summon cells are cached. Repeated previews/language changes never reroll decisions. Attacks resolve before repositioning; the next warning is built afterward.

## Fear, Domination and recovery

Fear blocks direct dragging for one player turn, preserving allied pincer/Linker participation. At the next enemy-phase boundary the ally takes exactly one random legal free cardinal step, or stays if blocked, then recovers. It never swaps/pushes or triggers an extra pincer.

Domination preserves permanent allied allegiance, ownership and saved stats. Temporarily exclude the unit from allied pincer/Linker eligibility and direct dragging. At the next enemy-phase boundary it uses exactly one ordinary class basic against the party, then recovers. No links, recursion, movement or boss healing. Normal party attacks do not target the controlled ally, and it never counts as an enemy needed for victory.

Any direct allied basic/link damage to the controlling caster interrupts a warned or active Domination. Burn/poison ticks do not. Interrupting a pending cast consumes that scheduled cast without retargeting. Caster death, target death and wave boundaries also release the relationship. At least two living eligible allies remain outside Domination, so a two-Attacker interruption remains possible. Only one active Domination exists. Fear leaves at least one directly controllable ally.

Fear/Domination cannot stack/refresh or overlap Stun. Recovery grants two committed player turns of control immunity, also preventing Stun; Burn still works normally. All phase/mark/cancellation/control/immunity fields are in unit dictionaries and therefore included in existing deep undo plus RNG snapshots. None are saved as owned progression.

## Editing and testing

- Units: data/units/enemies/campaign/*.tres. Encounter Actions is an array of immutable EncounterAction resources, alongside the existing editable unit stats/art/None slots.
- Actions: data/encounter_actions/*.tres. Edit first phase, repeat period, power, target/lane/summon count, lane axis, Burn ratio, heal ratio, summoned definition, population cap and post-action repositioning.
- Stage content: data/stages/stage_003 through stage_005; reuse scenes/battle/battle.tscn. Authored wave levels are 1/2, 3/4, 6/7, 7/8, 9/10 (ordinary/boss); recommended starting party levels are 1, 3, 6, 7, 9.
- The real Systems/EncounterDirector node owns no hidden persistent model. Inspector starts still use Battle / Stage Number and Start Wave, with Resume Campaign=false. Test Party Level overrides this encounter only, with no XP awards.
- New art: assets/art/campaign_20261019/*.png (nine teachers, three kings, three backgrounds). Original transparent PNGs are intact; portraits use editable AtlasTexture crops and all imports generate mipmaps. Exact built-in image_gen prompts/provenance/crops/hashes: docs/art/campaign_20261019_manifest.json.
- English/Korean names, descriptions, control notices, marks and status labels are available through the existing language option. No Battle Log UI or APK is added.

## Balance method

Initial tuning corrects Sera MATK 4 -> 22 (neutral level-1 basic 3 -> 18; power-1 healing 4 -> 22), changes active ordinary-enemy HP growth 12% -> 8% per level to limit increasing time-to-kill, aligns stage-3 entry level to the authored XP curve, and lowers Goblin King/Goblin Mage King base HP 1000/950 -> 880/840 after controlled optimized pincers took 11 hits. Other damage/affinity formulas, class skill rules and allied growth remain.

See SIMULATION_REPORT.md for actual trials, measured distributions and limitations. Tests/tools/instant_battle.tscn inherits the production battle and bypasses animation waits; campaign_simulation.gd searches legal one-unit cardinal drags/swaps up to ten cells, then calls the real resolution/AI. It is a limited greedy bot, not a human win-rate estimate. Each stage starts fresh at a fixed test level, with normal within-stage attrition/recovery; campaign XP growth is assessed separately. User saves and source Resources remain untouched. Raw reports are in docs/simulation/.

Example (replace godot with the local Godot console executable):

```powershell
godot --headless --path . --script res://tests/tools/campaign_simulation.gd -- --seeds=3 --offsets=-2,0,2 --output=res://docs/simulation/campaign_after.json
godot --headless --path . --script res://tests/tools/campaign_simulation.gd -- --seeds=1 --offsets=0 --enemy-offsets=-2,2 --output=res://docs/simulation/enemy_level_sensitivity.json
godot --headless --path . --script res://tests/tools/campaign_simulation.gd -- --progression --seeds=3 --output=res://docs/simulation/progression_campaigns.json
```

Set APPDATA/LOCALAPPDATA to a disposable validation directory under .godot before running tests/simulations, preserving real user preferences/progress. Simulator output is a standalone report, never a balance change applied silently to content.
