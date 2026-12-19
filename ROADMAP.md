# Engrenagens: roadmap

Cada etapa cabe em uma conversa; cada parte (N.x) é 1 commit e deixa o projeto funcionando. Se uma etapa ficar grande, dividir (3a, 3b...). Só se faz o que está no "Próxima etapa" do `PROGRESSO.md`.

## Feito
- Sistema de trabalho, GDD v1 e este roadmap (19/12/2026). Nenhum código.

## Em andamento
- Nada.

## Fase A: engrenagens (começo, por ordem)
**Etapa 0: esqueleto e testes**
- 0.1 `index.html`, canvas, laço de desenho à prova de erro, faixa de erro, grade de 1 m
- 0.2 pasta `teste/` (globais.js, smoke.js, checks 01-base e 02-laco), sem three.js
- 0.3 `unidades.js`: conversões, formato pt-BR, leitura de "1,5 kg", testes
- 0.4 câmera: arrastar, zoom, régua e escala (m, cm, mm conforme o zoom)
- 0.5 laço de simulação em passo fixo separado do desenho; play, pausa, câmera lenta; relógio na tela

**Etapa 1: objetos e painel de propriedades**
- 1.1 modelo de objeto (id, tipo, nome, posição, ângulo) e cena com desenho genérico
- 1.2 catálogo de materiais (densidade, atrito, cor); massa automática ou manual
- 1.3 seleção por clique e destaque; arrastar com encaixe em cm
- 1.4 painel de propriedades: campos com unidade, valor digitado com unidade, validação
- 1.5 girar, copiar, colar, excluir
- 1.6 desfazer e refazer
- 1.7 salvar e carregar projeto (JSON com versão, validar antes de substituir), exportar e importar arquivo, autosave

**Etapa 2: eixos, volantes e motor (rotação sem engrenagens)**
- 2.1 eixo e suporte fixo com atrito de mancal
- 2.2 volante (disco): massa e raio dão a inércia J; painel mostra J
- 2.3 integrador rotacional (α = τ/J) com atrito viscoso implícito; teste analítico
- 2.4 motor ideal: rpm alvo e torque máximo (curva linear torque × rpm)
- 2.5 freio e carga: torque resistente constante ou proporcional à rpm
- 2.6 visual: rotação pelo ângulo real, setas de torque, marca de referência
- 2.7 medidores: tacômetro, torquímetro, potência (W e cv) e gráfico no tempo

**Etapa 3: engrenagens retas (núcleo consistente)**
- 3.1 engrenagem reta: módulo, dentes, largura, ângulo de pressão; diâmetros calculados; desenho com dentes
- 3.2 detecção de engrenamento (mesmo módulo, distância correta); aviso de "sobreposta" ou "longe"
- 3.3 encaixe assistido ao arrastar (distância e fase dos dentes)
- 3.4 grafo de transmissão e ilhas de movimento; velocidades acopladas (relação e sinal)
- 3.5 inércia e torque refletidos (J_eq); dinâmica da ilha inteira
- 3.6 rendimento por engrenamento e perdas em W
- 3.7 conflitos (ciclo ímpar, relações incompatíveis, eixo duplo) com aviso visual e mensagem
- 3.8 painel de transmissão: relação, rpm e torque de entrada e saída, potência, perdas
- 3.9 testes: trem simples, trem composto, ciclo par e ímpar, conservação de energia

**Etapa 4: mais tipos de engrenagem**
- 4.1 trem composto (duas engrenagens no mesmo eixo)
- 4.2 engrenagem interna (coroa)
- 4.3 cremalheira e pinhão (rotação vira translação em km/h)
- 4.4 sem-fim e coroa (rendimento baixo, autotravante)
- 4.5 planetário: sol, planetas, coroa e porta-satélites
- 4.6 testes analíticos de cada tipo

**Etapa 5: correias e correntes**
- 5.1 polia e correia aberta: relação por diâmetro, mesmo sentido
- 5.2 traçado da correia ou corrente ao redor das rodas; comprimento em cm
- 5.3 correia cruzada (sentido invertido)
- 5.4 roda dentada e corrente: dentes, passo (mm), diâmetro primitivo
- 5.5 tensão, folga e escorregamento (atrito, limite de torque)
- 5.6 rendimento de correias e correntes; testes

**Etapa 6: realismo mecânico**
- 6.1 folga entre dentes (backlash)
- 6.2 atrito seco (estático e cinético) e viscoso por mancal, com lubrificação
- 6.3 limite de torque por material e largura (dente quebra)
- 6.4 aquecimento por atrito em °C, resfriamento, aviso de superaquecimento
- 6.5 gráficos no tempo (rpm, torque, potência, temperatura) e exportar CSV

