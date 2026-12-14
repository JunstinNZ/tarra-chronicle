#!/usr/bin/env python3
"""Generates stages 6-20 (acts 2-4) for Tarra Chronicle. Run from the project root.

Idempotent: rewrites only files it owns (stage_006..020, data/encounter_actions/x_*.tres,
data/units/enemies/expansion/*.tres) and patches fields on reused enemy definitions.
Story/translation text lives in build_stages_006_020_text.py.
"""
import os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from build_stages_006_020_text import STORY, S5_LAST_PAGE_OLD, S5_LAST_PAGE_NEW

ROOT = os.getcwd()
assert os.path.exists(os.path.join(ROOT, "project.godot")), "run from project root"

K = dict(FIREBURST=0, FIRE_LANES=1, SUMMON=2, HEAVY=3, FEAR=4, DOMINATE=5, SELF_HEAL=6, SHOVE=7,
         MAGIC_BOLT=8, ARROW_LANES=9, THORN_RING=10, TIDE_LANES=11, THUNDER_LANES=12, ECLIPSE=13)
AX = dict(v=0, h=1, alt=2)

def write(path, text):
    full = os.path.join(ROOT, path)
    os.makedirs(os.path.dirname(full), exist_ok=True)
    with open(full, "w", encoding="utf-8") as f: f.write(text)

def gd_str(s):
    return '"' + s.replace('\\', '\\\\').replace('"', '\\"').replace('\n', '\\n') + '"'

# ---------------------------------------------------------------- actions
ACTIONS = {}
def action(key, name, kind, first, repeat, power=1.0, target=1, axis=0, poison=0, stun=0, push=0, radius=1, heal=0.08, step=0):
    ACTIONS[key] = dict(name=name, kind=K[kind], first=first, repeat=repeat, power=power, target=target,
                        axis=axis, poison=poison, stun=stun, push=push, radius=radius, heal=heal, step=step)
    return key

def write_action(key, a):
    lines = ['[gd_resource type="Resource" script_class="EncounterAction" format=3]',
             '[ext_resource type="Script" path="res://scripts/content/encounter_action.gd" id="a"]',
             '[resource]', 'script = ExtResource("a")', f'action_key = &"{key}"',
             f'display_name = {gd_str(a["name"])}', f'kind = {a["kind"]}', f'first_phase = {a["first"]}',
             f'repeat_phases = {a["repeat"]}', f'power = {a["power"]:g}', f'target_count = {a["target"]}',
             f'lane_axis = {a["axis"]}']
    if a["kind"] == K["SELF_HEAL"]: lines.append(f'heal_ratio = {a["heal"]:g}')
    if a["poison"]: lines.append(f'poison_turns = {a["poison"]}')
    if a["stun"]: lines.append(f'stun_turns = {a["stun"]}')
    if a["push"]: lines.append(f'push_cells = {a["push"]}')
    if a["radius"] != 1: lines.append(f'area_radius = {a["radius"]}')
    if a["step"]: lines.append(f'reposition_steps = {a["step"]}')
    write(f"data/encounter_actions/{key}.tres", "\n".join(lines) + "\n")

# Teachers: every boss mechanic below is first performed by one of these in an earlier wave.
T_VENOM = action("x_venom_bite", "Venom Bite", "HEAVY", 2, 3, 0.9, poison=3)
T_ARROW = action("x_arrow_lane", "Arrow Lane", "ARROW_LANES", 3, 3, 0.9, 1, AX["alt"])
T_RING = action("x_bramble_burst", "Bramble Burst", "THORN_RING", 2, 3, 0.8, poison=2)
T_TIDE = action("x_undertow", "Undertow", "TIDE_LANES", 3, 3, 0.8, 1, AX["h"], push=2)
T_THUNDER = action("x_thunder_line", "Thunder Line", "THUNDER_LANES", 3, 3, 0.8, 1, AX["v"], stun=1)
T_SHOVE = action("x_iron_ram", "Iron Ram", "SHOVE", 2, 3, 1.0, push=2)
T_ECLIPSE = action("x_shadow_tiles", "Shadow Tiles", "ECLIPSE", 3, 4, 0.45)

def cycle(prefix, slots):
    """slots: list of (phase, name, kind, kwargs). Repeat every 6 phases like the act-1 kings."""
    keys = []
    for i, (phase, name, kind, kw) in enumerate(slots):
        # The first action of each cycle ends with one random free step (as the act-one Goblin King's
        # rally does), so a 2x2 boss relocated into a corner by a blocked spawn cannot stay un-pincerable.
        keys.append(action(f"x_{prefix}_{i+1}", name, kind, phase, 6, step=1 if i == 0 else 0, **kw))
    return keys

