# Gravar e falhas de ferramenta

Ler quando: for gravar (todo commit) ou a gravação falhou.

## Ordem fixa
1. Testar antes (`testes.md`, teste econômico).
2. Conferir se a `main` andou: `get_commit` na `main` (detail `none`). Se o hash for diferente do último que você viu ou gravou, outra conversa gravou: veja os arquivos alterados (`get_commit` do novo hash), releia os que você também mexeu e junte as versões. 🔒 Nunca regrave um arquivo com base numa leitura antiga sem esta conferência.
3. Gravar os arquivos da parte, o `PAINEL.md`, a `FILA.md` e o `docs/historico/<parte>.md` num único commit (`push_files`). O `MAPA.md` só se criou ou moveu arquivo (acrescentar 1 linha).
4. Se `push_files` não for aprovado a tempo: `create_or_update_file`, um arquivo por vez, sempre com `sha`. Código primeiro e `PAINEL.md` por último, para ele nunca afirmar o que não foi gravado.
5. Conferir com `get_commit` (detail `stats`): os arquivos e o número de linhas têm que bater com o que foi enviado. NÃO reler os arquivos gravados (a ferramenta devolve o arquivo inteiro e isso pesa muito). Dúvida num arquivo: `git clone` no ambiente e `diff` com o local.
6. Mensagem de commit: `<parte>: o que mudou`.

## Peso de gravar
A ferramenta só grava o arquivo inteiro: cada arquivo regravado custa o tamanho dele em tokens escritos. Por isso: arquivos pequenos, teste de integração novo por parte em vez de ampliar o antigo, e `PAINEL.md` e `FILA.md` curtos.

## Nunca
- Abrir pull request ou apagar arquivos (o app pede aprovação em janela e isso trava o andamento).
- Regravar um arquivo sem ter lido a versão atual da `main` nesta conversa.
- Gravar com o jogo quebrado “para salvar o progresso”: se não passa nos testes, descreva em “Próximo passo exato” do `PAINEL.md` e não grave código.

## Quando a ferramenta falha
- Gravação recusada, expirada ou sem permissão: não insistir em laço. Avisar o usuário em 2 linhas (o que falhou; que ele precisa aprovar a janela ou marcar “sempre permitir” nas ferramentas do GitHub do conector) e usar a alternativa do item 4.
- Conector não instalado: o app do conector do GitHub precisa estar na conta alancdds-hub. Avisar na primeira linha.
- Qualquer outra falha: dizer o que foi, o que ficou gravado e o que não.
