# Etapa 2: eixos, volantes e motor (rotação sem engrenagens)

Redividida em 20/12/2026 em partes menores (1 por conversa; ver “Tamanho de uma parte” no `ROADMAP.md`). Pedaços N.x-k: fazer na ordem. 23 partes.

Objetivo: algo girar de verdade com números certos. O usuário vê: o motor liga, o volante acelera, o tacômetro mostra a rpm.
Ler antes: `docs/gdd/engrenagens.md`.

**2.1 eixo e mancal** (3 pedaços; eixos na direção Z na fase A)
- 2.1-1 peça eixo (cilindro fino em Z: comprimento, raio, material; massa e J pelo volume) · **Esforço: Alto**
- 2.1-2 mancal (suporte fixo): peça fixa que segura o eixo; o eixo encaixa no furo do mancal · **Esforço: Alto**
- 2.1-3 atrito de mancal como dado (viscoso em N·m·s/rad e seco em N·m): guardado, validado e salvo, ainda sem efeito · **Esforço: Alto**

**2.2 volante** (3 pedaços)
- 2.2-1 peça volante (disco: raio, espessura, material; malha) · **Esforço: Alto**
- 2.2-2 inércia J = ½·m·r² de disco, de cilindro oco e do eixo, em funções puras com respostas de caderno · **Esforço: Alto**
- 2.2-3 painel mostra J e massa do volante em cinza (derivados) · **Esforço: Alto**

**2.3 integrador rotacional** (4 pedaços; em `scripts/sim/`)
- 2.3-1 estado de rotação (ângulo, ω, J, torque) e passo α = τ/J sem atrito, com teste analítico (ω = τ·t/J) · **Esforço: Máximo** (numérica: estabilidade e precisão)
- 2.3-2 atrito viscoso implícito (ω' = (J·ω + τ·dt)/(J + b·dt)) e teste contra a solução exata (queda exponencial) · **Esforço: Máximo**
- 2.3-3 ligar o integrador ao relógio (sinal `subpasso`, `verificar` contra NaN) e às peças, que giram pelo ângulo; sem visual novo · **Esforço: Alto**
- 2.3-4 testes de estabilidade: J pequeno, b grande, passos de 1/60 s e de 1/240 s; a energia nunca cresce sozinha · **Esforço: Máximo**

**2.4 motor ideal** (3 pedaços)
- 2.4-1 peça motor (corpo e eixo de saída; dados: rpm alvo e torque máximo) · **Esforço: Alto**
- 2.4-2 curva torque × rpm linear (τ = τmáx·(1 − ω/ω₀)) em função pura, com check · **Esforço: Alto**
- 2.4-3 motor ligado a um volante no integrador (liga e desliga; acelera até a rpm alvo; teste analítico) · **Esforço: Alto**

**2.5 freio e carga** (3 pedaços)
- 2.5-1 carga de torque constante contra o giro: ao chegar a ω = 0 fica parada, sem tremer nem inverter · **Esforço: Máximo** (sinal em ω = 0)
- 2.5-2 carga proporcional à rpm (τ = k·ω) · **Esforço: Alto**
- 2.5-3 freio com valor de 0 a 100%; campos de carga e freio no painel · **Esforço: Alto**

**2.6 visual** (3 pedaços)
- 2.6-1 a peça gira na tela pelo ângulo real, com interpolação entre sub-passos (sem degraus a 0,1×) · **Esforço: Alto**
- 2.6-2 marca de referência no volante (risco colorido) · **Esforço: Alto**
- 2.6-3 setas 3D de torque, de tamanho proporcional ao torque · **Esforço: Alto**

**2.7 medidores** (4 pedaços)
- 2.7-1 tacômetro (rpm) · **Esforço: Alto**
- 2.7-2 torquímetro e potência (W e cv) · **Esforço: Alto**
- 2.7-3 gráfico no tempo (`Control` que desenha uma série, buffer circular) · **Esforço: Alto**
- 2.7-4 escolher a peça medida e mostrar os medidores; integração com fotos · **Esforço: Alto**