BOSS_ACTIONS = {
 "briar_huntmaster": cycle("huntmaster", [
    (1, "Venom Cleave", "HEAVY", dict(power=1.3, poison=3)),
    (3, "Briar Rend", "HEAVY", dict(power=1.5, poison=3)),
    (5, "Venom Cleave", "HEAVY", dict(power=1.3, poison=3))]),
 "bone_sentinel": cycle("sentinel", [
    (1, "Bone Volley", "ARROW_LANES", dict(power=1.0, target=2, axis=AX["v"])),
    (2, "Venom Cleave", "HEAVY", dict(power=1.3, poison=3)),
    (4, "Bone Volley", "ARROW_LANES", dict(power=1.0, target=2, axis=AX["h"])),
    (5, "Grave Rend", "HEAVY", dict(power=1.4, poison=3))]),
 "bramble_heart": cycle("bramble", [
    (1, "Bramble Tide", "THORN_RING", dict(power=0.9, poison=3, radius=2)),
    (3, "Root Crush", "HEAVY", dict(power=1.4, poison=3)),
    (4, "Bramble Burst", "THORN_RING", dict(power=1.1, poison=3)),
    (6, "Bramble Tide", "THORN_RING", dict(power=0.9, poison=3, radius=2))]),
 "rootbound_king": cycle("rootbound", [
    (1, "Rootbound Smash", "HEAVY", dict(power=1.35, poison=3)),
    (2, "Splinter Volley", "ARROW_LANES", dict(power=1.0, target=2, axis=AX["alt"])),
    (3, "Bramble Burst", "THORN_RING", dict(power=1.0, poison=2)),
    (4, "Rootbound Smash", "HEAVY", dict(power=1.35, poison=3)),
    (5, "Splinter Volley", "ARROW_LANES", dict(power=0.9, target=3, axis=AX["v"])),
    (6, "Bramble Tide", "THORN_RING", dict(power=0.9, poison=3, radius=2))]),
 "thorn_matron": cycle("matron", [
    (1, "Thorn Ring", "THORN_RING", dict(power=0.9, poison=3, radius=2)),
    (2, "Briar Lances", "ARROW_LANES", dict(power=0.9, target=3, axis=AX["alt"])),
    (3, "Venom Cross", "HEAVY", dict(power=1.45, poison=3)),
    (4, "Thorn Ring", "THORN_RING", dict(power=1.0, poison=3)),
    (5, "Briar Lances", "ARROW_LANES", dict(power=0.9, target=3, axis=AX["alt"])),
    (6, "Venom Cross", "HEAVY", dict(power=1.45, poison=3))]),
 "tide_priestess": cycle("priestess", [
    (1, "Riptide", "TIDE_LANES", dict(power=1.0, target=2, axis=AX["h"], push=2)),
    (2, "Coral Lash", "HEAVY", dict(power=1.3, poison=3)),
    (3, "Riptide", "TIDE_LANES", dict(power=1.0, target=2, axis=AX["v"], push=2)),
    (5, "Riptide", "TIDE_LANES", dict(power=1.0, target=2, axis=AX["h"], push=2)),
    (6, "Coral Lash", "HEAVY", dict(power=1.3, poison=3))]),
 "brine_king": cycle("brine", [
    (1, "Brine Surge", "TIDE_LANES", dict(power=1.0, target=2, axis=AX["alt"], push=2)),
    (2, "Salt Burst", "THORN_RING", dict(power=1.0, poison=3)),
    (3, "Royal Crush", "HEAVY", dict(power=1.35, poison=3)),
    (4, "Brine Surge", "TIDE_LANES", dict(power=0.9, target=3, axis=AX["alt"], push=1)),
    (5, "Salt Tide", "THORN_RING", dict(power=0.9, poison=2, radius=2)),
    (6, "Royal Crush", "HEAVY", dict(power=1.35, poison=3))]),
 "tidemaw": cycle("tidemaw", [
    (1, "Tidal Rows", "TIDE_LANES", dict(power=1.0, target=3, axis=AX["h"], push=2)),
    (2, "Maw Crush", "HEAVY", dict(power=1.4, poison=3)),
    (3, "Spine Volley", "ARROW_LANES", dict(power=1.0, target=2, axis=AX["v"])),
    (4, "Tidal Columns", "TIDE_LANES", dict(power=1.0, target=3, axis=AX["v"], push=2)),
    (5, "Maw Crush", "HEAVY", dict(power=1.4, poison=3)),
    (6, "Spine Volley", "ARROW_LANES", dict(power=1.0, target=2, axis=AX["h"]))]),
 "thunderhawk": cycle("hawk", [
    (1, "Storm Dive", "THUNDER_LANES", dict(power=1.0, target=2, axis=AX["v"], stun=1)),
    (2, "Gale Wake", "TIDE_LANES", dict(power=0.9, target=1, axis=AX["h"], push=2)),
    (3, "Storm Dive", "THUNDER_LANES", dict(power=1.0, target=2, axis=AX["h"], stun=1)),
    (5, "Thunder Spiral", "THUNDER_LANES", dict(power=0.9, target=3, axis=AX["alt"], stun=1)),
    (6, "Gale Wake", "TIDE_LANES", dict(power=0.9, target=2, axis=AX["h"], push=2))]),
 "sky_titan": cycle("titan", [
    (1, "Thunder Lanes", "THUNDER_LANES", dict(power=1.1, target=3, axis=AX["v"], stun=1)),
    (2, "Titan Fist", "HEAVY", dict(power=1.5, poison=3)),
    (3, "Gale Surge", "TIDE_LANES", dict(power=1.0, target=2, axis=AX["h"], push=2)),
    (4, "Storm Cross", "THUNDER_LANES", dict(power=1.1, target=3, axis=AX["h"], stun=1)),
    (5, "Titan Fist", "HEAVY", dict(power=1.5, poison=3)),
    (6, "Gale Surge", "TIDE_LANES", dict(power=1.0, target=3, axis=AX["alt"], push=2))]),
 "iron_warlord": cycle("warlord", [
    (1, "Iron Charge", "SHOVE", dict(power=1.2, push=2)),
    (2, "Lightning Banner", "THUNDER_LANES", dict(power=1.0, target=2, axis=AX["alt"], stun=1)),
    (3, "Warlord Cleave", "HEAVY", dict(power=1.5, poison=3)),
    (4, "Iron Charge", "SHOVE", dict(power=1.3, push=2)),
    (5, "Lightning Banner", "THUNDER_LANES", dict(power=1.0, target=3, axis=AX["v"], stun=1)),
    (6, "Warlord Cleave", "HEAVY", dict(power=1.5, poison=3))]),
 "ashen_echo": cycle("ashen", [
    (1, "Royal Fireburst", "FIREBURST", dict(power=1.3)),
    (2, "Flame Lanes", "FIRE_LANES", dict(power=1.1, target=2, axis=AX["v"])),
    (3, "Ash Lightning", "THUNDER_LANES", dict(power=1.0, target=2, axis=AX["h"], stun=1)),
    (4, "Cinder Ram", "SHOVE", dict(power=1.5, push=2)),
    (5, "Flame Lanes", "FIRE_LANES", dict(power=1.1, target=2, axis=AX["h"])),
    (6, "Royal Fireburst", "FIREBURST", dict(power=1.3))]),
 "eclipse_regent": cycle("nyx", [
    (1, "Eclipse", "ECLIPSE", dict(power=0.8, poison=2)),
    (2, "Gravity Rows", "TIDE_LANES", dict(power=1.0, target=2, axis=AX["h"], push=2)),
    (3, "Umbral Ring", "THORN_RING", dict(power=1.1, poison=3, radius=2)),
    (4, "Eclipse", "ECLIPSE", dict(power=0.85, poison=3)),
    (5, "Gravity Columns", "TIDE_LANES", dict(power=1.0, target=3, axis=AX["v"], push=1)),
    (6, "Umbral Ring", "THORN_RING", dict(power=1.3, poison=3))]),
 "hollow_bellwarden": cycle("bellwarden", [
    (1, "Hollow Eclipse", "ECLIPSE", dict(power=0.8)),
    (2, "Bell Command", "DOMINATE", dict(target=1)),
    (3, "Toll Bolt", "MAGIC_BOLT", dict(power=1.4)),
    (4, "Hollow Mending", "SELF_HEAL", dict(heal=0.08)),
    (5, "Hollow Eclipse", "ECLIPSE", dict(power=0.85, poison=2)),
    (6, "Toll Bolt", "MAGIC_BOLT", dict(power=1.4))]),
 "bell_caller": cycle("caller", [
    (1, "Last Eclipse", "ECLIPSE", dict(power=1.0, poison=3)),
    (2, "Thunder Chorus", "THUNDER_LANES", dict(power=1.15, target=3, axis=AX["v"], stun=1)),
    (3, "Tide of Bells", "TIDE_LANES", dict(power=1.1, target=3, axis=AX["h"], push=2)),
    (4, "Thorn Crown", "THORN_RING", dict(power=1.3, poison=3, radius=2)),
    (5, "Toll of Dread", "FEAR", dict(target=2)),
    (6, "Lonely Echo", "SELF_HEAL", dict(heal=0.06)),
    (6, "Thunder Chorus", "THUNDER_LANES", dict(power=1.15, target=3, axis=AX["h"], stun=1))]),
}

