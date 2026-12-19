# Testes

Ler quando: for rodar ou criar testes, ou antes de gravar.

Estado: a pasta `engrenagens/teste/` nasce na etapa 0 (partes 0.1 e 0.2). Até lá: revisar linha a linha e marcar NÃO TESTADO no `PROGRESSO.md`. Os comandos abaixo são o plano e devem ser **confirmados e corrigidos na parte 0.1** (o Godot muda opções entre versões).

## Níveis
1. **Estático:** todos os scripts carregam sem erro de sintaxe ou tipo (`--check-only`).
2. **Sem janela (Godot headless):** testes de física e de dados, sem placa de vídeo. É o que mais vale.
3. **Imagem:** tentar render por software (xvfb + GL por software) para tirar prints. Se não funcionar neste ambiente, mudanças visuais vão para “A testar pelo usuário”.
4. **No computador do usuário:** fluidez, beleza, sensação de uso.

## Plano de comandos (a confirmar na 0.1)
1. Obter o Godot no ambiente de trabalho: baixar do GitHub (releases de godotengine/godot-builds; a rede liberada inclui github.com), na versão fixada no `MAPA.md`.
2. Importar recursos: `godot --headless --path engrenagens --import`.
3. Checar um script: `godot --headless --path engrenagens --check-only --script res://scripts/...`.
4. Rodar todos os testes: `godot --headless --path engrenagens --script res://teste/rodar.gd`. O executor roda `teste/checks/*.gd` em ordem, imprime `ok` ou `FALHA` por item e sai com código 1 se algo falhar.

## O que todo teste de física confere
- Resposta conhecida de caderno, tolerância 0,1% (ex.: engrenagens 20:40 dão metade da rpm e o dobro do torque, menos as perdas).
- Conservação de energia sem atrito (erro menor que 0,1% após 10 s simulados).
- Determinismo: a mesma montagem duas vezes dá resultado idêntico.
- Nenhum NaN ou infinito na simulação.

## No resumo final
Dizer o que foi e o que **não** foi testado: o Claude não vê o jogo na tela do usuário.

## Sem computador na conversa (modo cuidadoso)
Só mudanças pequenas, revisadas linha a linha; marcar “NÃO TESTADO” no `PROGRESSO.md` e em “A testar pelo usuário”; não mexer em visual; se a mudança for grande, só registrar em “Próximo passo exato”.
