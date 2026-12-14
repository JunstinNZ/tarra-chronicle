# Stages 003-005 combat design

Implemented specification, approved by the user on 2026-10-19. Stages 3/4/5 now use Skeleton Mage King / Goblin King / Goblin Mage King, with the ordinary teachers and habitat art described below. Read FIVE_STAGE_COMBAT.md for actual tuning/editing and SIMULATION_REPORT.md for measured results. All bosses are classless; permanent stage/wave/save keys remain. Human learning/readability and physical-device difficulty remain unverified; implementation does not establish design completion.

## Shared encounter contract

- Every attack/control/summon first appears on a visually distinct ordinary teacher. Inspection and warnings reinforce practical encounters, never substitute for them.
- Warnings exist throughout the preceding player turn. Shapes, colors, target tracking and release rules are identical for ordinary and boss versions. No attack after an unadvertised move; prepare the next warning after moving.
- Basic physical uses ATK/DEF; fire uses MATK/MDEF and existing affinities. Initial special powers below are multiples of the same damage formula, not arbitrary fixed damage. Balance stats separately after simulation and human playtests.
- Existing Burn remains one next-player-action tick at 4% max HP, strongest potency/refresh without damage stacking. Never add a previously unseen boss-only duration or stronger status rule.
- Control mechanics do not stack or refresh on an already controlled ally. After release, give that ally two committed player turns of control immunity, visibly marked. Fear and domination share this immunity and are mutually exclusive with Stun; teach it on ordinary enemies too. Fear must leave at least one directly controllable ally. Domination must leave at least two living uncontrolled allies, preserving the two-Attacker pincer needed to interrupt it; skip Domination when fewer than three living allies remain. Do not consume the effect if no eligible target exists.
- A preview of imminent control identifies the actual chosen ally; stable target IDs and RNG belong to deep battle snapshots. A control action is skipped rather than silently retargeted during its animation if the target becomes invalid.
- Summons appear only in warned empty cells, do not overlap units, never act in the birth phase, and are ordinary types already encountered. Proposed board-wide living ordinary-enemy cap is six. A blocked summon slot fails gracefully. Bosses cannot duplicate themselves or summon another controller.
- Relative phase numbers are enemy phases since entering that encounter, not the global turn counter. Repeat cycles until defeated; do not add surprise low-HP mechanics.

## Stage 3 — Cinder Ossuary / Skeleton Mage King

Theme: charred burial halls, blackened stone, warm furnace cracks, ash and skeleton casters. The unrelated prior slime/goblin population is removed from this stage. Build on stage-2 marked Fireburst and Burn; this stage introduces fire lanes and skeleton summoning before the boss.

Four authored waves can retain their permanent keys:

| Wave | Encounter / lesson |
| --- | --- |
| 1 | Skeleton Fire Mage plus one sword guard: rehearse tracked 3x3 fire, Burn, spreading and closing on the caster. |
| 2 | Distinct Skeleton Flame Warden plus a bow guard: one highlighted full-length fire lane every 3 phases, vertical and horizontal alternating; guaranteed familiar Burn. |
| 3 | Distinct Skeleton Bone Caller plus a Flame Warden: first summon warning at phase 2, then every 4; one previously encountered sword/bow skeleton at a warned empty cell. Warden reheats a lane so target priority and spreading must be combined. |
| 4 | Skeleton Mage King. All rules above were available before entry. |

King six-phase repeat:

| Phase | Advertised action |
| --- | --- |
| 1 | Marked 3x3 Fireburst, fire power 1.15. |
| 2 | Three full vertical fire lanes, power 1.0, guaranteed one-turn Burn. |
| 3 | Summon two familiar skeletons at warned empty cells. No offensive spell this phase. |
| 4 | Marked 3x3 Fireburst, power 1.15. |
| 5 | Three full horizontal fire lanes, power 1.0, guaranteed one-turn Burn. |
| 6 | Marked 3x3 Fireburst plus summon one familiar skeleton. |

Three lanes mean three DISTINCT parallel rows/columns, not three random overlapping hits. On a 6x8 board choose spread lanes that leave connected safe cells; one victim takes at most one lane hit per action. Reuse the ordinary Warden's target choice/warnings. The king stays in place while casting; intensity comes from more familiar lanes and summon count, not an unexplained new mechanic. Avoid guaranteed unavoidable overlap of marked square and lanes (they resolve on different phases).

## Stage 4 — Ironfang Stockade / Goblin King

Theme: goblin war camp in a rugged ravine, timber palisades, red cloth, training yard. Ordinary armed goblins, war drummers and rally callers; no unrelated skeleton fire mages.

| Wave | Encounter / lesson |
| --- | --- |
| 1 | Distinct Goblin Brute with sword/bow goblins: red warned adjacent cross, physical power 1.4, every 3 phases; Brute has no random Stun. |
| 2 | Distinct Goblin War Drummer plus Brute: mark one eligible ally one phase before Fear. Fear lasts one player control turn; direct dragging blocked, a single random legal cardinal step occurs before the next enemy attack phase. No bonus damage. |
| 3 | Distinct Goblin Rally Caller plus Drummer/archer: phase-2 warning then every 4 phases summon one familiar armed goblin; repeat Fear/control immunity and high physical-pressure counterplay together. |
| 4 | Goblin King. |