# ---------------------------------------------------------------- units
PLACEHOLDER = "res://assets/art/characters_v2/"
CAMPAIGN_ART = "res://assets/art/campaign_20261019/"
NEW_UNITS = {
 # key: (display, art, region, footprint, role, stats(hp,atk,def,matk,mdef), actions, extra)
 "bramble_creeper": ("Bramble Creeper", None, None, 1, -1, (170,18,28,16,26), [T_RING], {"art": "res://assets/art/expansion_20261210/bramble_creeper.png", "region": (40, 560, 420, 420)}),
 "eclipse_cultist": ("Eclipse Cultist", None, None, 1, 8, (140,10,24,22,28), [T_ECLIPSE], {"art": "res://assets/art/expansion_20261210/eclipse_cultist.png", "region": (238, 190, 487, 487)}),
 "briar_huntmaster": ("Briar Huntmaster", None, None, 2, -1, (760,30,40,24,38), None, {"art": "res://assets/art/expansion_20261210/briar_huntmaster.png", "region": (390, 300, 420, 420)}),
 "bone_sentinel": ("Bone Sentinel", None, None, 2, -1, (780,31,42,26,40), None, {"art": "res://assets/art/expansion_20261210/bone_sentinel.png", "region": (154, 2, 716, 716)}),
 "bramble_heart": ("Bramble Heart", None, None, 2, -1, (800,28,40,30,42), None, {"art": "res://assets/art/expansion_20261210/bramble_heart.png", "region": (190, 280, 560, 560)}),
 "rootbound_king": ("Rootbound King", None, None, 2, -1, (820,32,42,26,40), None, {"art": "res://assets/art/expansion_20261210/rootbound_king.png", "region": (95, 0, 1065, 1065)}),
 "tide_priestess": ("Tide Priestess", None, None, 2, -1, (860,26,40,33,44), None, {"art": "res://assets/art/expansion_20261210/tide_priestess.png", "region": (201, 107, 486, 486)}),
 "brine_king": ("Brine King", None, None, 2, -1, (900,32,44,28,42), None, {"art": "res://assets/art/expansion_20261210/brine_king.png", "region": (256, 0, 1024, 1024)}),
 "thunderhawk": ("Thunderhawk", None, None, 2, -1, (900,30,42,35,42), None, {"art": "res://assets/art/expansion_20261210/thunderhawk.png", "region": (180, 840, 420, 420)}),
 "iron_warlord": ("Iron Warlord", None, None, 2, -1, (980,33,48,26,42), None, {"art": "res://assets/art/expansion_20261210/iron_warlord.png", "region": (186, 130, 487, 487)}),
 "ashen_echo": ("Ashen Echo", None, None, 2, -1, (960,28,42,36,46), None, {"art": "res://assets/art/expansion_20261210/ashen_echo.png", "region": (93, 0, 1054, 1054)}),
 "hollow_bellwarden": ("Hollow Bellwarden", None, None, 2, -1, (1000,30,44,36,48), None, {"art": "res://assets/art/expansion_20261210/hollow_bellwarden.png", "region": (93, 0, 1050, 1050)}),
 "bell_caller": ("Bell Caller", None, None, 2, -1, (1100,36,48,38,48), None, {"art": "res://assets/art/expansion_20261210/bell_caller.png", "region": (260, 170, 480, 480)}),
}
# Reused definitions already in the content catalog (art and keys kept).
REUSED = {
 "thorn_stalker": dict(ordinary=True, stats=(150,20,26,10,24), actions=[T_VENOM]),
 "ruins_archer": dict(ordinary=True, stats=(150,20,24,10,24), actions=[T_ARROW]),
 "tide_acolyte": dict(ordinary=True, stats=(150,12,24,22,28), actions=[T_TIDE]),
 "storm_weaver": dict(ordinary=True, stats=(145,10,24,23,28), actions=[T_THUNDER]),
 "iron_breaker": dict(ordinary=True, stats=(190,22,36,8,26), actions=[T_SHOVE]),
 "thorn_matron": dict(ordinary=False, stats=(880,32,42,32,42), actions=BOSS_ACTIONS["thorn_matron"]),
 "tidemaw": dict(ordinary=False, stats=(940,33,44,33,44), actions=BOSS_ACTIONS["tidemaw"]),
 "sky_titan": dict(ordinary=False, stats=(980,35,46,35,46), actions=BOSS_ACTIONS["sky_titan"]),
 "eclipse_regent": dict(ordinary=False, stats=(1000,32,44,36,46), actions=BOSS_ACTIONS["eclipse_regent"]),
}

