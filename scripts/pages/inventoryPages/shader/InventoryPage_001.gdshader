shader_type canvas_item;

uniform vec4 acid_color : source_color = vec4(0.45, 0.9, 0.25, 1.0);

uniform float surface_height : hint_range(0.0, 1.0) = 0.15;
uniform float wave_strength : hint_range(0.0, 0.1) = 0.025;
uniform float wave_speed : hint_range(0.0, 5.0) = 2.0;

uniform float noise_scale : hint_range(1.0, 50.0) = 18.0;
uniform float bubble_strength : hint_range(0.0, 1.0) = 0.35;


float random(vec2 p)
{
	return fract(
		sin(dot(p, vec2(12.9898,78.233))) * 43758.5453
	);
}


float noise(vec2 p)
{
	vec2 i=floor(p);
	vec2 f=fract(p);

	float a=random(i);
	float b=random(i+vec2(1.0,0.0));
	float c=random(i+vec2(0.0,1.0));
	float d=random(i+vec2(1.0,1.0));

	vec2 u=f*f*(3.0-2.0*f);

	return mix(
		mix(a,b,u.x),
		mix(c,d,u.x),
		u.y
	);
}


void fragment()
{
	vec2 uv=UV;


	// =========================
	// 液面波浪
	// =========================

	float wave=
		sin(
			uv.x*12.0+TIME*wave_speed
		)
		*wave_strength;


	float surface=
		surface_height+wave;


	// =========================
	// 液体区域判断
	// =========================

	if(uv.y < surface)
	{
		discard;
	}


	// =========================
	// 流动噪声
	// =========================

	float n=noise(
		uv*noise_scale+
		vec2(TIME*0.3,TIME*0.15)
	);


	vec4 color=acid_color;


	// 黏稠纹理
	color.rgb += n*0.08;


	// =========================
	// 液面高光
	// =========================

	float edge=
		1.0-smoothstep(
			surface,
			surface+0.025,
			uv.y
		);


	color.rgb += vec3(0.8,1.0,0.5)*edge*0.7;



	color.rgb += vec3(1,0.9,0.7)*bubble_strength;


	// =========================
	// 输出
	// =========================
	
	COLOR=vec4(color.rgb,1.0);
}