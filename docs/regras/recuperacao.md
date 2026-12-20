# Recuperação e voltar atrás

Ler quando: `PAINEL.md` mostra `ESTADO: TRAVA`, ou o usuário pediu para voltar atrás.

## Recuperação (trava aberta)
1. A trava mostra a **base** (hash), os **arquivos** da parte, o `ULTIMO_COMMIT_DA_PARTE` e o `SO_DOCUMENTO_DEPOIS_DA_TRAVA` (commits que só mexeram em documentos depois da trava, feitos por quem cuida do sistema: não são de outra conversa gravando).
2. Primeiro ver se a `main` ainda anda: comparar o hash da `main` que você pegou no começo da conversa (`REGRAS.md`, 1.1) com o de agora (`get_commit`, sha `main`, detail `none`), logo antes de gravar a trava. Se mudou e o commit novo NÃO está em `SO_DOCUMENTO_DEPOIS_DA_TRAVA`, outra conversa está gravando: avisar o usuário em 2 linhas e NÃO gravar. Se não mudou, seguir. Depois, `list_commits` na `main` desde a base; os commits da lista de documentos não precisam de `get_commit`.
3. Nenhum commit da parte depois da trava: recomeçar a parte do zero.
4. Há commits da parte (fora os só de documento): `get_commit` (detail `stats`) de cada um mostra os arquivos. Se o estado está **consistente** (o jogo abriria; falta só o resto da parte), rodar `checar.sh` e terminar o que falta. Se está **inconsistente** (arquivos que dependem uns dos outros, só alguns trocados), reverter esses arquivos ao estado da base e refazer a parte.
5. **Arquivo que não existia na base** não pode ser apagado (regra de `gravar.md`): regravá-lo com uma única linha de comentário (`# removido`; em `.gd`, sem `class_name`) e anotar em “Avisos” do `PAINEL.md`.
6. Contar ao usuário em 2 linhas o que achou e o que fez.
7. Hash da base não existe mais (histórico reescrito): avisar o usuário.

## Voltar atrás
1. Escolher o hash: o commit anterior a uma parte (cada `docs/historico/<parte>.md` lista os commits) ou o pedido pelo usuário.
2. Para cada arquivo alterado desde então: `get_file_contents` com `sha` = hash.
3. Regravar todos num único commit `reverte <parte>`. Arquivos criados depois do hash: item 5 acima.
4. Anotar em `docs/historico/` e em `PAINEL.md`, se foi pedido do usuário.
