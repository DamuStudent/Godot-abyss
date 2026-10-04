shader_type canvas_item;

uniform vec4 glow_color : source_color = vec4(1.0, 0.08, 0.05, 1.0);
uniform float cycle_time = 3;
uniform float max_expand = 1.0;
uniform float glow_strength = 0.45;

void fragment() {
    vec4 base = texture(TEXTURE, UV);

    // 0 → 1 → 0
    float progress = sin(mod(TIME, cycle_time) / cycle_time * PI);

    // 当前膨胀距离，单位：像素
    float expand = progress * max_expand;

    // 当前纹理一个像素对应的 UV 大小
    vec2 pixel_size = TEXTURE_PIXEL_SIZE;

    // 根据当前膨胀距离计算采样偏移
    vec2 offset = pixel_size * expand;

    float expanded_alpha = 0.0;

    // 采样周围 8 个方向
    expanded_alpha = max(expanded_alpha, texture(TEXTURE, UV + vec2( offset.x,  0.0)).a);
    expanded_alpha = max(expanded_alpha, texture(TEXTURE, UV + vec2(-offset.x,  0.0)).a);
    expanded_alpha = max(expanded_alpha, texture(TEXTURE, UV + vec2( 0.0,  offset.y)).a);
    expanded_alpha = max(expanded_alpha, texture(TEXTURE, UV + vec2( 0.0, -offset.y)).a);

    expanded_alpha = max(expanded_alpha, texture(TEXTURE, UV + vec2( offset.x,  offset.y)).a);
    expanded_alpha = max(expanded_alpha, texture(TEXTURE, UV + vec2(-offset.x,  offset.y)).a);
    expanded_alpha = max(expanded_alpha, texture(TEXTURE, UV + vec2( offset.x, -offset.y)).a);
    expanded_alpha = max(expanded_alpha, texture(TEXTURE, UV + vec2(-offset.x, -offset.y)).a);

    // 只保留原本不存在、但膨胀后出现的部分
    float expansion = max(expanded_alpha - base.a, 0.0);

    // 外扩部分随着呼吸动画变亮
    float glow = expansion * progress * glow_strength;

    // 原图
    COLOR = base;

    // 外扩轮廓
    COLOR.rgb = mix(
        COLOR.rgb,
        glow_color.rgb,
        glow
    );

    // 外扩区域透明度
    COLOR.a = max(base.a, expansion * progress);
}