# Balance pass 2026-12-09 (Mac validation): scales boss base HP so campaign_balance_test's
# optimized-pincer budget at recommended_level+1 rises gradually (about 8 at stage 6 to 12 at
# stage 20) instead of reaching 14-18 pincers in acts 3-4. Measured, not guessed: see
# docs/PROJECT_HANDOFF.md. Applied to the stats tuples below before any file is written.
BOSS_HP_SCALE = {
 "briar_huntmaster": 0.955, "bone_sentinel": 0.937, "bramble_heart": 0.891, "rootbound_king": 0.88,
 "thorn_matron": 0.88, "tide_priestess": 0.909, "brine_king": 0.883, "tidemaw": 0.886,
 "thunderhawk": 0.893, "sky_titan": 0.827, "iron_warlord": 0.776, "ashen_echo": 0.774,
 "eclipse_regent": 0.78, "hollow_bellwarden": 0.80, "bell_caller": 0.70,
}
def _scaled(stats, key):
    return (round(stats[0] * BOSS_HP_SCALE.get(key, 1.0)),) + tuple(stats[1:])
for _k, _v in NEW_UNITS.items():
    NEW_UNITS[_k] = _v[:5] + (_scaled(_v[5], _k),) + _v[6:]
for _k, _v in REUSED.items():
    _v["stats"] = _scaled(_v["stats"], _k)

def region_and_art(rel):
    text = open(os.path.join(ROOT, "data/units/enemies", rel), encoding="utf-8").read()
    art_id = re.search(r'atlas = ExtResource\("([^"]+)"\)', text).group(1)
    art = re.search(r'\[ext_resource type="Texture2D"[^\]]*path="([^"]+)" id="%s"\]' % re.escape(art_id), text).group(1)
    r = re.search(r'region = Rect2\(([^)]*)\)', text).group(1)
    return art, tuple(int(float(v)) for v in r.split(","))

def unit_tres(key, display, art, region, footprint, role, stats, actions, stages, boss):
    hp, atk, de, matk, mdef = stats
    head = ['[gd_resource type="Resource" script_class="UnitDefinition" format=3]',
            '[ext_resource type="Script" path="res://scripts/content/unit_definition.gd" id="u"]',
            f'[ext_resource type="Texture2D" path="{art}" id="art"]']
    if not boss:
        # Ordinary enemies need three (empty) link-skill slots to pass catalog validation.
        head.append('[ext_resource type="Resource" path="res://data/skills/none.tres" id="none"]')
    for i, a in enumerate(actions):
        head.append(f'[ext_resource type="Resource" path="res://data/encounter_actions/{a}.tres" id="a{i}"]')
    body = ['', '[sub_resource type="AtlasTexture" id="Portrait"]', 'atlas = ExtResource("art")',
            'region = Rect2(%d, %d, %d, %d)' % region, 'filter_clip = true', '', '[resource]',
            'script = ExtResource("u")', f'role = {role}', 'allegiance = 1', f'unit_key = &"{key}"',
            f'display_name = {gd_str(display)}', f'max_hp = {hp}', f'attack = {atk}', f'defense = {de}',
            f'magic_attack = {matk}', f'magic_defense = {mdef}', f'footprint = {footprint}']
    if boss: body.append('is_boss = true')
    else: body += [f'link_skill_{i} = ExtResource("none")' for i in (1, 2, 3)]
    body += ['portrait = SubResource("Portrait")', 'full_body = ExtResource("art")']
    body.append('xp_reward = %d' % (25 if boss else 5))
    if not boss: body.append('hp_growth = 0.08')
    body.append('allowed_stages = Array[int]([%s])' % ", ".join(str(s) for s in sorted(stages)))
    body.append('encounter_actions = Array[Resource]([%s])' % ", ".join(f'ExtResource("a{i}")' for i in range(len(actions))))
    return "\n".join(head + body) + "\n"

def set_field(text, field, value):
    """Replace or append a [resource] field line."""
    pat = re.compile(r'^%s = .*$' % re.escape(field), re.M)
    if pat.search(text): return pat.sub(lambda m: f'{field} = {value}', text, count=1)
    return text.rstrip("\n") + f"\n{field} = {value}\n"

def drop_field(text, field):
    return re.sub(r'^%s = .*\n' % re.escape(field), '', text, flags=re.M)

def patch_reused(key, spec, stages):
    path = os.path.join(ROOT, "data/units/enemies", key + ".tres")
    text = open(path, encoding="utf-8").read()
    # Remove previous generator ext_resources, then add current actions.
    text = re.sub(r'^\[ext_resource type="Resource" path="res://data/encounter_actions/x_[^"]+" id="xa\d+"\]\n', '', text, flags=re.M)
    ext = "".join(f'[ext_resource type="Resource" path="res://data/encounter_actions/{a}.tres" id="xa{i}"]\n' for i, a in enumerate(spec["actions"]))
    idx = text.index("[sub_resource") if "[sub_resource" in text else text.index("[resource]")
    text = text[:idx] + ext + ("\n" if not text[:idx].endswith("\n\n") else "") + text[idx:]
    for f in ["encounter_enabled", "boss_style", "summon", "summon_interval", "move_steps"]:
        text = drop_field(text, f)
    hp, atk, de, matk, mdef = spec["stats"]
    for f, v in [("max_hp", hp), ("attack", atk), ("defense", de), ("magic_attack", matk), ("magic_defense", mdef)]:
        text = set_field(text, f, v)
    if not spec["ordinary"]: text = set_field(text, "role", -1)
    else: text = set_field(text, "hp_growth", 0.08)
    text = set_field(text, "allowed_stages", 'Array[int]([%s])' % ", ".join(str(s) for s in sorted(stages)))
    text = set_field(text, "encounter_actions", 'Array[Resource]([%s])' % ", ".join(f'ExtResource("xa{i}")' for i in range(len(spec["actions"]))))
    text = re.sub(r'\n{3,}', '\n\n', text)
    with open(path, "w", encoding="utf-8") as f: f.write(text)

