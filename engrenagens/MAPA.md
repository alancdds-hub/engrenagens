# Engrenagens: mapa do projeto

Godot 4.8-stable (versão padrão, não a .NET), 3D, GDScript. Abrir `project.godot`, F5. Detalhes no topo de cada arquivo.

Hoje: cena 3D, relógio e cilindro de teste; adicionar, selecionar, mover, girar, editar, copiar, desfazer, salvar, exportar e autosave. Sem física ainda.

Caminhos dentro de `engrenagens/`. `class_name` é único. O `.gd.uid` de cada `.gd` novo vai junto.

| Arquivo | O que é |
|---|---|
| `project.godot`, `cenas/principal.tscn` | Configuração (Compatibility, Jolt, pt_BR) e cena mínima |
| `scripts/principal.gd` | Monta cena, peças, seleção, manipulador, câmera, textos, coluna da direita e a entrada (mouse e teclas) |
| `scripts/principal_historico.gd` | Estende `principal.gd` e passa arrasto, giro, colar e excluir pelo histórico; Ctrl+Z e Ctrl+Y |
| `scripts/principal_projeto.gd` | Estende o de cima com Salvar, Abrir, Exportar, Importar e o aviso do resultado |
| `scripts/principal_autosave.gd` | Estende o de cima com o autosave e a pergunta de recuperar ao abrir |
| `scripts/principal_adicionar.gd` | Script da cena: estende o de cima com “Adicionar” (peça no centro da vista) |
| `scripts/ui/painel_propriedades.gd` | `PainelPropriedades`: caixa da peça selecionada; `corpo()` rola; aviso no pé |
| `scripts/ui/botoes_edicao.gd` | `BotoesEdicao`: Copiar, Colar e Excluir no painel; avisam por sinal |
| `scripts/ui/botoes_historico.gd` | `BotoesHistorico`: Desfazer e Refazer abaixo do relógio |
| `scripts/ui/botoes_projeto.gd` | `BotoesProjeto`: Salvar e Abrir na linha do Desfazer |
| `scripts/ui/botoes_arquivo.gd` | `BotoesArquivo`: Exportar e Importar, abaixo do Desfazer |
| `scripts/ui/troca_arquivo.gd` | `TrocaArquivo`: diálogo de arquivos no computador; baixar e enviar no navegador |
| `scripts/ui/botoes_adicionar.gd` | `BotoesAdicionar`: linha “Adicionar:”, um botão por tipo de peça |
| `scripts/ui/campo_unidade.gd` | `CampoUnidade`: caixa com unidade, pt-BR, limites, modo derivado, sinais `mudou` e `invalido` |
| `scripts/ui/campo_texto.gd` | `CampoTexto`: campo de texto com rótulo (nome da peça) |
| `scripts/ui/campos_posicao.gd` | `CamposPosicao`: X, Y, Z, giro em Z e os dois passos (0 = sem encaixe) |
| `scripts/ui/campos_material.gd` | `CamposMaterial`: material, volume (derivado) e massa automática ou manual |
| `scripts/ui/campos_cilindro.gd` | `CamposCilindro`: raio e comprimento do cilindro selecionado (some para outras peças) |
| `scripts/nucleo/unidades.gd` | `Unidades`: conversões para e do SI, formato pt-BR, leitura de “1,5 kg” |
| `scripts/nucleo/materiais.gd` | `Materiais`: catálogo de 12 materiais (densidade, atrito, cor, brilho) |
| `scripts/nucleo/selecao.gd` | `Selecao`: peça selecionada, escolha por raio, sinal `mudou` |
| `scripts/nucleo/area_transferencia.gd` | `AreaTransferencia`: copiar guarda `dados()` da peça; colar cria peça nova (id novo, “(cópia)”, +10 cm em X) |
| `scripts/nucleo/comando.gd` | `Comando`: um passo que dá para desfazer (`nome`, `aplicar`, `desfazer`, `juntar`); as regras das filhas estão no topo |
| `scripts/nucleo/historico_comandos.gd` | `HistoricoComandos`: pilhas de desfazer e refazer (máximo 100), junta edições até `fechar_passo`, sinal `mudou` |
| `scripts/nucleo/ligacao_historico.gd` | `LigacaoHistorico`: liga o histórico ao painel, gestos, colar e excluir (foto da peça selecionada) |
| `scripts/nucleo/comando_criar_peca.gd` | `ComandoCriarPeca`: criar peça; desfazer libera, refazer recria com o mesmo id |
| `scripts/nucleo/comando_excluir_peca.gd` | `ComandoExcluirPeca`: excluir peça; desfazer recria com os mesmos dados, id e lugar na ordem |
| `scripts/nucleo/comando_mudar_propriedade.gd` | `ComandoMudarPropriedade`: posição, giro, nome, material, massa, medidas; guarda só o que mudou |
| `scripts/nucleo/manipulacao.gd` | `Manipulacao`: matemática estática de encaixe, mover por eixo, girar em Z, `pode_girar` |
| `scripts/nucleo/manipulador.gd` | `Manipulador`: setas dos eixos e anel de giro (clicar e arrastar), modo mover ou girar. Passa de 15 KB |
| `scripts/nucleo/giro_em_z.gd` | `GiroEmZ`: conta do ângulo do mouse em torno de Z e o estado de um giro |
| `scripts/nucleo/camera_orbital.gd` | `CameraOrbital`: órbita, deslocar, zoom, enquadrar (F), vistas 1, 3 e 7 |
| `scripts/nucleo/piso_grade.gd` | `PisoGrade`: piso com grade de 1 m |
| `scripts/pecas/peca.gd` | `Peca`: peça base (id, tipo, nome, transformação, material, massa, `dados`, `validar`, `carregar`, destaque) |
| `scripts/pecas/peca_cilindro.gd` | `PecaCilindro`: cilindro com eixo em Z, raio, comprimento, contorno de destaque |
| `scripts/pecas/peca_eixo.gd` | `PecaEixo`: eixo (cilindro fino, 25 mm × 50 cm de início), tipo “eixo” |
| `scripts/pecas/lista_pecas.gd` | `ListaPecas`: ids que nunca se repetem, adicionar, remover, `criar_por_tipo`, `dados` e `carregar` da lista |
| `scripts/nucleo/formato_projeto.gd` | `FormatoProjeto`: projeto em texto JSON (`formato`, `versao`, `projeto`); `ler` e `carregar` conferem tudo antes de trocar |
| `scripts/nucleo/projeto_arquivo.gd` | `ProjetoArquivo`: salva (via `.tmp`) e abre o projeto no disco |
| `scripts/nucleo/autosave.gd` | `Autosave`: grava em `user://autosave.json` a cada 2 min e ao fechar, só se mudou |
| `scripts/sim/relogio_sim.gd` | `RelogioSim`: passo fixo de 1/240 s, velocidades, aviso de NaN |
| `teste/rodar.gd`, `teste/checar.sh` | Executor de testes e atalho (`bash engrenagens/teste/checar.sh`) |
| `teste/checks/check_*.gd` | Um check sem janela por assunto |
| `teste/integracao_*.gd` | Testes com janela virtual, fora do `checar.sh` (`docs/regras/testes.md`, item 6b) |
| `teste/foto.gd` | Tira foto PNG de uma cena para `teste/saida/` |
| `scripts/**/*.gd.uid`, `teste/**/*.gd.uid` | Identificadores do Godot (vão para o Git; não editar) |

Pastas: ver `docs/regras/codigo.md`.

## Como alterar
1. Ler este mapa e abrir só os arquivos ligados à mudança.
2. Ao criar ou mover um arquivo, acrescentar uma linha aqui (uma linha só, sem detalhes; máximo 6 KB no total).
3. Teste de integração: arquivo novo por parte.
