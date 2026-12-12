shader_type canvas_item;

// Объявляем MODULATE как uniform - это будет хранить значение self_modulate/modulate
uniform vec4 MODULATE : source_color;

uniform vec4 base_color_0 : source_color;
uniform vec4 base_color_1 : source_color;
uniform vec4 base_color_2 : source_color;

uniform vec4 new_color_0 : source_color;
uniform vec4 new_color_1 : source_color;
uniform vec4 new_color_2 : source_color;

uniform int colors_count : hint_range(0, 3) = 3;
uniform float tolerance : hint_range(0.0, 0.1) = 0.0;

void fragment() {
    vec4 pixel = texture(TEXTURE, UV);
    vec4 result = pixel;
    
    // Пропускаем прозрачные пиксели (без return)
    if (pixel.a > 0.01) {
        // Сравниваем с tolerance
        if (colors_count > 0) {
            vec4 diff = abs(pixel - base_color_0);
            if (diff.r < tolerance && diff.g < tolerance && diff.b < tolerance && diff.a < tolerance) {
                result = vec4(new_color_0.rgb, pixel.a);
            }
        }
        
        if (colors_count > 1) {
            vec4 diff = abs(pixel - base_color_1);
            if (diff.r < tolerance && diff.g < tolerance && diff.b < tolerance && diff.a < tolerance) {
                result = vec4(new_color_1.rgb, pixel.a);
            }
        }
        
        if (colors_count > 2) {
            vec4 diff = abs(pixel - base_color_2);
            if (diff.r < tolerance && diff.g < tolerance && diff.b < tolerance && diff.a < tolerance) {
                result = vec4(new_color_2.rgb, pixel.a);
            }
        }
    }
    
    // COLOR = result;
	COLOR = result * MODULATE;
}