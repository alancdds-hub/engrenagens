# Testes

Ler quando: for rodar ou criar testes, ou antes de gravar.

Estado: o executor existe desde a parte 0.2 (`engrenagens/teste/`). Atalho que faz tudo (importar, checar cada script, rodar os checks): `bash engrenagens/teste/checar.sh` (usa `GODOT` ou o caminho do item 2 abaixo). Check novo = arquivo `engrenagens/teste/checks/check_<assunto>.gd` com `func rodar() -> Array` (lista vazia = passou), e o executor o acha sozinho.

## Níveis
1. **Estático:** todos os scripts carregam sem erro de sintaxe ou de tipo (`--check-only`).
2. **Sem janela (Godot headless):** testes de física e de dados, sem placa de vídeo. É o que mais vale.
3. **Imagem:** funciona neste ambiente (Xvfb + Mesa por software, verificado). Mudança visual: tirar imagem e olhar com `view`. É render de software: não serve para medir desempenho nem a sensação de uso.
4. **No computador do usuário:** fluidez, beleza, sensação de uso.

## Comandos verificados (19/12/2026, Godot 4.8-stable, ambiente de trabalho Ubuntu 24)
O ambiente de trabalho zera a cada conversa: baixar o Godot de novo (67 MB, leva segundos), fora do repositório. **Sempre com `timeout`**: sem ele, um erro de script pode deixar o Godot rodando para sempre.
1. Baixar: `mkdir -p /home/claude/godot && cd /home/claude/godot && curl -sS -L -m 250 -o godot.zip https://github.com/godotengine/godot-builds/releases/download/4.8-stable/Godot_v4.8-stable_linux.x86_64.zip && unzip -q godot.zip && chmod +x Godot_v4.8-stable_linux.x86_64`. Se a rede negar, avisar o usuário: ele precisa liberar `github.com`, `api.github.com` e `release-assets.githubusercontent.com` nas configurações de rede.
2. Atalho: `G=/home/claude/godot/Godot_v4.8-stable_linux.x86_64`.
3. **Sempre primeiro**, e de novo depois de criar, renomear ou apagar arquivos com `class_name`: `timeout 120 $G --headless --path engrenagens --import`. Sem isso o `class_name` não é achado e os scripts não carregam.
4. Checar um script (um por vez, em laço para todos): `timeout 60 $G --headless --path engrenagens --check-only --script res://scripts/x.gd`. Sai com código 1 em erro de sintaxe ou de tipo.
5. Rodar todos os testes: `timeout 60 $G --headless --path engrenagens --script res://teste/rodar.gd` (ou `bash engrenagens/teste/checar.sh`, que também importa e checa cada script). Imprime `ok` ou `FALHA` por check e `TOTAL`; sai com 0 ou 1. Check com erro de script conta como falha, sem travar. Depois de criar um check ou `class_name` novo, o `.gd.uid` gerado pelo import vai junto para o Git.
6. Imagem: `timeout 90 xvfb-run -a -s "-screen 0 800x600x24" $G --path engrenagens --rendering-driver opengl3 --resolution 800x600 --script res://teste/foto.gd -- res://cenas/principal.tscn foto.png`. Os dois argumentos depois de `--` são opcionais (cena e nome do arquivo). Leva uns 2 s. A foto vai para `engrenagens/teste/saida/` (ignorada pelo Git; o script cria a pasta); olhar com `view`.
6b. Integração com janela virtual (desde a 1.3a; fora do `checar.sh`, que só confere a sintaxe dela): `timeout 120 xvfb-run -a -s "-screen 0 800x600x24" $G --path engrenagens --rendering-driver opengl3 --resolution 800x600 --script res://teste/integracao_selecao.gd`. Roda a cena principal e faz tudo pelo caminho normal de entrada (`Input.parse_input_event`); imprime as falhas e sai com 0 ou 1; as fotos `sel_*.png` vão para `engrenagens/teste/saida/`. Rodar (depois do `--import`) sempre que a parte mexer em `principal.gd`, na câmera ou na seleção.
7. Ignorar os avisos `ALSA lib ...` (sem placa de som, o Godot usa áudio de mentira).
8. Se o ambiente for diferente do verificado (outra conta, outra versão), repetir 1 a 6 e corrigir esta lista.

## O que todo teste de física confere
- Resposta conhecida de caderno, tolerância 0,1% (ex.: engrenagens 20:40 dão metade da rpm e o dobro do torque, menos as perdas).
- Conservação de energia sem atrito (erro menor que 0,1% após 10 s simulados).
- Determinismo: a mesma montagem duas vezes dá resultado idêntico.
- Nenhum NaN ou infinito na simulação.

## No resumo final
Dizer o que foi e o que **não** foi testado: o Claude não vê o jogo na tela do usuário.

## Sem computador na conversa (modo cuidadoso)
Só mudanças pequenas, revisadas linha a linha; marcar “NÃO TESTADO” no `PROGRESSO.md` e em “A testar pelo usuário”; não mexer em visual; se a mudança for grande, só registrar em “Próximo passo exato”.
