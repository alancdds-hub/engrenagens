# Engrenagens: mapa do projeto

Godot 4.8-stable (não .NET), 3D, GDScript. Abrir `project.godot`, F5.

Hoje: editor 3D; o motor gira eixo ou volante.

Caminhos em `engrenagens/`. `class_name` é único. O `.gd.uid` novo vai junto (não editar).

| Arquivo | O que é |
|---|---|
| `project.godot`, `cenas/principal.tscn` | Configuração e cena |
| `scripts/principal.gd` | Cena, peças, ferramentas, textos e entrada |
| `scripts/principal_historico.gd` | Estende `principal.gd`: histórico; Ctrl+Z e Ctrl+Y |
| `scripts/principal_projeto.gd` | Idem: Salvar, Abrir, Exportar, Importar |
| `scripts/principal_autosave.gd` | Idem: autosave e recuperar |
| `scripts/principal_adicionar.gd` | Idem: “Adicionar” |
| `scripts/principal_encaixe.gd` | Idem: encaixes |
| `scripts/principal_inercia.gd` | Idem: massa e J |
| `scripts/principal_simulacao.gd` | Script da cena. Idem: giro e medidores |
| `scripts/ui/painel_propriedades.gd` | `PainelPropriedades` |
| `scripts/ui/botoes_edicao.gd` | `BotoesEdicao`: Copiar, Colar, Excluir |
| `scripts/ui/botoes_historico.gd` | `BotoesHistorico`: Desfazer e Refazer |
| `scripts/ui/botoes_projeto.gd` | `BotoesProjeto`: Salvar e Abrir |
| `scripts/ui/botoes_arquivo.gd` | `BotoesArquivo`: Exportar e Importar |
| `scripts/ui/troca_arquivo.gd` | `TrocaArquivo`: diálogo de arquivos; navegador |
| `scripts/ui/botoes_adicionar.gd` | `BotoesAdicionar`: linha “Adicionar:” |
| `scripts/ui/campo_unidade.gd` | `CampoUnidade`: número com unidade |
| `scripts/ui/campo_texto.gd` | `CampoTexto`: texto (nome da peça) |
| `scripts/ui/campos_posicao.gd` | `CamposPosicao`: X, Y, Z, giro e passos |
| `scripts/ui/campos_material.gd` | `CamposMaterial`: material, volume, massa |
| `scripts/ui/campos_cilindro.gd` | `CamposCilindro`: raio, comprimento |
| `scripts/ui/campos_inercia.gd` | `CamposInercia`: massa, J e J do conjunto |
| `scripts/ui/campos_carga.gd` | `CamposCarga`: carga e freio |
| `scripts/ui/campos_mancal.gd` | `CamposMancal`: atrito do mancal |
| `scripts/ui/campos_motor.gd` | `CamposMotor`: caixa “Motor ligado” |
| `scripts/ui/campos_medicao.gd` | `CamposMedicao`: fixar medidores |
| `scripts/nucleo/medicao.gd` | `Medicao`: peça medida |
| `scripts/ui/tacometro.gd` | `Tacometro`: rpm da peça selecionada |
| `scripts/ui/torquimetro.gd` | `Torquimetro`: N·m, W e cv |
| `scripts/ui/grafico_tempo.gd` | `GraficoTempo`: rpm nos últimos 10 s |
| `scripts/nucleo/unidades.gd` | `Unidades`: SI e pt-BR, lê “1,5 kg” |
| `scripts/nucleo/materiais.gd` | `Materiais`: 12 materiais |
| `scripts/nucleo/selecao.gd` | `Selecao`: peça selecionada, escolha por raio, sinal `mudou` |
| `scripts/nucleo/area_transferencia.gd` | `AreaTransferencia`: copiar e colar (+10 cm em X) |
| `scripts/nucleo/comando.gd` | `Comando`: um passo que dá para desfazer |
| `scripts/nucleo/historico_comandos.gd` | `HistoricoComandos`: desfazer e refazer (máx. 100) |
| `scripts/nucleo/ligacao_historico.gd` | `LigacaoHistorico`: painel e gestos |
| `scripts/nucleo/comando_criar_peca.gd` | `ComandoCriarPeca`: criar peça |
| `scripts/nucleo/comando_excluir_peca.gd` | `ComandoExcluirPeca`: excluir peça |
| `scripts/nucleo/comando_mudar_propriedade.gd` | `ComandoMudarPropriedade` |
| `scripts/nucleo/ligacao_pecas.gd` | `LigacaoPecas`: `Peca.preso_a`; recusa ciclo |
| `scripts/nucleo/comando_ligar_peca.gd` | `ComandoLigarPeca`: prender ou soltar |
| `scripts/nucleo/encaixe_mancal.gd` | `EncaixeMancal`: quando o eixo encaixa no mancal e solta |
| `scripts/nucleo/encaixe_volante.gd` | `EncaixeVolante`: volante no eixo e J do conjunto |
| `scripts/nucleo/encaixe_motor.gd` | `EncaixeMotor`: saída do motor |
| `scripts/nucleo/sim_rotacao.gd` | `SimRotacao`: motor, cargas e giro |
| `scripts/nucleo/setas_torque.gd` | `SetasTorque`: setas |
| `scripts/sim/torques_giro.gd` | `TorquesGiro` |
| `scripts/nucleo/comando_mover_eixo.gd` | `ComandoMoverEixo`: o eixo leva os volantes |
| `scripts/nucleo/comando_grupo.gd` | `ComandoGrupo`: vários comandos num passo (`HistoricoComandos.anexar`) |
| `scripts/nucleo/manipulacao.gd` | `Manipulacao`: contas de mover e girar |
| `scripts/nucleo/manipulador.gd` | `Manipulador`: setas dos eixos e anel de giro |
| `scripts/nucleo/giro_em_z.gd` | `GiroEmZ`: ângulo do mouse em torno de Z, estado do giro |
| `scripts/nucleo/camera_orbital.gd` | `CameraOrbital`: órbita, deslocar, zoom, F, vistas 1, 3, 7 |
| `scripts/nucleo/piso_grade.gd` | `PisoGrade`: piso com grade de 1 m |
| `scripts/pecas/peca.gd` | `Peca`: peça base |
| `scripts/pecas/peca_cilindro.gd` | `PecaCilindro`: cilindro em Z |
| `scripts/pecas/peca_giratoria.gd` | `PecaGiratoria`: carga e freio |
| `scripts/pecas/peca_eixo.gd` | `PecaEixo`: tipo “eixo” |
| `scripts/pecas/peca_mancal.gd` | `PecaMancal`: tipo “mancal” |
| `scripts/pecas/peca_volante.gd` | `PecaVolante`: tipo “volante” |
| `scripts/pecas/peca_motor.gd` | `PecaMotor`: tipo “motor” |
| `scripts/pecas/lista_pecas.gd` | `ListaPecas`: a lista, salvar e carregar |
| `scripts/nucleo/formato_projeto.gd` | `FormatoProjeto`: projeto em JSON, conferido |
| `scripts/nucleo/projeto_arquivo.gd` | `ProjetoArquivo`: salva (via `.tmp`) e abre no disco |
| `scripts/nucleo/autosave.gd` | `Autosave`: a cada 2 min e ao fechar |
| `scripts/sim/relogio_sim.gd` | `RelogioSim`: passo de 1/240 s, aviso de NaN |
| `scripts/sim/inercia.gd` | `Inercia`: J (kg·m²); entrada ruim dá NaN |
| `scripts/sim/integrador_rotacional.gd` | `IntegradorRotacional`: passo α = τ/J, atrito viscoso b |
| `scripts/sim/curva_motor.gd` | `CurvaMotor`: τ = τmáx·(1 − ω/ω₀) |
| `scripts/sim/geometria_engrenagem.gd` | `GeometriaEngrenagem`: diâmetros e passo |
| `teste/rodar.gd`, `teste/checar.sh` | Executor e atalho dos testes |
| `teste/checks/check_*.gd` | Um check por assunto |
| `teste/integracao_*.gd` | Testes com janela, fora do `checar.sh` (`testes.md`, 6b) |
| `teste/foto.gd` | Tira foto PNG de uma cena para `teste/saida/` |

## Como alterar
1. Abrir só os arquivos ligados à mudança.
2. Arquivo novo ou movido: uma linha aqui (máximo 6 KB).
3. Teste de integração: arquivo novo por parte.