def extend_allowed(rel, stages):
    path = os.path.join(ROOT, "data/units/enemies", rel + ".tres")
    text = open(path, encoding="utf-8").read()
    m = re.search(r'^allowed_stages = Array\[int\]\(\[([^\]]*)\]\)$', text, re.M)
    current = {int(v) for v in m.group(1).split(",") if v.strip()} if m else set()
    if not current: return  # empty list already allows every stage
    merged = sorted(current | set(stages))
    text = set_field(text, "allowed_stages", 'Array[int]([%s])' % ", ".join(map(str, merged)))
    with open(path, "w", encoding="utf-8") as f: f.write(text)

# ---------------------------------------------------------------- stages
# Unit path aliases.
P = {k: f"res://data/units/enemies/{k}.tres" for k in REUSED}
P.update({k: f"res://data/units/enemies/expansion/{k}.tres" for k in NEW_UNITS})
for k in ["slime_blue", "slime_green", "slime_red", "skeleton_sword", "skeleton_axe", "skeleton_bow", "skeleton_mage",
          "goblin_sword", "goblin_axe", "goblin_bow"]:
    P[k] = f"res://data/units/enemies/new_roster/{k}.tres"
for k in ["skeleton_flame_warden", "goblin_war_drummer", "goblin_self_mender", "goblin_caster_guard", "goblin_hexbinder"]:
    P[k] = f"res://data/units/enemies/campaign/{k}.tres"
FILLERS = {"slime_blue", "slime_green", "slime_red", "skeleton_sword", "skeleton_axe", "skeleton_bow",
           "goblin_sword", "goblin_axe", "goblin_bow"}

POS = {
 3: [(1,1),(4,1),(2,3)],
 4: [(0,1),(5,1),(2,0),(3,3)],
 6: [(0,0),(2,0),(4,0),(1,2),(3,2),(5,2)],
 8: [(0,0),(2,0),(3,0),(5,0),(0,2),(2,2),(3,2),(5,2)],
 10: [(0,0),(2,0),(3,0),(5,0),(0,2),(2,2),(3,2),(5,2),(1,4),(4,4)],
 12: [(0,0),(2,0),(3,0),(5,0),(0,2),(2,2),(3,2),(5,2),(0,4),(2,4),(3,4),(5,4)],
}
BOSS_POS = [(2,1),(0,0),(5,0)]

BG = {
 "hexroot": "res://assets/art/campaign_20261019/hexroot_sanctum.png",
 "marsh": "res://assets/art/backgrounds/slime_marsh_v1.png",
 "alpine": "res://assets/art/backgrounds/alpine_valley_v1.png",
 "stockade": "res://assets/art/campaign_20261019/ironfang_stockade.png",
 "crypt": "res://assets/art/backgrounds/skeleton_crypt_v1.png",
 "ossuary": "res://assets/art/campaign_20261019/cinder_ossuary.png",
 "thorn": "res://assets/art/backgrounds/thorn_forest_v1.png",
 "saltmarsh": "res://assets/art/backgrounds/saltmarsh_shore_v1.png",
 "storm": "res://assets/art/backgrounds/storm_cliffs_v1.png",
 "belltower": "res://assets/art/backgrounds/bell_tower_v1.png",
 "fortress": "res://assets/art/backgrounds/ruined_fortress_v1.png",
}

def W(title, units, hp=None):
    return (title, units, hp)

