shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform float running = 1.0;
uniform vec2 lake;
uniform vec2 shore;
varying vec3 point;

void vertex() {
	point=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	float t=TIME;
	float k=0.029*sin(point.x*1.35+t*1.64 + point.z*.68)+.021*cos(point.z*2.7+t*.74+point.x*.23);
	VERTEX.y+=k;
}

void fragment() {
	vec2 x=point.xz;
	float t=TIME;
	vec2 rip=x+vec2(.31*sin(x.y*.84+x.x*.58+t*.52),.47*cos(x.y*.44-x.x*.76+t*.67));
	float glints=sin(rip.y*5.7+sin(rip.x*1.5+t*1.2)+t*1.8);
	float wave=cos(rip.x*1.27+t*1.31+sin(rip.y*4.04-t*.94));
	float wide=sin(x.x*.41+sin(x.y*.65)+t*.7)+cos(x.y*1.22+t*.44);
	float foam=0.;
	if(running>.5) {
		foam=smoothstep(3.21,4.27,abs(point.z-22.) + .3*wave + .19*wide);
	} else {
		foam=smoothstep(.916,.99,length((x-lake)/shore)+.015*wave);
	}
	float fleck=smoothstep(1.75,2.,glints+wave+.11*sin(x.x*5.-x.y*2.+t));
	vec3 rgb=mix(vec3(.067,.31,.49),vec3(.12,.59,.63),.58+.18*wide+.21*foam);
	rgb=mix(rgb,vec3(.83,.96,.91),clamp(foam+.57*fleck,0.,1.));
	if(!OUTPUT_IS_SRGB) {rgb=pow(rgb,vec3(2.2));}
	ALBEDO=rgb;
	ROUGHNESS=.42;
	SPECULAR=.24;
}
