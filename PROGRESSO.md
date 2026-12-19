# Engrenagens: progresso

Regras de trabalho e de troca de contas: `REGRAS.md` (ler primeiro). Desenho do jogo: `GDD.md`. Ordem das etapas: `ROADMAP.md`. Mapa dos arquivos: `engrenagens/MAPA.md`.

## Em andamento (trava)
Nenhuma. Formato: **parte** · base `hash` · arquivos que vai mexer · data. Quem assume uma trava aberta segue a seção 5 do `REGRAS.md`.

## Próximo passo exato
Etapa 0, parte 0.1: criar `engrenagens/index.html` com um `<canvas>` em tela cheia e `engrenagens/js/principal.js` com o laço de desenho (`requestAnimationFrame` como primeira instrução do quadro, resto em `try/catch`, `addEventListener('error', ...)` que escreve o erro numa faixa na tela) e desenhar uma grade de 1 m. Atualizar `engrenagens/MAPA.md`. Projeto novo, sem armadilhas conhecidas. Antes de começar, se o usuário quiser trocar a tecnologia padrão (JavaScript + Canvas 2D), decidir agora.

## Estável (último estado que o usuário aprovou jogando)
Nenhum aprovado ainda. Ainda não há código.

## A testar pelo usuário
Marque [x] quando aprovar; o Claude anota aqui tudo o que pedir para testar.
- (nada ainda)

## Pedidos do usuário
- 19/12/2026: o jogo é um simulador de física para projetar construções (ex.: carrinho de brinquedo): engrenagens, correntes, pesos, água, velocidade; depois eletricidade (gerador por peso, ímã, resistência).
- 19/12/2026: clicar em qualquer objeto e editar todas as configurações: peso em kg, velocidade em km/h, medidas em m e cm.
- 19/12/2026: usar as unidades do Brasil em tudo, inclusive temperatura em °C.
- 19/12/2026: começar pelo básico: um sistema consistente de engrenagens.
- 19/12/2026: por ora só GDD e roadmap, no maior número de partes possível; nada do simulador ainda.
- 19/12/2026: autorização permanente para gravar e juntar direto na main; responder em português, curto e direto.

## Como voltar atrás
Ver `REGRAS.md`, seção 11.

## Estado do projeto
Projeto novo: só documentos (regras, GDD v1, roadmap). Nenhum código. Tecnologia padrão assumida: JavaScript puro + Canvas 2D, abre no navegador. Para jogar, depois da etapa 0: abrir `engrenagens/index.html`.

### Feito
- Sistema de trabalho (`REGRAS.md`, `PROGRESSO.md`, `MAPA.md`) e `.gitignore`.
- `GDD.md` v1 e `ROADMAP.md` com 23 etapas divididas em partes (19/12/2026).

### Próxima etapa
Etapa 0: esqueleto e testes. Partes: 0.1 index.html + laço de desenho à prova de erro + grade; 0.2 pasta `teste/` (globais.js, smoke.js, checks base e laço); 0.3 `unidades.js` com testes; 0.4 câmera (pan, zoom, régua); 0.5 laço de simulação em passo fixo com play, pausa e câmera lenta.

Teste: a partir da 0.2, `cd teste && npm i && npm test`.

### Pendências e avisos
- Responder as perguntas em aberto do `GDD.md` (nome do jogo, vista 2D, sandbox ou desafios, só PC ou também toque).
- Valores de rendimento, orçamento de desempenho e passo de simulação do GDD são estimativas a medir na etapa 0 e 3.

## Histórico de etapas concluídas
- **Criação do sistema, GDD e roadmap** (19/12/2026). `REGRAS.md`, `PROGRESSO.md`, `GDD.md`, `ROADMAP.md`, `engrenagens/MAPA.md`, `.gitignore`. Commit anterior (para voltar): `10b8e9291e2765be676b3c8aa2162f29b3f69ce6`.