# number: (name, bg, recommended, enemy_level, multiplier, boss, victory, waves[...]); the boss wave is appended.
STAGES = {
 6: ("Thornwood Verge", "thorn", 10, 8, 1.25, "briar_huntmaster", "The Briar Huntmaster has fallen!", [
    W("Rustling Underbrush", ["thorn_stalker","slime_green","slime_green"]),
    W("Venom in the Leaves", ["thorn_stalker","thorn_stalker","slime_red","goblin_bow"]),
    W("The Hunting Party", ["thorn_stalker","thorn_stalker","slime_green","slime_green","slime_red","goblin_sword"], 0.85)],
    ["slime_green","slime_green"]),
 7: ("Fallen Watchtower", "thorn", 10, 9, 1.25, "bone_sentinel", "The Bone Sentinel has fallen!", [
    W("Arrows from the Ruin", ["ruins_archer","slime_green","goblin_sword"]),
    W("Crossfire", ["ruins_archer","thorn_stalker","slime_red","goblin_bow"]),
    W("The Watch Holds", ["ruins_archer","ruins_archer","thorn_stalker","thorn_stalker","slime_green","slime_green","goblin_sword","goblin_sword"], 0.8)],
    ["goblin_bow","goblin_bow"]),
 8: ("Bramble Hollow", "thorn", 11, 10, 1.25, "bramble_heart", "The Bramble Heart has fallen!", [
    W("Creeping Vines", ["bramble_creeper","slime_green","slime_green"]),
    W("Thorns Close In", ["bramble_creeper","thorn_stalker","slime_red","goblin_sword"]),
    W("The Overgrown Path", ["bramble_creeper","bramble_creeper","thorn_stalker","ruins_archer","slime_red","slime_red","goblin_bow","goblin_bow"], 0.8)],
    ["slime_red","slime_red"]),
 9: ("Rootheart Grove", "thorn", 12, 10, 1.2, "rootbound_king", "The Rootbound King has fallen!", [
    W("Old Roots", ["thorn_stalker","ruins_archer","bramble_creeper"]),
    W("Grove Sentries", ["thorn_stalker","thorn_stalker","ruins_archer","bramble_creeper","slime_red","goblin_sword"]),
    W("Heart of the Grove", ["thorn_stalker","thorn_stalker","ruins_archer","ruins_archer","bramble_creeper","bramble_creeper","slime_red","slime_red","goblin_bow","goblin_bow"], 0.75)],
    ["goblin_sword","goblin_sword"]),
 10: ("Matron's Throne", "thorn", 13, 11, 1.2, "thorn_matron", "Veyra, the Thorn Matron, is free!", [
    W("Thorn Court", ["thorn_stalker","bramble_creeper","ruins_archer","slime_green"]),
    W("Briar Guard", ["thorn_stalker","thorn_stalker","ruins_archer","ruins_archer","slime_red","slime_red"]),
    W("Venom Gardens", ["bramble_creeper","bramble_creeper","thorn_stalker","thorn_stalker","goblin_bow","goblin_bow","slime_green","slime_green"], 0.8),
    W("The Matron's Brood", ["thorn_stalker","thorn_stalker","ruins_archer","ruins_archer","bramble_creeper","bramble_creeper","slime_red","slime_red","slime_red","slime_red"], 0.7)],
    ["slime_red","slime_red"]),
 11: ("Saltmarsh Shore", "saltmarsh", 14, 12, 1.3, "tide_priestess", "The Tide Priestess lays down her staff!", [
    W("Low Tide", ["tide_acolyte","slime_blue","slime_blue"]),
    W("Undertow", ["tide_acolyte","thorn_stalker","slime_blue","skeleton_bow"]),
    W("Rising Water", ["tide_acolyte","tide_acolyte","thorn_stalker","thorn_stalker","slime_blue","slime_blue","slime_red","skeleton_bow"], 0.8)],
    ["slime_blue","slime_blue"]),
 12: ("Drowned Causeway", "saltmarsh", 14, 12, 1.3, "brine_king", "The Brine King has fallen!", [
    W("Sunken Stones", ["tide_acolyte","bramble_creeper","slime_blue"]),
    W("Brine and Bramble", ["tide_acolyte","bramble_creeper","thorn_stalker","skeleton_bow"]),
    W("The Flooded Road", ["tide_acolyte","tide_acolyte","bramble_creeper","bramble_creeper","thorn_stalker","thorn_stalker","slime_red","slime_red"], 0.8)],
    ["slime_red","slime_red"]),
 13: ("Tidemaw Grotto", "saltmarsh", 15, 13, 1.3, "tidemaw", "Neris, the Tidemaw, sinks into calm water!", [
    W("Grotto Mouth", ["tide_acolyte","ruins_archer","slime_blue"]),
    W("Echoing Caves", ["tide_acolyte","tide_acolyte","thorn_stalker","ruins_archer","skeleton_bow","slime_blue"]),
    W("The Deep Pool", ["tide_acolyte","tide_acolyte","thorn_stalker","thorn_stalker","ruins_archer","ruins_archer","slime_red","slime_red","skeleton_bow","skeleton_bow"], 0.75)],
    ["slime_blue","slime_blue"]),
 14: ("Stormspire Cliffs", "storm", 16, 14, 1.3, "thunderhawk", "The Thunderhawk comes to rest!", [
    W("Gathering Clouds", ["storm_weaver","slime_blue","skeleton_bow"]),
    W("Static Air", ["storm_weaver","tide_acolyte","skeleton_bow","slime_red"]),
    W("The Cliff Path", ["storm_weaver","storm_weaver","tide_acolyte","tide_acolyte","skeleton_bow","skeleton_bow","slime_red","slime_red"], 0.8)],
    ["skeleton_bow","skeleton_bow"]),
 15: ("Titan's Peak", "storm", 17, 15, 1.3, "sky_titan", "Orun, the Storm Titan, lowers the sky!", [
    W("Thunderhead", ["storm_weaver","tide_acolyte","thorn_stalker"]),
    W("Storm Wall", ["storm_weaver","storm_weaver","tide_acolyte","thorn_stalker","skeleton_bow","skeleton_bow"]),
    W("Lightning Fields", ["storm_weaver","storm_weaver","tide_acolyte","tide_acolyte","thorn_stalker","thorn_stalker","slime_red","slime_red"], 0.8),
    W("Eye of the Storm", ["storm_weaver","storm_weaver","storm_weaver","tide_acolyte","tide_acolyte","tide_acolyte","thorn_stalker","thorn_stalker","skeleton_bow","skeleton_bow","skeleton_bow","skeleton_bow"], 0.7)],
    ["storm_weaver","storm_weaver"]),
 16: ("Iron Pass", "fortress", 18, 16, 1.35, "iron_warlord", "The Iron Warlord has fallen!", [
    W("Iron Footsteps", ["iron_breaker","skeleton_sword","goblin_axe"]),
    W("Battering Line", ["iron_breaker","storm_weaver","thorn_stalker","skeleton_axe"]),
    W("The Pass Holds", ["iron_breaker","iron_breaker","storm_weaver","storm_weaver","thorn_stalker","thorn_stalker","goblin_axe","goblin_axe"], 0.8)],
    ["skeleton_axe","skeleton_axe"]),
 17: ("Shattered Road", "fortress", 18, 17, 1.35, "ashen_echo", "The Ashen Echo burns out!", [
    W("Embers Return", ["skeleton_mage","skeleton_flame_warden","skeleton_sword"]),
    W("Old Foes", ["skeleton_flame_warden","storm_weaver","iron_breaker","skeleton_axe"]),
    W("Road of Echoes", ["skeleton_mage","skeleton_mage","skeleton_flame_warden","skeleton_flame_warden","storm_weaver","storm_weaver","iron_breaker","iron_breaker"], 0.8)],
    ["skeleton_sword","skeleton_sword"]),
 18: ("Eclipse Gate", "fortress", 19, 17, 1.35, "eclipse_regent", "Nyx, the Eclipse Regent, lets the light through!", [
    W("Dimming Light", ["eclipse_cultist","slime_red","skeleton_bow"]),
    W("Shadow Tiles", ["eclipse_cultist","tide_acolyte","bramble_creeper","goblin_bow"]),
    W("The Gate Opens", ["eclipse_cultist","eclipse_cultist","tide_acolyte","tide_acolyte","bramble_creeper","bramble_creeper","skeleton_axe","skeleton_axe"], 0.8)],
    ["goblin_axe","goblin_axe"]),
 19: ("Bell Tower", "belltower", 20, 18, 1.35, "hollow_bellwarden", "The Hollow Bellwarden falls silent!", [
    W("The Tower Stair", ["eclipse_cultist","goblin_caster_guard","goblin_sword"]),
    W("Voices in the Bell", ["goblin_hexbinder","goblin_self_mender","goblin_caster_guard","goblin_bow"]),
    W("Ringing Halls", ["eclipse_cultist","eclipse_cultist","goblin_hexbinder","goblin_self_mender","goblin_caster_guard","goblin_caster_guard","goblin_axe","goblin_axe"], 0.8)],
    ["goblin_sword","goblin_sword"]),
 20: ("Seal's Heart", "belltower", 21, 19, 1.3, "bell_caller", "The bell rings once, and the seal is whole.", [
    W("The Last Threshold", ["eclipse_cultist","storm_weaver","tide_acolyte"]),
    W("Fear and Thorns", ["goblin_war_drummer","bramble_creeper","thorn_stalker","goblin_self_mender"]),
    W("Storm over the Seal", ["storm_weaver","storm_weaver","tide_acolyte","tide_acolyte","eclipse_cultist","eclipse_cultist","slime_red","slime_red"], 0.8),
    W("The Bell's Chorus", ["eclipse_cultist","eclipse_cultist","storm_weaver","storm_weaver","tide_acolyte","tide_acolyte","bramble_creeper","bramble_creeper","goblin_war_drummer","goblin_self_mender","skeleton_axe","goblin_axe"], 0.7)],
    ["skeleton_sword","skeleton_sword"]),
}

