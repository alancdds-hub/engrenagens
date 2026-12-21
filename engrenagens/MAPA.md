# Engrenagens: mapa do projeto

Godot 4.8-stable (versão padrão, não a .NET), 3D, GDScript. Abrir `project.godot`, F5.

Hoje: editor 3D de peças (cilindro de teste, eixo, mancal, volante), sem física ainda.

Caminhos dentro de `engrenagens/`. `class_name` é único. O `.gd.uid` de cada `.gd` novo vai junto (não editar).

| Arquivo | O que é |
|---|---|
| `project.godot`, `cenas/principal.tscn` | Configuração e cena |
| `scripts/principal.gd` | Monta cena, peças, ferramentas, textos e entrada |
| `scripts/principal_historico.gd` | Estende `principal.gd`: arrasto, giro, colar e excluir pelo histórico; Ctrl+Z e Ctrl+Y |
| `scripts/principal_projeto.gd` | Estende o de cima com Salvar, Abrir, Exportar, Importar e aviso |
| `scripts/principal_autosave.gd` | Estende o de cima com autosave e a pergunta de recuperar |
| `scripts/principal_adicionar.gd` | Estende o de cima com “Adicionar” (peça no centro da vista) |
| `scripts/principal_encaixe.gd` | Estende o de cima com o encaixe do eixo no mancal |
| `scripts/principal_inercia.gd` | Script da cena: estende o de cima com o bloco de massa e J |
| `scripts/ui/painel_propriedades.gd` | `PainelPropriedades` |
| `scripts/ui/botoes_edicao.gd` | `BotoesEdicao`: Copiar, Colar, Excluir |
| `scripts/ui/botoes_historico.gd` | `BotoesHistorico`: Desfazer e Refazer abaixo do relógio |
| `scripts/ui/botoes_projeto.gd` | `BotoesProjeto`: Salvar e Abrir na linha do Desfazer |
| `scripts/ui/botoes_arquivo.gd` | `BotoesArquivo`: Exportar e Importar, abaixo do Desfazer |
| `scripts/ui/troca_arquivo.gd` | `TrocaArquivo`: diálogo de arquivos; baixar e enviar no navegador |
| `scripts/ui/botoes_adicionar.gd` | `BotoesAdicionar`: linha “Adicionar:”, um botão por tipo de peça |
| `scripts/ui/campo_unidade.gd` | `CampoUnidade`: caixa com unidade, pt-BR e limites |
| `scripts/ui/campo_texto.gd` | `CampoTexto`: campo de texto com rótulo (nome da peça) |
| `scripts/ui/campos_posicao.gd` | `CamposPosicao`: X, Y, Z, giro em Z e os passos (0 = sem encaixe) |
| `scripts/ui/campos_material.gd` | `CamposMaterial`: material, volume, massa |
| `scripts/ui/campos_cilindro.gd` | `CamposCilindro`: raio e comprimento |
| `scripts/ui/campos_inercia.gd` | `CamposInercia`: massa e J do volante, só leitura |
| `scripts/ui/campos_mancal.gd` | `CamposMancal`: atrito do mancal |
| `scripts/nucleo/unidades.gd` | `Unidades`: conversões para e do SI, formato pt-BR, leitura de “1,5 kg” |
| `scripts/nucleo/materiais.gd` | `Materiais`: catálogo de 12 materiais (densidade, atrito, cor, brilho) |
| `scripts/nucleo/selecao.gd` | `Selecao`: peça selecionada, escolha por raio, sinal `mudou` |
| `scripts/nucleo/area_transferencia.gd` | `AreaTransferencia`: copiar e colar (“(cópia)”, +10 cm em X, sem a ligação) |
| `scripts/nucleo/comando.gd` | `Comando`: um passo que dá para desfazer |
| `scripts/nucleo/historico_comandos.gd` | `HistoricoComandos`: desfazer e refazer (máx. 100), junta edições até `fechar_passo` |
| `scripts/nucleo/ligacao_historico.gd` | `LigacaoHistorico`: liga o histórico ao painel, gestos, colar e excluir |
| `scripts/nucleo/comando_criar_peca.gd` | `ComandoCriarPeca`: criar peça, com desfazer |
| `scripts/nucleo/comando_excluir_peca.gd` | `ComandoExcluirPeca`: excluir peça; desfazer recria com dados, id e ordem |
| `scripts/nucleo/comando_mudar_propriedade.gd` | `ComandoMudarPropriedade`: guarda só o que mudou |
| `scripts/nucleo/ligacao_pecas.gd` | `LigacaoPecas`: peça presa a peça (`Peca.preso_a`); recusa ciclo |
| `scripts/nucleo/comando_ligar_peca.gd` | `ComandoLigarPeca`: prender ou soltar, com desfazer |
| `scripts/nucleo/encaixe_mancal.gd` | `EncaixeMancal`: quando o eixo encaixa no mancal e solta |
| `scripts/nucleo/comando_grupo.gd` | `ComandoGrupo`: vários comandos num passo (`HistoricoComandos.anexar`) |
| `scripts/nucleo/manipulacao.gd` | `Manipulacao`: matemática de encaixe, mover por eixo, girar em Z, `pode_girar` |
| `scripts/nucleo/manipulador.gd` | `Manipulador`: setas dos eixos e anel de giro |
| `scripts/nucleo/giro_em_z.gd` | `GiroEmZ`: conta do ângulo do mouse em torno de Z e o estado de um giro |
| `scripts/nucleo/camera_orbital.gd` | `CameraOrbital`: órbita, deslocar, zoom, enquadrar (F), vistas 1, 3, 7 |
| `scripts/nucleo/piso_grade.gd` | `PisoGrade`: piso com grade de 1 m |
| `scripts/pecas/peca.gd` | `Peca`: peça base (id, material, massa, `dados`, `carregar`, destaque) |
| `scripts/pecas/peca_cilindro.gd` | `PecaCilindro`: cilindro com eixo em Z, raio, comprimento, contorno de destaque |
| `scripts/pecas/peca_eixo.gd` | `PecaEixo`: eixo (cilindro fino), tipo “eixo” |
| `scripts/pecas/peca_mancal.gd` | `PecaMancal`: bloco com furo de 25 mm em Z, tipo “mancal” |
| `scripts/pecas/peca_volante.gd` | `PecaVolante`: disco com risco vermelho, tipo “volante” |
| `scripts/pecas/lista_pecas.gd` | `ListaPecas`: ids únicos, adicionar, remover, `criar_por_tipo`, salvar e carregar |
| `scripts/nucleo/formato_projeto.gd` | `FormatoProjeto`: projeto em JSON; `ler` e `carregar` conferem tudo antes de trocar |
| `scripts/nucleo/projeto_arquivo.gd` | `ProjetoArquivo`: salva (via `.tmp`) e abre o projeto no disco |
| `scripts/nucleo/autosave.gd` | `Autosave`: grava em `user://autosave.json` a cada 2 min e ao fechar, só se mudou |
| `scripts/sim/relogio_sim.gd` | `RelogioSim`: passo fixo de 1/240 s, velocidades, aviso de NaN |
| `scripts/sim/inercia.gd` | `Inercia`: J (kg·m²) de disco, eixo, cilindro oco e disco por material; entrada ruim dá NaN |
| `teste/rodar.gd`, `teste/checar.sh` | Executor de testes e atalho (`bash engrenagens/teste/checar.sh`) |
| `teste/checks/check_*.gd` | Um check sem janela por assunto |
| `teste/integracao_*.gd` | Testes com janela virtual, fora do `checar.sh` (`docs/regras/testes.md`, item 6b) |
| `teste/foto.gd` | Tira foto PNG de uma cena para `teste/saida/` |

## Como alterar
1. Ler este mapa e abrir só os arquivos ligados à mudança.
2. Ao criar ou mover um arquivo, acrescentar uma linha aqui (uma linha só, sem detalhes; máximo 6 KB no total).
3. Teste de integração: arquivo novo por parte.
