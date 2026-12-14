shader_type canvas_item;
render_mode unshaded;
uniform sampler2D fire_texture : filter_linear_mipmap, repeat_disable;
uniform float progress : hint_range(0.0,1.0)=0.0;
uniform float coverage : hint_range(0.1,0.9)=0.75;
uniform float aspect=0.5625;
uniform float softness : hint_range(0.0,6.0)=2.5;
uniform int motion_kind=0;
float hash21(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float noise(vec2 p){
 vec2 i=floor(p),f=fract(p); f=f*f*(3.0-2.0*f);
 return mix(mix(hash21(i),hash21(i+vec2(1,0)),f.x),mix(hash21(i+vec2(0,1)),hash21(i+vec2(1,1)),f.x),f.y);
}
void fragment(){
 float t=progress;
 float envelope=smoothstep(0.0,0.23,t)*(1.0-smoothstep(0.48,1.0,t));
 float zoom=mix(0.85,1.12,smoothstep(0.0,1.0,t));
 vec2 origin=vec2(0.5,0.55);
 vec2 uv=(UV-origin)/zoom+vec2(0.5,0.55);
 uv.x=(UV.x-origin.x)*aspect/(2.0/3.0)/zoom+0.5;
 // Explicit progress, not TIME, keeps billowing and zoom frozen during pause.
 vec2 flow=uv*vec2(7,9)-vec2(0,t*4.0);
 uv+=vec2(noise(flow),noise(flow+vec2(7,3)))*0.012-vec2(0.006);
 vec2 drift=vec2(0.0,t*0.045);
 if(motion_kind==2) drift=vec2(-t*0.07,0.0);
 if(motion_kind==3) drift=vec2(-t*0.025,-t*0.06);
 uv+=drift;
 vec2 pixel=softness/vec2(textureSize(fire_texture,0));
 vec4 fire=texture(fire_texture,clamp(uv,vec2(0.0),vec2(1.0)))*0.20;
 // Soft sampling plus reduced saturation prevents an opaque sticker-like flash.
 fire+=texture(fire_texture,clamp(uv+vec2(pixel.x,0),vec2(0.0),vec2(1.0)))*0.12;
 fire+=texture(fire_texture,clamp(uv-vec2(pixel.x,0),vec2(0.0),vec2(1.0)))*0.12;
 fire+=texture(fire_texture,clamp(uv+vec2(0,pixel.y),vec2(0.0),vec2(1.0)))*0.12;
 fire+=texture(fire_texture,clamp(uv-vec2(0,pixel.y),vec2(0.0),vec2(1.0)))*0.12;
 fire+=texture(fire_texture,clamp(uv+pixel,vec2(0.0),vec2(1.0)))*0.08;
 fire+=texture(fire_texture,clamp(uv-pixel,vec2(0.0),vec2(1.0)))*0.08;
 fire+=texture(fire_texture,clamp(uv+vec2(pixel.x,-pixel.y),vec2(0.0),vec2(1.0)))*0.08;
 fire+=texture(fire_texture,clamp(uv+vec2(-pixel.x,pixel.y),vec2(0.0),vec2(1.0)))*0.08;
 float luminance=dot(fire.rgb,vec3(0.2126,0.7152,0.0722));
 fire.rgb=mix(vec3(luminance),fire.rgb,0.78);
 float frame=smoothstep(0.0,0.08,uv.x)*smoothstep(0.0,0.08,uv.y)*(1.0-smoothstep(0.92,1.0,uv.x))*(1.0-smoothstep(0.92,1.0,uv.y));
 float alpha=fire.a*envelope*coverage*frame;
 vec2 p=(UV-origin)*vec2(aspect,1.0);
 float dim=smoothstep(0.12,0.75,length(p))*envelope*0.04;
 float combined=alpha+dim*(1.0-alpha);
 vec3 color=(fire.rgb*alpha+vec3(0.025,0.005,0.002)*dim*(1.0-alpha))/max(combined,0.001);
 COLOR=vec4(color,combined);
}