def wave_tres(stage, index, title, units, level, hp_mult, off_mult):
    ids = {}
    head = ['[gd_resource type="Resource" script_class="WaveDefinition" format=3]',
            '[ext_resource type="Script" path="res://scripts/content/unit_definition.gd" id="u"]',
            '[ext_resource type="Script" path="res://scripts/content/wave_definition.gd" id="w"]']
    for u in units:
        if u not in ids:
            ids[u] = f"e{len(ids)}"
            head.append(f'[ext_resource type="Resource" path="{P[u]}" id="{ids[u]}"]')
    boss = units[0] in BOSS_ACTIONS or units[0] in ("thorn_matron", "tidemaw", "sky_titan", "eclipse_regent")
    positions = BOSS_POS[:len(units)] if boss else POS[len(units)]
    crowd = len(units) >= 8 and not boss
    intervals = [3 if (crowd and u in FILLERS) else 0 for u in units]
    body = ['', '[resource]', 'script = ExtResource("w")', f'enemy_level = {level}',
            f'reward_xp = {40 + level*12 if not boss else 120 + level*20}',
            f'wave_key = &"stage_{stage:03d}_wave_{index:02d}"', f'title = {gd_str(title)}',
            'enemies = Array[ExtResource("u")]([%s])' % ", ".join(f'ExtResource("{ids[u]}")' for u in units),
            'positions = Array[Vector2i]([%s])' % ", ".join(f"Vector2i({x}, {y})" for x, y in positions),
            'random_spawn_patterns = 31']
    if any(intervals): body.append('action_intervals = Array[int]([%s])' % ", ".join(map(str, intervals)))
    body += [f'hp_multiplier = {hp_mult:g}', f'offense_multiplier = {off_mult:g}']
    return "\n".join(head + body) + "\n"

# Boss waves keep the stage HP multiplier and use a shared offense multiplier. 2026-12-09 lowered it
# to 1.2 (act 3-4 bosses at 1.3-1.4 left lone survivors); 2026-12-14 "C" balance pass (user pick,
# measured on Linux headless, docs/BALANCE_PASS_20261214.md) raises it to 1.3 with per-boss overrides.
BOSS_WAVE_OFFENSE = 1.3
# The user asked for a clearly stronger final boss (2026-12-09). Measured on Mac: 1.3 left stage 20
# about as hard as stage 16 (5/10 vs 6/10 fixed-level wins); 1.6 makes it the act-4 low (4/10);
# 1.75 became a wall (7-12 losses before the first clear). Boss HP above 0.70 changed nothing measurable.
FINAL_BOSS_OFFENSE = 1.6
# Per-boss offense overrides for the boss wave (2026-12-14). Thorn Matron and Eclipse Regent were
# spikes (14/20 and 11/20 fixed-level wins); Hollow Bellwarden's kit was weak (20/20), so it gets much
# more offense and a slightly higher BOSS_HP_SCALE (0.80; higher breaks the 12-pincer budget).
BOSS_OFFENSE = {"thorn_matron": 1.2, "eclipse_regent": 1.15, "hollow_bellwarden": 1.8}
# Ordinary (non-boss) waves of stages 6-19 add these to their HP and offense multipliers
# (2026-12-14), so ordinary waves wear the party down more. Stage 20 is left alone because its
# 12-enemy wave is already the known stall point.
ORDINARY_OFFENSE_BONUS = {n: 0.15 for n in range(6, 20)}
ORDINARY_HP_BONUS = {n: 0.15 for n in range(6, 20)}

BOSS_NAMES = {"thorn_matron": "Veyra, the Thorn Matron", "tidemaw": "Neris, the Tidemaw",
              "sky_titan": "Orun, the Storm Titan", "eclipse_regent": "Nyx, the Eclipse Regent"}

