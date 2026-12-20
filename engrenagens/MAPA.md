# Engrenagens: mapa do projeto

Projeto Godot 4.8-stable (versão padrão, não a .NET; verificada em 19/12/2026, confirmada na parte 0.1). Para abrir: instalar o Godot 4.8 (grátis), abrir `engrenagens/project.godot` e apertar F5.

Hoje o projeto abre uma cena 3D (piso claro com grade de 1 m, um cubo laranja de 1 m como escala, luz com sombras e câmera orbital com vistas ortográficas, parte 0.4), com o relógio de simulação de passo fixo, botões de simular, pausar, passo a passo e velocidades e o aviso de valor inválido (parte 0.5), tem o executor de testes (`teste/`, parte 0.2) e as conversões de unidades (`scripts/nucleo/unidades.gd`, parte 0.3, usadas no texto da tela). Desde a parte 1.1 existe a peça base com a lista de peças na cena (`scripts/pecas/`) e uma peça de teste, um cilindro azul de 30 cm ao lado do cubo. Ainda não há física, seleção nem painel de propriedades.

| Arquivo ou pasta | O que tem | Tamanho |
|---|---|---|
| `project.godot` | Configuração: nome, cena principal, renderizador Compatibility, Jolt, idioma pt_BR | 21 linhas |
| `cenas/principal.tscn` | Cena principal mínima (nó raiz e o script) | 6 linhas |
| `scripts/principal.gd` | Monta ambiente, luz com sombras, piso, cubo de 1 m, a lista de peças com o cilindro de teste (`pecas`, público), câmera, os textos da tela (info com contagem de peças e ajuda) e o painel do relógio (tempo simulado, Simular/Pausar, Passo, velocidades 0,1× a 2×, aviso em vermelho); `relogio` (público) avança em `_physics_process`, a tela se atualiza em `_process`; Espaço = simular/pausar | 229 linhas |
| `scripts/principal.gd.uid` | Identificador que o Godot gera para o script (vai para o Git; não editar) | 1 linha |
| `scripts/nucleo/unidades.gd` | `class_name Unidades`: conversões para e do SI (`para_si`, `de_si`), formato pt-BR (`formatar_numero`, `formatar`), leitura de texto como “1,5 kg” (`ler`) e a tabela de unidades por grandeza (`TABELA`, `padrao`, `unidades_da`) | 314 linhas |
| `scripts/nucleo/unidades.gd.uid` | Identificador gerado pelo Godot (vai para o Git; não editar) | 1 linha |
| `scripts/nucleo/camera_orbital.gd` | `class_name CameraOrbital` (Camera3D): órbita, deslocar, zoom, enquadrar (F), vistas ortográficas frente, lado e topo (1, 3, 7); matemática em funções estáticas (`orientacao`, `posicao`, `deslocamento`, `distancia_para_enquadrar`...); sinal `mudou` | 214 linhas |
| `scripts/nucleo/piso_grade.gd` | `class_name PisoGrade` (MeshInstance3D): piso claro de 2.000 m com grade de 1 m por sombreador (linhas suaves que somem à distância, eixo X vermelho e Z azul), recebe sombras | 64 linhas |
| `scripts/nucleo/camera_orbital.gd.uid`, `scripts/nucleo/piso_grade.gd.uid` | Identificadores gerados pelo Godot (vão para o Git; não editar) | 1 linha cada |
| `scripts/pecas/peca.gd` | `class_name Peca` (Node3D): peça base com `id`, `tipo` (nome em texto), `nome`, transformação (posição em m, rotação em rad) e dados salváveis: `dados()`, `validar(d)` (devolve "" ou a frase do problema, sem mudar nada), `carregar(d)` (valida e só então aplica; peça já na lista não troca de id); ajudantes estáticos `e_numero`, `e_inteiro`, `e_vetor3`, `vetor3`. Peça nova herda e sobrescreve `dados`, `validar` e `_aplicar` chamando `super` | 99 linhas |
| `scripts/pecas/peca_cilindro.gd` | `class_name PecaCilindro` (extends Peca, tipo `"cilindro"`): peça de teste da 1.1, cilindro com eixo em Z, raio e comprimento em m (1 mm a 10 m, por `definir_raio` e `definir_comprimento`, que recusam NaN e fora do limite), cor; malha e material gerados por código | 97 linhas |
| `scripts/pecas/lista_pecas.gd` | `class_name ListaPecas` (Node3D, as peças são filhas): dá os ids (1, 2, 3..., nunca reaproveitados), `adicionar`, `remover` (devolve a peça sem liberar), `por_id`, `todas`, `quantidade`, `proximo_id`; `criar_por_tipo(nome)` (peça pelo nome do tipo; tipo novo = uma linha) e `tipos()`; `dados()` e `carregar(d)` da lista inteira (confere tudo antes de trocar; com erro a lista fica como estava); sinal `mudou` | 139 linhas |
| `scripts/pecas/*.gd.uid` | Identificadores gerados pelo Godot (vão para o Git; não editar) | 1 linha cada |
| `scripts/sim/relogio_sim.gd` | `class_name RelogioSim` (RefCounted, sem Node): relógio de passo fixo de 1/240 s (`avancar(delta)` chamado a cada quadro de física; sinal `subpasso(dt)` a cada sub-passo; sinal `mudou`); `iniciar`, `pausar`, `alternar`, `passo_a_passo` (1/60 s = 4 sub-passos), `definir_velocidade` (0,1×, 0,25×, 0,5×, 1×, 2×); tempo = sub-passos × passo; teto de 32 sub-passos por chamada; proteção NaN/infinito: `verificar`, `verificar_vetor`, `parar_com_aviso` (pausam e deixam `aviso` para a tela); `texto_tempo` | 129 linhas |
| `scripts/sim/relogio_sim.gd.uid` | Identificador gerado pelo Godot (vai para o Git; não editar) | 1 linha |
| `teste/rodar.gd` | Executor: roda todo `teste/checks/*.gd` (`rodar()` devolve a lista de falhas), imprime ok/FALHA e sai com 0 ou 1 | 34 linhas |
| `teste/checks/check_exemplo.gd` | Check de exemplo (engrenagens 20:40: metade da rpm, dobro do torque) | 28 linhas |
| `teste/checks/check_unidades.gd` | Check da 0.3: constantes, tabela, conversões com respostas de caderno, ida e volta, formato pt-BR, leitura de texto válida e inválida | 262 linhas |
| `teste/checks/check_camera.gd` | Check da 0.4: posição e orientação da câmera (frente, lado, topo, 48 combinações de ângulos), limites, zoom, deslocamento, enquadrar, vistas e a câmera inteira fora da cena | 200 linhas |
| `teste/checks/check_relogio.gd` | Check da 0.5: passo fixo (4 por quadro a 60 Hz; também 120, 144 e 50 Hz), velocidades, troca no meio, passo a passo, pausa e retomada, NaN e infinito (pausa e aviso, inclusive no meio do quadro), delta inválido, teto por chamada, sinal `mudou`, determinismo, texto do tempo | 361 linhas |
| `teste/checks/check_pecas.gd` | Check da 1.1: cilindro (medidas, eixo em Z pela malha, limites), dados em ida e volta (direta e por JSON), 33 casos de dados inválidos que não mudam a peça, ids da lista (sequência, id de arquivo, sem reaproveitar), recusas, remover e voltar, lista em ida e volta, 10 arquivos ruins que deixam a lista intacta, troca da lista e sinal `mudou` | 355 linhas |
| `teste/foto.gd` | Tira foto PNG de uma cena em `teste/saida/` (precisa de janela virtual, ver `docs/regras/testes.md`) | 39 linhas |
| `teste/checar.sh` | Atalho: importar, `--check-only` em todos os scripts e rodar os checks | 26 linhas |
| `teste/*.gd.uid`, `teste/checks/*.gd.uid` | Identificadores gerados pelo Godot (vão para o Git; não editar) | 1 linha cada |

Plano de pastas (confirmado na 0.1; cada pasta nasce quando a parte pede; `scripts/nucleo/` nasceu na 0.3, `scripts/sim/` na 0.5 e `scripts/pecas/` na 1.1): `scripts/sim/` (física e dados, sem Node), `scripts/nucleo/` (unidades, projeto salvo, materiais), `scripts/pecas/`, `scripts/ui/`, `cenas/`, `teste/`.

## Como alterar
1. Ler este mapa e abrir só os arquivos ligados à mudança.
2. Cada `class_name` é único no projeto: procurar antes de criar. Em uso: `Unidades`, `CameraOrbital`, `PisoGrade`, `RelogioSim`, `Peca`, `PecaCilindro`, `ListaPecas`.
3. Ao criar ou mover um arquivo, atualizar este mapa.
4. O Godot cria um `.gd.uid` ao lado de cada script novo (ao importar): gravar junto com o script.
