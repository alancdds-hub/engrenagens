# Etapa 6: realismo mecânico

Objetivo: a mecânica se comportar como peças reais. O usuário vê: folga nos dentes, peça esquentando em °C, dente quebrando com torque demais, gráficos no tempo.
Ler antes: `docs/gdd/engrenagens.md`.

- 6.1 folga entre dentes (backlash) · **Esforço: Máximo** (contato que abre e fecha dentro do integrador)
- 6.2 atrito seco (estático e cinético) e viscoso por mancal, com lubrificação · **Esforço: Máximo** (aderência e deslizamento: risco de instabilidade)
- 6.3 limite de torque por material e largura (dente quebra) · **Esforço: Alto**
- 6.4 aquecimento por atrito em °C, resfriamento, aviso de superaquecimento · **Esforço: Alto**
- 6.5 gráficos no tempo (rpm, torque, potência, temperatura) e exportar CSV · **Esforço: Alto**
