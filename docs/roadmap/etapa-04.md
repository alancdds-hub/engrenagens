# Etapa 4: mais tipos de engrenagem

Objetivo: cobrir os tipos de engrenagem comuns em projetos de brinquedo. O usuário vê: uma cremalheira empurrando um carrinho, um sem-fim travando, um planetário reduzindo.
Ler antes: `docs/gdd/engrenagens.md`.

- 4.1 engrenagem dupla: uma peça só com duas engrenagens de dentes diferentes no mesmo eixo; o painel mostra a relação total do trem composto (o trem composto em si já funciona desde a 3.4) · **Esforço: Alto**
- 4.2 engrenagem interna (coroa): mesmo sentido · **Esforço: Alto**
- 4.3 cremalheira e pinhão (rotação vira translação em km/h) · **Esforço: Alto**
- 4.4 sem-fim e coroa (eixos a 90°; única peça que pode girar fora do eixo Z, primeira exceção ao eixo paralelo; rendimento baixo, autotravante) · **Esforço: Máximo** (quebra a regra dos eixos paralelos; autotravamento)
- 4.5 planetário: sol, planetas, coroa e porta-satélites · **Esforço: Máximo** (dois graus de liberdade)
- 4.6 testes analíticos de cada tipo · **Esforço: Alto**
