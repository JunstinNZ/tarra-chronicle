"""Author real, editable Godot controls for the camp (not a runtime UI generator)."""
from pathlib import Path

root = Path(__file__).resolve().parents[2]
out = ['[gd_scene format=3]',
       '[ext_resource type="Script" path="res://scripts/flow/camp_screen.gd" id="script"]',
       '[ext_resource type="Texture2D" path="res://assets/art/camp_20261021/travelers_camp.png" id="background"]',
       '[ext_resource type="FontVariation" path="res://assets/ui/themes/body_font.tres" id="font"]',
       '[ext_resource type="FontVariation" path="res://assets/ui/themes/heading_font.tres" id="heading"]',
       '[ext_resource type="PackedScene" path="res://scenes/ui/unit_details.tscn" id="details"]',
       '[ext_resource type="PackedScene" path="res://scenes/ui/pause_menu.tscn" id="options"]',
       '[ext_resource type="Script" path="res://scripts/flow/camp_audio.gd" id="audio"]',
       '[ext_resource type="Resource" path="res://data/catalogs/game_content.tres" id="catalog"]',
       '[ext_resource type="Texture2D" path="res://assets/art/camp_20261021/training_book.png" id="book"]',
       '[ext_resource type="Texture2D" path="res://assets/art/camp_20261021/skill_crystal.png" id="crystal"]',
       '[ext_resource type="Texture2D" path="res://assets/ui/icons/camp/compass.svg" id="compass"]',
       '[ext_resource type="Texture2D" path="res://assets/ui/icons/camp/coin.svg" id="coin"]']

def style(key, color, border, margin=12, radius=10):
    out.extend([f'[sub_resource type="StyleBoxFlat" id="{key}"]',f'bg_color = Color({color})',f'border_color = Color({border})'])
    for side in ['left','right','top','bottom']:
        out.extend([f'border_width_{side} = 1',f'content_margin_{side} = {margin}.0'])
    for corner in ['top_left','top_right','bottom_left','bottom_right']: out.append(f'corner_radius_{corner} = {radius}')

style('Dark','0.025,0.07,0.075,0.94','0.65,0.56,0.37,1')
style('Ivory','0.95,0.92,0.83,0.98','0.70,0.59,0.38,1')
style('IvoryHover','1,0.97,0.88,1','0.94,0.78,0.42,1')
style('Selected','0.12,0.22,0.23,0.98','1,0.85,0.49,1',4)
style('Card','0.035,0.065,0.07,0.94','0.38,0.43,0.41,1',4)
style('GoldButton','0.075,0.15,0.16,1','0.90,0.76,0.43,1',16,18)
style('Disabled','0.07,0.10,0.105,0.95','0.32,0.35,0.34,1')
out.extend(['[sub_resource type="Theme" id="CampTheme"]','default_font = ExtResource("font")','default_font_size = 24',
            'Button/styles/normal = SubResource("Dark")','Button/styles/hover = SubResource("Selected")',
            'Button/styles/pressed = SubResource("Selected")','Button/styles/focus = SubResource("Selected")',
            'Button/styles/disabled = SubResource("Disabled")','Button/colors/font_color = Color(0.96,0.93,0.83,1)',
            'Label/colors/font_color = Color(0.96,0.93,0.83,1)', 'OptionButton/styles/normal = SubResource("Dark")',
            'CampStyles/styles/Selected = SubResource("Selected")', 'CampStyles/styles/Card = SubResource("Card")',
            '[sub_resource type="Gradient" id="ShadeGradient"]','offsets = PackedFloat32Array(0,0.25,0.5,1)',
            'colors = PackedColorArray(0.005,0.025,0.03,0.1, 0.005,0.025,0.03,0.05, 0.005,0.025,0.03,0.88, 0.005,0.025,0.03,0.97)',
            '[sub_resource type="GradientTexture2D" id="ShadeTexture"]','gradient = SubResource("ShadeGradient")','fill_from = Vector2(0,0)','fill_to = Vector2(0,1)'])

def node(name, kind, parent=None, **props):
    out.append(f'[node name="{name}" type="{kind}"'+(f' parent="{parent}"' if parent is not None else '')+']')
    for k,v in props.items(): out.append(f'{k} = {v}')
def full(name, kind, parent='.', **props):
    node(name,kind,parent,layout_mode=1,anchors_preset=15,anchor_right=1.0,anchor_bottom=1.0,grow_horizontal=2,grow_vertical=2,**props)
def label(name,parent,text='',size=24,**props):
    node(name,'Label',parent,layout_mode=2,text='"'+text+'"',**{'theme_override_font_sizes/font_size':size},**props)
def button(name,parent,text,height=64,**props):
    node(name,'Button',parent,layout_mode=2,custom_minimum_size=f'Vector2(0,{height})',text='"'+text+'"',**props)

