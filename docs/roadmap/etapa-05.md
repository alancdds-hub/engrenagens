# Etapa 5: correias e correntes

Redividida em 20/12/2026 em partes menores (1 por conversa; ver “Tamanho de uma parte” no `ROADMAP.md`). Pedaços N.x-k: fazer na ordem. 23 partes.

Objetivo: transmitir movimento entre eixos distantes. O usuário vê: duas polias ligadas por uma correia desenhada, com o comprimento em cm.
Ler antes: `docs/gdd/engrenagens.md`.

**5.1 polia e correia aberta** (3 pedaços; relação por diâmetro, mesmo sentido)
- 5.1-1 peça polia (diâmetro, largura, canal; malha) · **Esforço: Alto**
- 5.1-2 correia aberta no grafo (relação por diâmetro, mesmo sentido) · **Esforço: Alto**
- 5.1-3 painel e teste da relação · **Esforço: Alto**

**5.2 traçado da correia ou corrente** (5 pedaços; no plano perpendicular ao eixo, malha por código)
- 5.2-1 tangentes externas entre dois círculos (função pura), com check · **Esforço: Alto**
- 5.2-2 comprimento da correia em cm (retas + arcos), com respostas de caderno · **Esforço: Alto**
- 5.2-3 caminho em retas e arcos no plano perpendicular ao eixo (lista de pontos) · **Esforço: Alto**
- 5.2-4 malha da correia gerada por código (fita com espessura) · **Esforço: Alto**
- 5.2-5 refazer ao mover as rodas; comprimento no painel; foto · **Esforço: Alto**

**5.3 correia cruzada** (3 pedaços; sentido invertido)
- 5.3-1 tangentes internas (cruzada): geometria e comprimento, com check · **Esforço: Alto**
- 5.3-2 grafo: sentido invertido · **Esforço: Alto**
- 5.3-3 malha do cruzamento e teste · **Esforço: Alto**

**5.4 roda dentada e corrente** (4 pedaços)
- 5.4-1 geometria da roda dentada (passo em mm, dentes, primitivo = p/sen(180°/z)), com check · **Esforço: Alto**
- 5.4-2 peça roda dentada e malha · **Esforço: Alto**
- 5.4-3 corrente no grafo (relação por dentes, sem escorregar) · **Esforço: Alto**
- 5.4-4 traçado e comprimento em elos (número par) no painel · **Esforço: Alto**

**5.5 tensão, folga e escorregamento** (5 pedaços)
- 5.5-1 pré-tensão e folga como dados da correia · **Esforço: Alto**
- 5.5-2 tensões nos dois ramos (T₁ e T₂) a partir do torque · **Esforço: Máximo** (atrito de correia: numérica)
- 5.5-3 limite de escorregamento (T₁/T₂ = e^(μ·θ)) · **Esforço: Máximo**
- 5.5-4 escorregamento no integrador (a polia movida fica mais lenta que a conta ideal) · **Esforço: Máximo**
- 5.5-5 testes: torque abaixo e acima do limite · **Esforço: Alto**

**5.6 rendimento; testes** (3 pedaços)
- 5.6-1 rendimento de correias e correntes · **Esforço: Alto**
- 5.6-2 perdas em W no painel · **Esforço: Alto**
- 5.6-3 testes: relação e balanço de energia · **Esforço: Alto**
