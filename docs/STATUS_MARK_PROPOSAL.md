# Unit status marks — approved and implemented

Current 2026-10-21: User approved per-status colors and rotating blink integration. Implementation uses assets/ui/icons/status/*.svg and real Visuals/StatusMarks in scenes/units/unit.tscn. One 20px slot above HP right end, 1.1-second UI cycle, 55%-100% opacity; distinct types rotate and identical effects share a mark. Pause freezes the cycle. Physical/MATK boosts are temporary presentation for current pincer holders; no model/save fields added. Regeneration follows remaining recipient pools. Color key: physical gold, magical blue, regeneration green, immunity teal, Burn red, Stun yellow, Fear orange, Domination pink-purple, Poison purple (dormant in current encounters). Full evidence: PROJECT_HANDOFF.md latest entry. The proposal and first concept notes below are historical; their no-implementation statements are superseded.

Requested placement: small blinking marks above the right end of each unit HP bar. User asked for the inventory and mark proposals first; do not treat this as approval to implement UI yet. Preserve current status semantics.

| Status | Actual behavior | Proposed white silhouette |
| --- | --- | --- |
| Physical attack up | Holder only, current pincer; Sword/Axe +10%, Bow +5% | Sword plus upward arrow |
| Magical attack up | Holder only, current pincer; Mage +5% MATK | Staff plus upward arrow |
| Regeneration | Existing healing total divided over three ticks, independent pools | Cross plus circular arrow |
| Control immunity | Two committed turns after release; blocks Stun/Fear/Domination | Shield plus small star |
| Burn | Turn-end damage; current main content uses 4% maximum HP | Flame |
| Stun | No direct dragging; swaps/pincer/link remain allowed | Three orbiting stars |
| Fear | No direct dragging; one random legal step before enemy actions, then release | Frightened face |
| Domination | No allied pincer/link; one hostile basic; damage to controller releases | Spiral eye |

Poison code exists but current authored active enemy definitions do not set poison_turns; proposed dormant mark is a poison drop. Push and immediate damage/heal are actions, not lasting statuses. The Renewal conversion is a pincer-local modifier; regeneration recipient pools are the lasting recovery state. Attack-up must not be displayed as an invented multi-turn buff or persisted to saves. Proposed category glow: teal for beneficial, orange/purple for harmful. No status marks added by the weapon-effects change.

## Concept 01 rendered preview
Preview: previews/status-marks-v1.png (relative to docs). Editable original white SVG marks: design/status_marks_v1/*.svg. Generator: tests/tools/preview_status_marks.gd. Each card shows an enlarged glyph and a 24px placement above the HP bar's right end on a real Kain portrait. Footer illustrates 100%-55%-100% pulse as static phases; it is not a running blink or final UI implementation. Actual OpenGL render checked 2026-10-21. No production runtime code or scenes changed. Current active statuses occupy 01-08; 09 Poison is reserve only.