full('CampScreen','Control',None,theme='SubResource("CampTheme")',script='ExtResource("script")',catalog='ExtResource("catalog")')
full('Background','TextureRect',texture='ExtResource("background")',expand_mode=1,stretch_mode=6,mouse_filter=2)
full('Shade','TextureRect',texture='SubResource("ShadeTexture")',expand_mode=1,mouse_filter=2)
full('Margin','MarginContainer',**{f'theme_override_constants/margin_{side}':v for side,v in [('left',24),('right',24),('top',20),('bottom',20)]})
node('Layout','VBoxContainer','Margin',layout_mode=2,**{'theme_override_constants/separation':12})
node('Scroll','ScrollContainer','Margin/Layout',layout_mode=2,size_flags_vertical=3,horizontal_scroll_mode=0)
body='Margin/Layout/Scroll/Body'
node('Body','VBoxContainer','Margin/Layout/Scroll',layout_mode=2,size_flags_horizontal=3,size_flags_vertical=3,**{'theme_override_constants/separation':10})
node('Top','HBoxContainer',body,layout_mode=2)
label('Brand',body+'/Top','TARRA / CHRONICLE',18,size_flags_horizontal=3)
node('Coin','TextureRect',body+'/Top',layout_mode=2,custom_minimum_size='Vector2(34,0)',texture='ExtResource("coin")',expand_mode=1,stretch_mode=5,mouse_filter=2)
label('Gold',body+'/Top','0 G',26,**{'theme_override_styles/normal':'SubResource("Dark")'})
node('Settings','Button',body+'/Top',layout_mode=2,custom_minimum_size='Vector2(56,56)',text='"≡"')
label('Title',body,"Travelers’ Camp",44,autowrap_mode=3,**{'theme_override_fonts/font':'ExtResource("heading")','theme_override_colors/font_shadow_color':'Color(0,0.02,0.025,1)','theme_override_constants/shadow_offset_x':2,'theme_override_constants/shadow_offset_y':2})
node('ScenerySpace','Control',body,layout_mode=2,size_flags_vertical=3)
node('Journey','PanelContainer',body,layout_mode=2,**{'theme_override_styles/panel':'SubResource("Dark")'})
node('Row','HBoxContainer',body+'/Journey',layout_mode=2)
node('Compass','TextureRect',body+'/Journey/Row',layout_mode=2,custom_minimum_size='Vector2(72,0)',texture='ExtResource("compass")',expand_mode=1,stretch_mode=5,mouse_filter=2)
node('Text','VBoxContainer',body+'/Journey/Row',layout_mode=2,size_flags_horizontal=3)
label('Caption',body+'/Journey/Row/Text','Next Journey',18)
node('Stage','OptionButton',body+'/Journey/Row/Text',layout_mode=2,custom_minimum_size='Vector2(0,58)',fit_to_longest_item='false',**{'theme_override_font_sizes/font_size':25})
label('PartyHeading',body,'Expedition Party',26,**{'theme_override_fonts/font':'ExtResource("heading")'})
node('Party','HBoxContainer',body,layout_mode=2,**{'theme_override_constants/separation':8})
node('Summary','PanelContainer',body,layout_mode=2,custom_minimum_size='Vector2(0,240)',**{'theme_override_styles/panel':'SubResource("Ivory")'})
summary=body+'/Summary'
node('Row','HBoxContainer',summary,layout_mode=2,**{'theme_override_constants/separation':14})
node('Portrait','TextureRect',summary+'/Row',layout_mode=2,custom_minimum_size='Vector2(235,0)',expand_mode=1,stretch_mode=6,mouse_filter=2)
node('Info','VBoxContainer',summary+'/Row',layout_mode=2,size_flags_horizontal=3,**{'theme_override_constants/separation':7})
info=summary+'/Row/Info'
label('Identity',info,'Kain',28,autowrap_mode=3,**{'theme_override_colors/font_color':'Color(0.10,0.16,0.16,1)','theme_override_fonts/font':'ExtResource("heading")'})
label('Level',info,'Level 1',21,**{'theme_override_colors/font_color':'Color(0.18,0.24,0.24,1)'})
label('Stats',info,'',21,**{'theme_override_colors/font_color':'Color(0.10,0.16,0.16,1)'})
button('Details',info,'Detailed Stats',56,**{'theme_override_font_sizes/font_size':21})
label('ShopHeading',body,'Shop',26,**{'theme_override_fonts/font':'ExtResource("heading")'})
node('Shop','HBoxContainer',body,layout_mode=2,**{'theme_override_constants/separation':10})
for name,title,icon in [('Training','Experience Training','book'),('Fragments','Skill Fragments','crystal')]:
    button(name,body+'/Shop','',160,size_flags_horizontal=3,**{'theme_override_styles/normal':'SubResource("Ivory")','theme_override_styles/hover':'SubResource("IvoryHover")','theme_override_styles/focus':'SubResource("IvoryHover")','theme_override_styles/pressed':'SubResource("IvoryHover")'})
    p=body+'/Shop/'+name
    full('Content','HBoxContainer',p,offset_left=10,offset_top=10,offset_right=-10,offset_bottom=-10,mouse_filter=2,**{'theme_override_constants/separation':6})
    node('Art','TextureRect',p+'/Content',layout_mode=2,custom_minimum_size='Vector2(86,0)',texture=f'ExtResource("{icon}")',expand_mode=1,stretch_mode=5,mouse_filter=2)
    node('Text','VBoxContainer',p+'/Content',layout_mode=2,size_flags_horizontal=3,mouse_filter=2,**{'theme_override_constants/separation':4})
    label('Title',p+'/Content/Text',title,23,autowrap_mode=3,mouse_filter=2,**{'theme_override_colors/font_color':'Color(0.10,0.16,0.16,1)'})
    label('Subtitle',p+'/Content/Text','',17,autowrap_mode=3,mouse_filter=2,size_flags_vertical=3,**{'theme_override_colors/font_color':'Color(0.27,0.31,0.29,1)'})
    label('Price',p+'/Content/Text','Buy with Gold',23,horizontal_alignment=2,mouse_filter=2,**{'theme_override_colors/font_color':'Color(0.38,0.29,0.12,1)'})
