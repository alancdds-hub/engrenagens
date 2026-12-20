# Testes

Ler quando: for rodar ou criar testes, ou antes de gravar.

Executor desde a 0.2 (`engrenagens/teste/`). Atalho que faz tudo (importar, checar cada script, rodar os checks): `bash engrenagens/teste/checar.sh`. Check novo = arquivo `engrenagens/teste/checks/check_<assunto>.gd` com `func rodar() -> Array` (lista vazia = passou); o executor o acha sozinho.

## Teste econômico (padrão desde 20/12/2026)
A bateria pesada (dezenas de erros plantados, muitas fotos) estourava a conta grátis. Agora, nas partes de Esforço Alto:
- 1 check com os casos de caderno da parte (respostas conhecidas, entradas inválidas, limites).
- De 5 a 8 erros plantados de propósito, só nos pontos críticos da parte; detectar e desfazer.
- No máximo 2 fotos, olhadas com `view`.
- Teste de integração (janela virtual) só se a parte mexeu em `principal.gd` ou ligou algo na cena; sempre um arquivo novo `integracao_<assunto>.gd`, sem ampliar os antigos; rodar as integrações antigas só para ver que continuam ok.
- Não reler arquivo gravado (ver `gravar.md`).
Bateria completa (muitos erros plantados, várias fotos) só nas partes de Esforço Máximo.

## Níveis
1. **Estático:** todos os scripts carregam sem erro (`--check-only`).
2. **Sem janela (Godot headless):** testes de física e de dados. É o que mais vale.
3. **Imagem:** Xvfb + Mesa por software. Mudança visual: tirar imagem e olhar com `view`. Não serve para medir desempenho nem sensação de uso.
4. **No computador do usuário:** fluidez, beleza, sensação de uso.

## Comandos verificados (Godot 4.8-stable, ambiente de trabalho Ubuntu 24)
O ambiente zera a cada conversa: baixar o Godot de novo (67 MB, segundos), fora do repositório. **Sempre com `timeout`.**
1. Baixar: `mkdir -p /home/claude/godot && cd /home/claude/godot && curl -sS -L -m 250 -o godot.zip https://github.com/godotengine/godot-builds/releases/download/4.8-stable/Godot_v4.8-stable_linux.x86_64.zip && unzip -q godot.zip && chmod +x Godot_v4.8-stable_linux.x86_64`. Se a rede negar, avisar: o usuário libera `github.com`, `api.github.com` e `release-assets.githubusercontent.com` nas configurações de rede. Antes de desistir por falta de rede, tentar mesmo assim: já houve conversa que desistiu sem precisar.
2. Atalho: `G=/home/claude/godot/Godot_v4.8-stable_linux.x86_64`.
3. **Sempre primeiro**, e de novo depois de criar, renomear ou apagar arquivos com `class_name`: `timeout 120 $G --headless --path engrenagens --import`.
4. Checar um script: `timeout 60 $G --headless --path engrenagens --check-only --script res://scripts/x.gd`.
5. Todos os testes: `timeout 60 $G --headless --path engrenagens --script res://teste/rodar.gd` (ou `bash engrenagens/teste/checar.sh`). Imprime `ok` ou `FALHA` por check; sai com 0 ou 1. Depois de criar um check ou `class_name` novo, o `.gd.uid` gerado vai junto para o Git.
6. Imagem: `timeout 90 xvfb-run -a -s "-screen 0 800x600x24" $G --path engrenagens --rendering-driver opengl3 --resolution 800x600 --script res://teste/foto.gd -- res://cenas/principal.tscn foto.png`. A foto vai para `engrenagens/teste/saida/` (ignorada pelo Git).
6b. Integração com janela virtual (fora do `checar.sh`): `timeout 120 xvfb-run -a -s "-screen 0 800x600x24" $G --path engrenagens --rendering-driver opengl3 --resolution 800x600 --script res://teste/integracao_selecao.gd` (trocar o script por `integracao_arrasto.gd` ou pelo da parte). Roda a cena principal pelo caminho normal de entrada (`Input.parse_input_event`); sai com 0 ou 1. Rodar sempre que a parte mexer em `principal.gd`, na câmera, na seleção ou no manipulador.
7. Ignorar os avisos `ALSA lib ...`.
8. Se o ambiente for diferente do verificado, repetir 1 a 6 e corrigir esta lista.

## O que todo teste de física confere
- Resposta conhecida de caderno, tolerância 0,1%.
- Conservação de energia sem atrito (erro menor que 0,1% após 10 s simulados).
- Determinismo: a mesma montagem duas vezes dá resultado idêntico.
- Nenhum NaN ou infinito na simulação.

## No resumo final
Dizer o que foi e o que **não** foi testado: o Claude não vê o jogo na tela do usuário.

## Sem computador na conversa (modo cuidadoso)
Só mudanças pequenas, revisadas linha a linha; marcar “NÃO TESTADO” no `PAINEL.md`; não mexer em visual; se a mudança for grande, só registrar em “Próximo passo exato”.
