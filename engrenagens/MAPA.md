# Engrenagens: mapa do projeto (versão curta, 20/12/2026)

Godot 4.8-stable (versão padrão, não a .NET), 3D, GDScript. Abrir `engrenagens/project.godot` e apertar F5. Para detalhes de um arquivo, abrir o próprio arquivo (o topo e os nomes das funções dizem o que ele faz). A versão longa antiga deste mapa está no commit `fbed762` (`get_file_contents` com `sha`): só ler se realmente precisar.

Hoje o jogo abre uma cena 3D (piso com grade de 1 m, cubo de 1 m, luz com sombras, câmera orbital), relógio de simulação (simular, pausar, passo, velocidades), um cilindro de aço de teste, seleção por clique (contorno amarelo), setas dos eixos que movem a peça de 1 em 1 cm (W) e modo girar (E), com o anel de giro em Z que se arrasta para girar a peça em passos de 5° (1.4b-4). Com a peça selecionada aparece à direita o painel de propriedades, por enquanto só com o nome (1.5-1). O componente de campo com unidade (`CampoUnidade`, 1.5-2) já existe, mas ainda não está no painel (entra na 1.5-3). Ainda não há física nem salvar.

Todos os caminhos abaixo são dentro de `engrenagens/`. Cada `class_name` é único: procurar antes de criar. Cada `.gd` novo gera um `.gd.uid` ao importar: gravar junto.

| Arquivo | O que é |
|---|---|
| `project.godot`, `cenas/principal.tscn` | Configuração (Compatibility, Jolt, pt_BR) e cena mínima com o script |
| `scripts/principal.gd` | Monta a cena, a lista de peças, a seleção, o manipulador, câmera, textos, a coluna da direita (relógio e painel de propriedades) e toda a entrada (mouse e teclas) |
| `scripts/ui/painel_propriedades.gd` | `PainelPropriedades`: caixa à direita, aparece com a peça selecionada e mostra o nome; segura o clique (não desmarca a peça); `corpo()` é onde entram os campos (1.5-2 a 1.5-5) |
| `scripts/ui/campo_unidade.gd` | `CampoUnidade`: rótulo + caixa de texto com unidade; mostra em pt-BR, lê “2500 g” por `Unidades`, inválido volta ao valor bom, sinais `mudou` e `invalido`, solta o foco com Enter, Esc ou clique fora |
| `scripts/nucleo/unidades.gd` | `Unidades`: conversões para e do SI, formato pt-BR, leitura de “1,5 kg” |
| `scripts/nucleo/materiais.gd` | `Materiais`: catálogo de 12 materiais (densidade, atrito, cor, brilho) |
| `scripts/nucleo/selecao.gd` | `Selecao`: peça selecionada, escolha por raio, sinal `mudou` |
| `scripts/nucleo/manipulacao.gd` | `Manipulacao`: matemática estática de encaixe, mover por eixo, girar em Z, `pode_girar` |
| `scripts/nucleo/manipulador.gd` | `Manipulador`: setas dos eixos (clicáveis, arrastar move a peça), anel de giro em Z (clicável, arrastar gira a peça), modo mover ou girar. Já passa de 15 KB: não ampliar |
| `scripts/nucleo/giro_em_z.gd` | `GiroEmZ`: conta do ângulo do mouse em torno de Z (raio contra o plano do anel) e o estado de um giro |
| `scripts/nucleo/camera_orbital.gd` | `CameraOrbital`: órbita, deslocar, zoom, enquadrar (F), vistas 1, 3 e 7 |
| `scripts/nucleo/piso_grade.gd` | `PisoGrade`: piso com grade de 1 m |
| `scripts/pecas/peca.gd` | `Peca`: peça base (id, tipo, nome, transformação, material, massa, `dados`, `validar`, `carregar`, destaque) |
| `scripts/pecas/peca_cilindro.gd` | `PecaCilindro`: cilindro com eixo em Z, raio, comprimento, contorno de destaque |
| `scripts/pecas/lista_pecas.gd` | `ListaPecas`: ids que nunca se repetem, adicionar, remover, `criar_por_tipo`, `dados` e `carregar` da lista |
| `scripts/sim/relogio_sim.gd` | `RelogioSim`: passo fixo de 1/240 s, velocidades, aviso de NaN |
| `teste/rodar.gd`, `teste/checar.sh` | Executor de testes e atalho (`bash engrenagens/teste/checar.sh`) |
| `teste/checks/check_*.gd` | Um check sem janela por assunto: exemplo, unidades, camera, relogio, pecas, materiais, selecao, destaque, manipulacao, manipulador, arrasto, giro, painel, campo_unidade |
| `teste/integracao_selecao.gd`, `teste/integracao_arrasto.gd`, `teste/integracao_giro.gd`, `teste/integracao_painel.gd`, `teste/integracao_campo.gd` | Testes com janela virtual (os quatro primeiros na cena principal; o do campo só no componente), fora do `checar.sh` (comando em `docs/regras/testes.md`, item 6b) |
| `teste/foto.gd` | Tira foto PNG de uma cena para `teste/saida/` |
| `scripts/**/*.gd.uid`, `teste/**/*.gd.uid` | Identificadores do Godot (vão para o Git; não editar) |

Plano de pastas: `scripts/sim/` (física e dados, sem Node), `scripts/nucleo/` (unidades, materiais, seleção, manipulação), `scripts/pecas/`, `scripts/ui/`, `cenas/`, `teste/`.

## Como alterar
1. Ler este mapa e abrir só os arquivos ligados à mudança.
2. Ao criar ou mover um arquivo, acrescentar uma linha aqui (uma linha só, sem detalhes; máximo 6 KB no total).
3. Arquivo de teste de integração novo por parte: não ampliar os antigos (regravar 30 KB custa caro).
