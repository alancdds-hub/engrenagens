# Etapa 6: realismo mecânico

Redividida em 20/12/2026 em partes menores (1 por conversa; ver “Tamanho de uma parte” no `ROADMAP.md`). Pedaços N.x-k: fazer na ordem. 22 partes.

Objetivo: a mecânica se comportar como peças reais. O usuário vê: folga nos dentes, peça esquentando em °C, dente quebrando com torque demais, gráficos no tempo.
Ler antes: `docs/gdd/engrenagens.md`.

**6.1 folga entre dentes (backlash)** (5 pedaços)
- 6.1-1 folga como dado do engrenamento (em graus ou mm) · **Esforço: Alto**
- 6.1-2 estado do contato (preso, solto, de um lado ou do outro) em função pura · **Esforço: Máximo** (contato que abre e fecha dentro do integrador)
- 6.1-3 contato que abre e fecha dentro do integrador · **Esforço: Máximo**
- 6.1-4 impacto ao fechar: perda de energia (coeficiente de restituição) · **Esforço: Máximo**
- 6.1-5 testes: inversão de sentido; folga 0 = comportamento de antes · **Esforço: Alto**

**6.2 atrito seco e viscoso** (6 pedaços)
- 6.2-1 atrito viscoso por mancal, com lubrificante (nenhum, graxa, óleo) · **Esforço: Alto**
- 6.2-2 atrito seco: modelo estático e cinético com estado “preso” · **Esforço: Máximo** (aderência e deslizamento: risco de instabilidade)
- 6.2-3 troca entre preso e deslizando sem tremor · **Esforço: Máximo**
- 6.2-4 atrito seco refletido na ilha inteira · **Esforço: Máximo**
- 6.2-5 a lubrificação muda os coeficientes (tabela) · **Esforço: Alto**
- 6.2-6 testes: parada total, partida abaixo do torque estático, energia dissipada · **Esforço: Alto**

**6.3 limite de torque (dente quebra)** (3 pedaços)
- 6.3-1 torque limite do dente por material e largura (função pura), com check · **Esforço: Alto**
- 6.3-2 aviso de sobrecarga (peça laranja, depois vermelha) · **Esforço: Alto**
- 6.3-3 o dente quebra: peça marcada “quebrada” e a ilha para · **Esforço: Alto**

**6.4 aquecimento por atrito** (4 pedaços)
- 6.4-1 potência de atrito virando calor por peça (W) · **Esforço: Alto**
- 6.4-2 temperatura em °C: calor específico por material (coluna nova em `Materiais`) e aquecimento · **Esforço: Alto**
- 6.4-3 resfriamento ao ar (lei de Newton) · **Esforço: Alto**
- 6.4-4 aviso de superaquecimento (limite por material) e cor da peça · **Esforço: Alto**

**6.5 gráficos no tempo e CSV** (4 pedaços)
- 6.5-1 gravar as séries (rpm, torque, potência, temperatura) em buffer · **Esforço: Alto**
- 6.5-2 gráfico de várias séries com escala e legenda (usa a 2.7-3) · **Esforço: Alto**
- 6.5-3 escolher as séries e a peça · **Esforço: Alto**
- 6.5-4 exportar CSV (separador “;” e vírgula decimal, como no Brasil) · **Esforço: Alto**
