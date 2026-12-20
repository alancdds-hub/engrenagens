# Etapa 2: eixos, volantes e motor (rotação sem engrenagens)

Objetivo: algo girar de verdade com números certos. O usuário vê: o motor liga, o volante acelera, o tacômetro mostra a rpm.
Ler antes: `docs/gdd/engrenagens.md`.

- 2.1 eixo e suporte fixo (mancal) com atrito de mancal; eixos na direção Z (fase A) · **Esforço: Alto**
- 2.2 volante (disco): massa e raio dão a inércia J; painel mostra J · **Esforço: Alto**
- 2.3 integrador rotacional (α = τ/J) com atrito viscoso implícito em `scripts/sim/`; teste analítico · **Esforço: Máximo** (numérica: estabilidade e precisão)
- 2.4 motor ideal: rpm alvo e torque máximo (curva linear torque × rpm) · **Esforço: Alto**
- 2.5 freio e carga: torque resistente constante ou proporcional à rpm · **Esforço: Alto**
- 2.6 visual: rotação pelo ângulo real, marca de referência no volante, setas 3D de torque · **Esforço: Alto**
- 2.7 medidores: tacômetro, torquímetro, potência (W e cv) e gráfico no tempo · **Esforço: Alto**
