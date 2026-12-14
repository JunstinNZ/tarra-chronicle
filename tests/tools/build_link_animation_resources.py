"""Wrap unchanged downloaded PNGs in editable Godot SpriteFrames resources."""
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "data/effects"

def save(name, externals, subresources, textures):
    frames = ",\n".join('{"duration":1.0,"texture":' + t + '}' for t in textures)
    source = ('[gd_resource type="SpriteFrames" format=3]\n' + externals + '\n' +
              subresources + '\n[resource]\nanimations = [{\n"frames": [' + frames +
              '],\n"loop":false,\n"name": &"default",\n"speed":24.0\n}]\n')
    (OUT / (name + ".tres")).write_text(source, encoding="utf-8")

for name, filename in [("water_link", "Effect47.png"), ("holy_link", "Effect95.png")]:
    external = f'[ext_resource type="Texture2D" path="res://assets/art/effects/soluna/{filename}" id="1"]'
    subs = '\n'.join(f'[sub_resource type="AtlasTexture" id="f{i}"]\natlas = ExtResource("1")\nregion = Rect2({i%4*128},{i//4*128},128,128)\n' for i in range(16))
    save(name, external, subs, [f'SubResource("f{i}")' for i in range(16)])
external = '\n'.join(f'[ext_resource type="Texture2D" path="res://assets/art/effects/calinou/{i}.png" id="f{i}"]' for i in range(11))
save("lightning_link", external, "", [f'ExtResource("f{i}")' for i in range(11)])

for name, variant in [("sword_link", 1), ("axe_link", 2), ("bow_link", 5)]:
    files = sorted((ROOT / "assets/art/effects/cethiel" / str(variant)).glob("*.png"))
    external = '\n'.join(f'[ext_resource type="Texture2D" path="res://{file.relative_to(ROOT).as_posix()}" id="f{i}"]' for i, file in enumerate(files))
    save(name, external, "", [f'ExtResource("f{i}")' for i in range(len(files))])