King six-phase repeat:

| Phase | Advertised action |
| --- | --- |
| 1 | Adjacent cross Heavy Smash, physical power 1.5. |
| 2 | War Cry: Fear one marked eligible ally for one control turn. |
| 3 | Summon two familiar armed goblins; reposition one cardinal cell after resolution. |
| 4 | Adjacent cross Heavy Smash, power 1.5. |
| 5 | War Cry: Fear up to two marked eligible allies for one control turn, always leaving at least one controllable ally. |
| 6 | Heavy Smash, power 1.3, and summon one familiar goblin. |

Fear movement uses a random free adjacent cell, never swaps, pushes or overlaps, stays if blocked, and does not create a pincer or trigger an extra attack. Afraid allies retain allegiance and can defend/participate in the player's ordinary pincers/links; direct control is unavailable. Its automatic move happens at a fixed visible phase boundary before enemy attacks, not during the player's drag. Commander and ordinary Drummer obey the same rules and immunity. Every heavy attack warning follows the king's last completed repositioning. Do not give Heavy Smash hidden Stun/knockback.

## Stage 5 — Hexroot Sanctum / Goblin Mage King

Theme: hidden goblin ritual sanctuary, violet runes and pale holy pools, caster attendants. Emphasize interrupting support and maintaining formation, using the learned summons/physical threats.

| Wave | Encounter / lesson |
| --- | --- |
| 1 | Existing Holy Shaman plus a distinct Goblin Self-Mender and magic-attacking caster guard: teach enemy recovery and self-heal, with a readable cast warning, every 4 phases. No self-heal surprise on the boss. |
| 2 | Distinct Goblin Hexbinder plus one guard: mark an eligible ally for Domination, then one-turn control. Demonstrate the same release/immunity and interrupt rules intended for the king. Never summon Hexbinders. |
| 3 | Distinct Goblin Formation Breaker plus Rally Caller: one-cell cardinal shove on a warned physical cross, power 1.0; blocked targets use nearest empty relocation already learned in stage 1. Summon one familiar guard. |
| 4 | Self-Mender, Hexbinder and Formation Breaker: practice support priority, breaking domination and regrouping. Limit active controllers to one. |
| 5 | Goblin Mage King. |

King six-phase repeat:

| Phase | Advertised action |
| --- | --- |
| 1 | Warned cross shove, physical power 1.0; reposition after resolving. |
| 2 | Domination of one marked eligible ally; may be interrupted during the preceding player turn. |
| 3 | Summon two familiar armed goblins. The dominated ally performs exactly one ordinary enemy-side basic action, then is released. |
| 4 | Self-Mend: recover 8% max HP, never revive dead units. |
| 5 | Warned cross shove, power 1.0; reposition after resolving. |
| 6 | Summon one familiar guard and perform a single-target magic attack, power 1.0, already used by ordinary caster guards. |

Domination is distinct from Fear: while active, exclude that ally from allied pincer/Linker eligibility and direct dragging, but do not permanently change its content, level, XP, ownership or saved allegiance. Keep it marked as an allied owned unit with a temporary targeting override. It uses only its ordinary class basic against the party (Holy remains magic damage), cannot activate links, heal the boss, move itself, kill itself or cause recursive actions. Normal party attacks must not target the controlled ally, and it must not count as a required enemy to clear the wave.

Counterplay, shared with Hexbinder: ANY direct damaging hit on the controlling caster interrupts its pending or active domination. A cancelled pending cast consumes that scheduled Domination phase rather than immediately marking another ally. Only damage by an allied attack/link counts; status ticks do not. Show a broken-chain confirmation; release immediately and grant the same two-turn control immunity. This keeps recovery possible without adding a speculative cleanse skill to the party. On caster death, wave clear, defeat, restart or controlled target death, remove the temporary relationship. Undo restores caster/target relationship, pending mark, timer and immunity atomically.

Self-Mender teaches the same percentage-based self-heal (8% of its own max HP), once every 4 phases, including full-HP waste. King Self-Mend is phase-bound and never secretly triggered by HP thresholds. Boss healing does not scale with summoned units or create an unbounded sustain loop. Target initial party sustained damage comfortably above average healing, then test low-link teams.

## Validation gate

These statuses, teachers, bosses, backgrounds and editable action Resources are implemented. Technical tests cover both AI modes, interruption, blocked movement, tracked marks, summoned births, lower party sizes, immunity and existing deep snapshots. Preserve zero rocks. Actual simulation and final regression evidence is in PROJECT_HANDOFF.md / SIMULATION_REPORT.md. The remaining gate is human learning, difficulty/readability and physical-device testing.

Validate all existing content/regressions, births/caps, full-board blocked moves, dead/invalid marks, one/two remaining allies, control immunity, repeated preview RNG, undo, defeat/restart/save boundaries and bilingual inspection. Run deterministic representative parties at recommended levels and human playtests: players must see and understand each teacher before its boss; no control locks, untelegraphed overlaps, heal stalemates or failure spikes. Only then call these three stages design-complete.