def build():
    for key, a in ACTIONS.items(): write_action(key, a)
    # Which stages each unit appears in.
    usage = {}
    for n, (name, bg, rec, lvl, mult, boss, vic, waves, guards) in STAGES.items():
        for _, units, _ in waves:
            for u in units: usage.setdefault(u, set()).add(n)
        for u in [boss] + guards: usage.setdefault(u, set()).add(n)
    for key, (display, art, region, fp, role, stats, actions, extra) in NEW_UNITS.items():
        if "from" in extra: art, region = region_and_art(extra["from"])
        if "art" in extra: art, region = extra["art"], extra["region"]
        acts = actions if actions else BOSS_ACTIONS[key]
        write(f"data/units/enemies/expansion/{key}.tres",
              unit_tres(key, display, art, region, fp, role, stats, acts, usage.get(key, set()), fp == 2))
    for key, spec in REUSED.items(): patch_reused(key, spec, usage.get(key, set()))
    for u in ["slime_blue", "slime_green", "slime_red", "skeleton_sword", "skeleton_axe", "skeleton_bow", "skeleton_mage",
              "goblin_sword", "goblin_axe", "goblin_bow"]:
        extend_allowed("new_roster/" + u, usage.get(u, set()))
    for u in ["skeleton_flame_warden", "goblin_war_drummer", "goblin_self_mender", "goblin_caster_guard", "goblin_hexbinder"]:
        extend_allowed("campaign/" + u, usage.get(u, set()))
    for n, (name, bg, rec, lvl, mult, boss, vic, waves, guards) in STAGES.items():
        folder = f"data/stages/stage_{n:03d}"
        all_waves = list(waves) + [W(BOSS_NAMES.get(boss, NEW_UNITS.get(boss, (boss,))[0]), [boss] + guards, None)]
        refs = []
        for i, (title, units, hp) in enumerate(all_waves, start=1):
            is_boss = i == len(all_waves)
            write(f"{folder}/waves/wave_{i:02d}.tres",
                  wave_tres(n, i, title, units, lvl + (1 if is_boss else 0),
                            (hp if hp else mult) if is_boss else round((hp if hp else mult) + ORDINARY_HP_BONUS.get(n, 0.0), 2),
                            BOSS_OFFENSE.get(boss, FINAL_BOSS_OFFENSE if n == max(STAGES) else BOSS_WAVE_OFFENSE)
                            if is_boss else round(mult + ORDINARY_OFFENSE_BONUS.get(n, 0.0), 2)))
            refs.append(f"res://{folder}/waves/wave_{i:02d}.tres")
        story = STORY[n]
        head = ['[gd_resource type="Resource" script_class="StageDefinition" format=3]',
                f'[ext_resource type="Texture2D" path="{BG[bg]}" id="background"]',
                '[ext_resource type="Script" path="res://scripts/content/stage_definition.gd" id="s"]',
                '[ext_resource type="Script" path="res://scripts/content/wave_definition.gd" id="w"]']
        head += [f'[ext_resource type="Resource" path="{r}" id="w{i}"]' for i, r in enumerate(refs)]
        body = ['', '[resource]', 'script = ExtResource("s")', f'stage_key = &"stage_{n:03d}"', f'stage_number = {n}',
                f'display_name = {gd_str(name)}', f'recommended_level = {rec}', f'victory_title = "Stage {n} Clear"',
                f'victory_message = {gd_str(vic)}',
                'waves = Array[ExtResource("w")]([%s])' % ", ".join(f'ExtResource("w{i}")' for i in range(len(refs))),
                'background = ExtResource("background")',
                'story_pages = PackedStringArray(%s)' % ", ".join(gd_str(p) for p in story)]
        write(f"{folder}/stage.tres", "\n".join(head + body) + "\n")
    # Campaign list.
    path = os.path.join(ROOT, "data/campaigns/main_campaign.tres")
    text = open(path, encoding="utf-8").read()
    text = re.sub(r'^\[ext_resource type="Resource" path="res://data/stages/stage_0(0[6-9]|1\d|20)/stage.tres" id="stage\d+"\]\n', '', text, flags=re.M)
    ext = "".join(f'[ext_resource type="Resource" path="res://data/stages/stage_{n:03d}/stage.tres" id="stage{n}"]\n' for n in STAGES)
    anchor = '[ext_resource type="Resource" path="res://data/stages/stage_000/stage.tres" id="tutorial"]\n'
    text = text.replace(anchor, ext + anchor)
    ids = ", ".join(f'ExtResource("stage{n}")' for n in range(1, 21))
    text = re.sub(r'^stages = .*$', 'stages = Array[ExtResource("stage_type")]([%s])' % ids, text, flags=re.M)
    open(path, "w", encoding="utf-8").write(text)
    # Catalog: append new expansion units after existing entries (allies stay first).
    path = os.path.join(ROOT, "data/catalogs/game_content.tres")
    text = open(path, encoding="utf-8").read()
    text = re.sub(r'^\[ext_resource type="Resource" path="res://data/units/enemies/expansion/[^"]+" id="xu\d+"\]\n', '', text, flags=re.M)
    text = re.sub(r', ExtResource\("xu\d+"\)', '', text)
    ext = "".join(f'[ext_resource type="Resource" path="res://data/units/enemies/expansion/{k}.tres" id="xu{i}"]\n' for i, k in enumerate(NEW_UNITS))
    idx = text.index("[resource]")
    text = text[:idx] + ext + "\n" + text[idx:]
    text = re.sub(r'^(units = Array\[ExtResource\("unit_type"\)\]\(\[.*?)\]\)$',
                  lambda m: m.group(1) + "".join(f', ExtResource("xu{i}")' for i in range(len(NEW_UNITS))) + "])", text, flags=re.M)
    text = re.sub(r'\n{3,}', '\n\n', text)
    open(path, "w", encoding="utf-8").write(text)
    # Stage 5 ending now leads into act 2.
    path = os.path.join(ROOT, "data/stages/stage_005/stage.tres")
    text = open(path, encoding="utf-8").read()
    old = gd_str(S5_LAST_PAGE_OLD); new = gd_str(S5_LAST_PAGE_NEW)
    if old in text: text = text.replace(old, new)
    assert new in text, "stage 5 ending not found"
    open(path, "w", encoding="utf-8").write(text)
    print("actions", len(ACTIONS), "new units", len(NEW_UNITS), "stages", len(STAGES))

if __name__ == "__main__":
    build()
