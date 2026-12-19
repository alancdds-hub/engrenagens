# Engrenagens: mapa do projeto

Projeto Godot 4.8-stable (versão padrão, não a .NET; verificada em 19/12/2026, confirmada na parte 0.1). Para abrir: instalar o Godot 4.8 (grátis), abrir `engrenagens/project.godot` e apertar F5.

Hoje o projeto abre uma cena 3D mínima (uma caixa laranja e um texto), tem o executor de testes (`teste/`, parte 0.2) e as conversões de unidades (`scripts/nucleo/unidades.gd`, parte 0.3, ainda sem uso na tela). Ainda não há física nem peças.

| Arquivo ou pasta | O que tem | Tamanho |
|---|---|---|
| `project.godot` | Configuração: nome, cena principal, renderizador Compatibility, Jolt, idioma pt_BR | 21 linhas |
| `cenas/principal.tscn` | Cena principal mínima (nó raiz e o script) | 6 linhas |
| `scripts/principal.gd` | Monta câmera, luz, caixa de teste e texto; será trocado nas partes 0.4 e 0.5 | 28 linhas |
| `scripts/principal.gd.uid` | Identificador que o Godot gera para o script (vai para o Git; não editar) | 1 linha |
| `scripts/nucleo/unidades.gd` | `class_name Unidades`: conversões para e do SI (`para_si`, `de_si`), formato pt-BR (`formatar_numero`, `formatar`), leitura de texto como “1,5 kg” (`ler`) e a tabela de unidades por grandeza (`TABELA`, `padrao`, `unidades_da`) | 314 linhas |
| `scripts/nucleo/unidades.gd.uid` | Identificador gerado pelo Godot (vai para o Git; não editar) | 1 linha |
| `teste/rodar.gd` | Executor: roda todo `teste/checks/*.gd` (`rodar()` devolve a lista de falhas), imprime ok/FALHA e sai com 0 ou 1 | 34 linhas |
| `teste/checks/check_exemplo.gd` | Check de exemplo (engrenagens 20:40: metade da rpm, dobro do torque) | 28 linhas |
| `teste/checks/check_unidades.gd` | Check da 0.3: constantes, tabela, conversões com respostas de caderno, ida e volta, formato pt-BR, leitura de texto válida e inválida | 262 linhas |
| `teste/foto.gd` | Tira foto PNG de uma cena em `teste/saida/` (precisa de janela virtual, ver `docs/regras/testes.md`) | 39 linhas |
| `teste/checar.sh` | Atalho: importar, `--check-only` em todos os scripts e rodar os checks | 26 linhas |
| `teste/*.gd.uid`, `teste/checks/*.gd.uid` | Identificadores gerados pelo Godot (vão para o Git; não editar) | 1 linha cada |

Plano de pastas (confirmado na 0.1; cada pasta nasce quando a parte pede; `scripts/nucleo/` nasceu na 0.3): `scripts/sim/` (física e dados, sem Node), `scripts/nucleo/` (unidades, projeto salvo, materiais), `scripts/pecas/`, `scripts/ui/`, `cenas/`, `teste/`.

## Como alterar
1. Ler este mapa e abrir só os arquivos ligados à mudança.
2. Cada `class_name` é único no projeto: procurar antes de criar. Em uso: `Unidades`.
3. Ao criar ou mover um arquivo, atualizar este mapa.
4. O Godot cria um `.gd.uid` ao lado de cada script novo (ao importar): gravar junto com o script.
