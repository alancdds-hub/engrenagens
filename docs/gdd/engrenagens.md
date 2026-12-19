# Modelo físico das engrenagens (núcleo da fase A)

Ler quando: a parte mexe na transmissão (engrenagens, correias, correntes, motor, inércia).

- **Elemento rotativo:** ângulo θ, velocidade ω, inércia J (kg·m²), calculada da massa e da forma (disco: J = ½·m·r²) ou digitada. Em 3D, na fase A, os eixos são paralelos (direção Z do projeto); exceção: sem-fim e coroa (eixos a 90°).
- **Engrenagem reta externa:** módulo m (mm), dentes z, ângulo de pressão 20° (padrão), largura (mm). Diâmetro primitivo d = m·z. Duas engrenagens engrenam quando: eixos paralelos, mesmo módulo, faixas de largura que se sobrepõem ao longo do eixo e distância entre centros a = m·(z1+z2)/2 medida no plano perpendicular ao eixo (tolerância configurável, padrão ±0,5 mm).
- **Restrição de velocidade:** engrenamento externo: z1·ω1 = −z2·ω2 (sentidos opostos). Interno: mesmo sentido. Correia/corrente aberta: ω1·r1 = ω2·r2 (mesmo sentido); cruzada: invertido. Cremalheira: v = ω·r.
- **Ilhas de movimento:** peças ligadas por restrições formam uma ilha com **um** grau de liberdade (eixo mestre). Cada peça k tem razão n_k = ω_k/ω_mestre. Inércia equivalente J_eq = Σ J_k·n_k²; torque equivalente τ_eq = Σ τ_k·n_k. Equação: J_eq·α = τ_eq − perdas.
- **Perdas:** rendimento η por tipo (reta ≈ 0,98; corrente ≈ 0,97; correia ≈ 0,95; sem-fim 0,4 a 0,9). A perda vira torque oposto ao movimento proporcional ao torque transmitido; a potência perdida (W) vira calor. Sem-fim com η reverso ≤ 0 é autotravante.
- **Conflitos:** ciclo de engrenamentos com número ímpar de pares externos, relações incompatíveis, módulos diferentes ou distância errada: a ilha trava, as peças ficam em vermelho e aparece a mensagem do motivo (ex.: “Conflito: ciclo ímpar de engrenagens”).
- **Encaixe assistido:** ao mover uma engrenagem perto de outra compatível, ela encaixa na distância correta e na fase dos dentes.
- **Integração:** passo fixo (padrão 1/240 s, em sub-passos), semi-implícito; atrito viscoso tratado de forma implícita para não perder estabilidade.
- **Relação com o motor Godot:** a transmissão é resolvida em `scripts/sim/`, não por corpos rígidos: a rotação das peças de uma ilha é cinemática (ângulo da ilha × razão). Corpos do motor de física (Jolt) só recebem o torque ou a velocidade final quando há movimento livre (rodas, chassi, pesos).
- **Malha:** a engrenagem é gerada por código, com o número certo de dentes (dentes trapezoidais primeiro, envolvente depois).
- **Mais tarde (etapa 6):** folga (backlash), atrito seco, limite de torque do dente por material, aquecimento por atrito em °C.