## Fase B: corpos, pesos e gravidade
**Etapa 7: corpos rígidos 2D**
- 7.1 corpo rígido (caixa e círculo): massa, inércia, velocidade em km/h
- 7.2 gravidade (9,80665 m/s², editável) e chão com atrito
- 7.3 colisão entre corpos
- 7.4 ligar eixos da transmissão a corpos
- 7.5 testes: queda livre e plano inclinado

**Etapa 8: rodas e tração**
- 8.1 roda: raio, massa, atrito com o chão
- 8.2 roda no eixo movido por motor e engrenagens
- 8.3 aceleração e velocidade em km/h; limite de aderência (patina)
- 8.4 chassi simples e primeiro carrinho com motor ideal
- 8.5 diferencial
- 8.6 testes: aceleração e velocidade final batem com a conta

**Etapa 9: pesos, cordas e polias**
- 9.1 corda e polia fixa com peso pendurado
- 9.2 peso que desce gira um eixo (τ = m·g·r)
- 9.3 guincho, talha e vantagem mecânica
- 9.4 mola (k em N/m)
- 9.5 alavanca e plano inclinado
- 9.6 teste de conservação de energia

**Etapa 10: juntas e montagem**
- 10.1 soldar ou colar peças (junta rígida)
- 10.2 pino e articulação
- 10.3 ferramenta de montagem: encaixar peças em eixos; lista de peças
- 10.4 quebra de junta por força máxima

## Fase C: água
**Etapa 11: água e flutuação**
- 11.1 recipiente, nível, densidade e temperatura da água
- 11.2 empuxo e flutuação
- 11.3 arrasto na água
- 11.4 hélice (eixo gira, empurra a água)

**Etapa 12: água em movimento**
- 12.1 vazão (L/min) entre recipientes; vasos comunicantes
- 12.2 pressão (kPa, bar) e profundidade
- 12.3 partículas de água 2D (visual)
- 12.4 testes

**Etapa 13: água e rotação**
- 13.1 roda d'água (água vira torque)
- 13.2 turbina
- 13.3 bomba movida por eixo
- 13.4 teste de balanço de energia

## Fase D: eletricidade
**Etapa 14: circuito DC**
- 14.1 fios e nós
- 14.2 bateria, resistor, lâmpada, chave
- 14.3 solver (Ohm, Kirchhoff, série e paralelo)
- 14.4 medidores (V, A, Ω, W)
- 14.5 testes

**Etapa 15: motor elétrico**
- 15.1 motor DC (R, kt, ke)
- 15.2 curva torque × rpm
- 15.3 ligação elétrica e mecânica
- 15.4 consumo em W e kWh; autonomia

**Etapa 16: geradores**
- 16.1 gerador DC (eixo gira, gera tensão)
- 16.2 gerador por peso (peso desce, gira, acende a lâmpada)
- 16.3 freio elétrico (torque resistente do gerador)
- 16.4 rendimento

**Etapa 17: ímãs e bobinas**
- 17.1 ímã permanente (campo simplificado)
- 17.2 bobina e indução (fluxo vira tensão)
- 17.3 rotor com ímãs e bobinas (gerador de ímã)
- 17.4 eletroímã

**Etapa 18: resistência, calor e armazenamento**
- 18.1 efeito Joule: aquecimento em °C
- 18.2 resistência variável (potenciômetro)
- 18.3 capacitor
- 18.4 bateria com capacidade (Ah) e queda de tensão

## Fase E: projetos
**Etapa 19: carrinho de brinquedo** (projeto de referência completo)
- 19.1 montagem guiada: chassi, rodas, motor, engrenagens
- 19.2 versão a peso (gerador por peso)
- 19.3 comparar variações (relação de engrenagens × velocidade final)

**Etapa 20: lista de materiais e custo**
- 20.1 lista de peças com massa e material
- 20.2 preço por peça em R$ e total
- 20.3 exportar lista (CSV)

**Etapa 21: biblioteca de peças**
- 21.1 salvar subconjunto como peça
- 21.2 catálogo de peças prontas
- 21.3 importar e exportar peças

**Etapa 22: acabamento**
- 22.1 desempenho (medir e otimizar)
- 22.2 tutorial dentro do jogo
- 22.3 tema escuro e atalhos

## Depois (ideias, sem ordem)
Vista 3D; engrenagens cônicas e helicoidais; vento; exportar para impressão 3D; desafios com objetivo; toque no celular.
