# Etapa 1: peças e painel de propriedades

Redividida em 20/12/2026 em partes menores (1 por conversa; ver “Tamanho de uma parte” no `ROADMAP.md`). Pedaços N.x-k: fazer na ordem.

Objetivo: criar, selecionar e editar peças. O usuário vê: clica numa peça, o painel abre, digita “2,5 kg” e a peça muda.
Ler antes: `docs/gdd/jogo.md` e `docs/gdd/unidades.md`.

## Feito (6 partes)
- 1.1 peça base, lista de peças e cilindro de teste
- 1.2 catálogo de materiais, massa automática ou manual
- 1.3a seleção por raio da câmera
- 1.3b-1 contorno de destaque na peça
- 1.3b-2 contorno ligado à seleção
- 1.4a matemática de mover e girar (encaixe, eixo, Z), sem tela: `scripts/nucleo/manipulacao.gd`

## Falta (22 partes)

**1.4b setas e anel na cena** (4 pedaços). Na fase A as peças de transmissão só giram em torno de Z (eixos paralelos); girar em X e Y fica bloqueado (única exceção: o sem-fim, na 4.4). W = mover, E = girar.
- 1.4b-1 setas dos eixos X, Y e Z desenhadas na peça selecionada, só visual; teclas W e E trocam o modo; as setas não têm contorno e não entram na contagem de peças · **Esforço: Alto**
- 1.4b-2 arrastar uma seta move a peça (`Manipulacao.mover_por_eixo`, passo de 1 cm); o clique na seta pega antes da seleção e não desmarca a peça · **Esforço: Alto**
- 1.4b-3 anel de giro em Z desenhado no modo girar (X e Y bloqueados por `pode_girar`), só visual · **Esforço: Alto**
- 1.4b-4 arrastar o anel gira a peça (`girar_em_z`, passo de 5°); integração com janela virtual e fotos · **Esforço: Alto**

**1.5 painel de propriedades** (5 pedaços)
- 1.5-1 painel (`Control`) que abre à direita ao selecionar e fecha ao desmarcar, com o nome da peça; clicar nele não desmarca a peça; sem campos ainda · **Esforço: Alto**
- 1.5-2 componente de campo com unidade (`CampoUnidade`: mostra em pt-BR, aceita “2,5 kg” por `Unidades`, valor inválido volta ao anterior, sinal de mudança); só o componente e o check dele · **Esforço: Alto**
- 1.5-3 campos de nome, posição X, Y e Z (m e cm) e giro em Z (°) ligados à peça por `Manipulacao`; campos de passo de posição e de ângulo (0 = sem encaixe) · **Esforço: Alto**
- 1.5-4 campos de material (lista) e de massa (automática ou manual); massa automática e volume em cinza (derivados) · **Esforço: Alto**
- 1.5-5 campos próprios do cilindro (raio e comprimento, com limites); integração com janela virtual e fotos do painel · **Esforço: Alto**

**1.6 copiar, colar, excluir** (3 pedaços)
- 1.6-1 excluir a peça selecionada (Delete): `ListaPecas.remover` e `free`; a seleção se limpa · **Esforço: Alto**
- 1.6-2 copiar e colar (Ctrl+C e Ctrl+V): cópia pelos `dados`, id novo, nome com “cópia”, deslocada 10 cm, vira a selecionada · **Esforço: Alto**
- 1.6-3 botões Copiar, Colar e Excluir no painel; integração · **Esforço: Alto**

**1.7 desfazer e refazer** (5 pedaços)
- 1.7-1 estrutura de comandos (`Comando` com aplicar e desfazer, pilhas, limite de 100) e o check dela · **Esforço: Máximo** (a estrutura de comandos serve para toda edição futura)
- 1.7-2 comandos de criar e excluir peça · **Esforço: Alto**
- 1.7-3 comando de mudar propriedade (posição, giro, massa, material…), juntando edições seguidas (arrastar = 1 comando) · **Esforço: Alto**
- 1.7-4 ligar às ações que já existem (mover, girar, painel, colar, excluir) · **Esforço: Alto**
- 1.7-5 Ctrl+Z e Ctrl+Y, botões e texto “Desfeito: …”; integração · **Esforço: Alto**

**1.8 salvar e carregar** (5 pedaços)
- 1.8-1 formato do projeto (JSON com `versao`, validar tudo antes de substituir, erro com texto claro) e o check dele · **Esforço: Alto**
- 1.8-2 salvar e abrir no computador (`user://`), botões Salvar e Abrir · **Esforço: Alto**
- 1.8-3 exportar e importar arquivo (diálogo de arquivo; no navegador, baixar e enviar) · **Esforço: Alto**
- 1.8-4 autosave a cada 2 min e ao fechar, com oferta de recuperar ao abrir · **Esforço: Alto**
- 1.8-5 arredondar os números gravados (pendência da 1.1: 1,8 m sai como 1.79999995…) e teste de ida e volta com muitas peças · **Esforço: Alto**
