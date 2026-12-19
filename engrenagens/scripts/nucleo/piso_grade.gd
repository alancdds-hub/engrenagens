class_name PisoGrade
extends MeshInstance3D
## Piso claro com grade de 1 m (parte 0.4), gerado por código: um plano grande com um sombreador que
## desenha as linhas (suaves, somem à distância para não tremer), o eixo X em vermelho e o eixo Z em azul.
## Recebe sombras. É visível também por baixo. Grade de 10 cm e 1 cm (muda com o zoom): ver Pendências.

const TAMANHO: float = 2000.0 # m (lado do piso)
const PASSO: float = 1.0 # m entre as linhas da grade

const CODIGO: String = """
shader_type spatial;
render_mode cull_disabled;

uniform vec4 cor_piso : source_color = vec4(0.93, 0.94, 0.95, 1.0);
uniform vec4 cor_linha : source_color = vec4(0.42, 0.46, 0.53, 1.0);
uniform vec4 cor_eixo_x : source_color = vec4(0.86, 0.25, 0.25, 1.0);
uniform vec4 cor_eixo_z : source_color = vec4(0.22, 0.45, 0.88, 1.0);
uniform float passo = 1.0;

varying vec3 pos_mundo;

void vertex() {
	pos_mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

// 1 sobre a linha, 0 fora, borda suave de 1 pixel; some quando a célula fica menor que uns 2 pixels.
float grade(vec2 xz, float p) {
	vec2 c = xz / p;
	vec2 d = max(fwidth(c), vec2(0.000001));
	vec2 dist = abs(fract(c - 0.5) - 0.5) / d; // distância até a linha mais próxima, em pixels
	float linha = 1.0 - clamp(min(dist.x, dist.y) - 0.5, 0.0, 1.0);
	float sumir = 1.0 - smoothstep(0.15, 0.5, max(d.x, d.y));
	return linha * sumir;
}

// 1 sobre o eixo (coordenada perto de 0), com cerca de 2 pixels de largura.
float eixo(float coord) {
	float d = max(fwidth(coord), 0.000001);
	return 1.0 - clamp(abs(coord) / d - 0.9, 0.0, 1.0);
}

void fragment() {
	vec2 xz = pos_mundo.xz;
	vec3 cor = mix(cor_piso.rgb, cor_linha.rgb, grade(xz, passo));
	cor = mix(cor, cor_eixo_x.rgb, eixo(xz.y)); // eixo X: a linha em z = 0
	cor = mix(cor, cor_eixo_z.rgb, eixo(xz.x)); // eixo Z: a linha em x = 0
	ALBEDO = cor;
	ROUGHNESS = 0.95;
	SPECULAR = 0.0;
}
"""


func _init() -> void:
	var plano := PlaneMesh.new()
	plano.size = Vector2(TAMANHO, TAMANHO)
	mesh = plano
	var sombreador := Shader.new()
	sombreador.code = CODIGO
	var material := ShaderMaterial.new()
	material.shader = sombreador
	material.set_shader_parameter("passo", PASSO)
	material_override = material
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