label('Notice',body,'',18,autowrap_mode=3,visible='false',**{'theme_override_colors/font_color':'Color(0.83,0.80,0.67,1)'})
button('Depart','Margin/Layout','Depart for Next Stage',76,**{'theme_override_styles/normal':'SubResource("GoldButton")','theme_override_font_sizes/font_size':29})
button('TitleScreen','Margin/Layout','Return to Title',64,**{'theme_override_font_sizes/font_size':20})
full('Dialog','Control',visible='false')
full('Dim','ColorRect','Dialog',color='Color(0.005,0.015,0.02,0.86)')
full('Center','CenterContainer','Dialog')
node('Panel','PanelContainer','Dialog/Center',layout_mode=2,custom_minimum_size='Vector2(640,0)',**{'theme_override_styles/panel':'SubResource("Dark")'})
node('Body','VBoxContainer','Dialog/Center/Panel',layout_mode=2,**{'theme_override_constants/separation':16})
dialog='Dialog/Center/Panel/Body'
label('Title',dialog,'Shop',32,autowrap_mode=3)
label('Description',dialog,'',24,autowrap_mode=3)
button('Slot2',dialog,'Link Skill 2',82,autowrap_mode=3)
button('Slot3',dialog,'Link Skill 3',82,autowrap_mode=3)
button('Buy',dialog,'Buy',76)
button('Cancel',dialog,'Cancel',68)
out.append('[node name="UnitDetails" parent="." instance=ExtResource("details")]')
out.append('[node name="Options" parent="." instance=ExtResource("options")]')
out.append('camp_mode = true')
node('Audio','Node','.',script='ExtResource("audio")')
(root/'scenes/flow/camp_screen.tscn').write_text('\n\n'.join(out)+'\n',encoding='utf-8')

# Reusable party portrait tile: actual texture/labels and one large touch target.
card='''[gd_scene format=3]
[ext_resource type="Theme" path="res://assets/ui/themes/battle_theme.tres" id="theme"]
[node name="CampCard" type="Button"]
custom_minimum_size = Vector2(0,160)
size_flags_horizontal = 3
theme = ExtResource("theme")
clip_contents = true
[node name="Portrait" type="TextureRect" parent="."]
layout_mode = 1
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
offset_left = 4.0
offset_right = -4.0
offset_top = 4.0
offset_bottom = -4.0
expand_mode = 1
stretch_mode = 6
mouse_filter = 2
[node name="Footer" type="Control" parent="."]
layout_mode = 1
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
mouse_filter = 2
[node name="RoleShadow" type="TextureRect" parent="Footer"]
offset_left = 10.0
offset_top = 11.0
offset_right = 32.0
offset_bottom = 33.0
expand_mode = 1
stretch_mode = 5
modulate = Color(0.015,0.025,0.03,0.9)
mouse_filter = 2
[node name="Role" type="TextureRect" parent="Footer"]
offset_left = 8.0
offset_top = 9.0
offset_right = 30.0
offset_bottom = 31.0
expand_mode = 1
stretch_mode = 5
mouse_filter = 2
[node name="Level" type="Label" parent="Footer"]
anchor_left = 1.0
anchor_right = 1.0
offset_left = -63.0
offset_right = -7.0
offset_top = 7.0
offset_bottom = 29.0
theme_override_font_sizes/font_size = 16
theme_override_colors/font_color = Color(1,0.96,0.84,1)
theme_override_colors/font_outline_color = Color(0.025,0.045,0.05,0.95)
theme_override_constants/outline_size = 3
horizontal_alignment = 2
mouse_filter = 2
[node name="Name" type="Label" parent="Footer"]
anchor_top = 1.0
anchor_right = 1.0
anchor_bottom = 1.0
offset_left = 4.0
offset_right = -4.0
offset_top = -29.0
offset_bottom = -5.0
theme_override_font_sizes/font_size = 18
theme_override_colors/font_color = Color(1,0.96,0.84,1)
theme_override_colors/font_outline_color = Color(0.025,0.045,0.05,0.95)
theme_override_constants/outline_size = 4
horizontal_alignment = 1
text_overrun_behavior = 3
mouse_filter = 2
'''
(root/'scenes/ui/camp_card.tscn').write_text(card,encoding='utf-8')
