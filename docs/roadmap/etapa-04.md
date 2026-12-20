# Etapa 4: mais tipos de engrenagem

Redividida em 20/12/2026 em partes menores (1 por conversa; ver “Tamanho de uma parte” no `ROADMAP.md`). Pedaços N.x-k: fazer na ordem. 26 partes.

Objetivo: cobrir os tipos de engrenagem comuns em projetos de brinquedo. O usuário vê: uma cremalheira empurrando um carrinho, um sem-fim travando, um planetário reduzindo.
Ler antes: `docs/gdd/engrenagens.md`.

**4.1 engrenagem dupla** (3 pedaços; o trem composto em si já funciona desde a 3.4)
- 4.1-1 peça engrenagem dupla: uma peça só com duas engrenagens de dentes diferentes no mesmo eixo; malha · **Esforço: Alto**
- 4.1-2 ligar as duas ao grafo como mesmo eixo (usa a 3.4-5) · **Esforço: Alto**
- 4.1-3 painel mostra a relação total do trem composto; integração · **Esforço: Alto**

**4.2 engrenagem interna (coroa)** (4 pedaços; mesmo sentido)
- 4.2-1 geometria da coroa (dentes por dentro; primitivo = m·z, diâmetro interno e externo), com check · **Esforço: Alto**
- 4.2-2 peça coroa (malha e dados salváveis) · **Esforço: Alto**
- 4.2-3 engrenamento interno na detecção (distância = m·(z₂ − z₁)/2) · **Esforço: Alto**
- 4.2-4 grafo: mesmo sentido (sinal +) e teste · **Esforço: Alto**

**4.3 cremalheira e pinhão** (4 pedaços; rotação vira translação em km/h)
- 4.3-1 geometria da cremalheira (módulo, dentes, comprimento) e malha · **Esforço: Alto**
- 4.3-2 peça cremalheira que desliza (1 grau de liberdade em translação, com limites) · **Esforço: Alto**
- 4.3-3 engrenamento pinhão–cremalheira na detecção e no grafo (v = ω·r) · **Esforço: Alto**
- 4.3-4 a massa que se desloca em linha vira inércia refletida (m·r²); velocidade em km/h no painel · **Esforço: Alto**

**4.4 sem-fim e coroa** (5 pedaços; eixos a 90°, rendimento baixo, autotravante)
- 4.4-1 geometria do sem-fim (entradas, passo, avanço) e malha helicoidal · **Esforço: Alto**
- 4.4-2 coroa do sem-fim (dentes, malha) · **Esforço: Alto**
- 4.4-3 abrir a exceção da regra dos eixos: `TIPOS_LIVRES` (`manipulacao.gd`) aceita o sem-fim, que é a única peça que pode girar fora do eixo Z, e a detecção aceita eixos a 90° · **Esforço: Máximo** (quebra a regra dos eixos paralelos)
- 4.4-4 relação (dentes da coroa ÷ entradas) e rendimento baixo no grafo · **Esforço: Máximo**
- 4.4-5 autotravamento: a coroa não gira o sem-fim se o ângulo do avanço for menor que o do atrito · **Esforço: Máximo**

**4.5 planetário** (6 pedaços; sol, planetas, coroa e porta-satélites)
- 4.5-1 geometria do planetário (z_coroa = z_sol + 2·z_planeta) e checagem, com check · **Esforço: Alto**
- 4.5-2 porta-satélites: peça que leva os planetas em órbita; malha · **Esforço: Alto**
- 4.5-3 cinemática de Willis em função pura (ω_sol·z_sol + ω_coroa·z_coroa = ω_porta·(z_sol + z_coroa)), com check · **Esforço: Máximo** (dois graus de liberdade)
- 4.5-4 grafo com 2 graus de liberdade (a ilha não tem uma só ω) · **Esforço: Máximo**
- 4.5-5 dinâmica de 2 graus de liberdade: J e torque por coordenada · **Esforço: Máximo**
- 4.5-6 painel do planetário e travar sol, coroa ou porta-satélites; teste de caderno · **Esforço: Alto**

**4.6 testes analíticos** (4 pedaços)
- 4.6-1 engrenagem dupla e coroa · **Esforço: Alto**
- 4.6-2 cremalheira · **Esforço: Alto**
- 4.6-3 sem-fim (relação e autotravamento) · **Esforço: Alto**
- 4.6-4 planetário (uma peça travada de cada vez) · **Esforço: Alto**
