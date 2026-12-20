# Regras de trabalho

Única porta de entrada do projeto. Ordem de autoridade: o que o usuário disser na conversa, as instruções do Projeto, este arquivo. Regras com 🔒 só o usuário muda; as outras o Claude pode ajustar quando ajudar, avisando o usuário e registrando em `docs/regras/mudancas.md`.

🔒 **Economia de tokens:** toda conversa lê só `REGRAS.md`, `PROGRESSO.md` e `engrenagens/MAPA.md` (cerca de 4 mil tokens). Depois abre apenas os arquivos do índice no fim deste arquivo que a parte exige. Nunca ler a pasta `docs/` inteira, nem o GDD ou o roadmap inteiros.

🔒 **Testes do usuário:** o usuário só testa jogando quando for realmente necessário (sensação de uso, fluidez, visual que a imagem não mostra). O Claude testa tudo o que puder no ambiente de trabalho e não pede teste por rotina. Itens “A testar” ficam anotados e opcionais; o usuário faz os ajustes finais se precisar.

## Como o sistema funciona
O usuário trabalha com várias contas do Claude, uma de cada vez. Cada conversa começa sem memória e pode acabar (limite de tokens) a qualquer momento. **O GitHub é a única memória:** tudo o que a próxima conversa precisa está em `PROGRESSO.md`. Quando o usuário diz “prossiga” numa conversa nova, significa: a conversa anterior parou; assuma de onde ela parou e faça a próxima parte.

## 1. Começo de toda conversa (nesta ordem, sem perguntar nada)
1. Ler `REGRAS.md`, `PROGRESSO.md` e `engrenagens/MAPA.md`.
2. Anotar o hash atual da `main` (`get_commit` com sha `main` e detail `none`): é a **base** desta conversa.
3. Olhar “Em andamento” no `PROGRESSO.md`: vazio = começar a primeira parte de “Próxima etapa”; com trava = é de uma conversa que parou (o usuário só abre conta nova quando a anterior acabou): assumir e seguir `docs/regras/recuperacao.md`.
4. Gravar a trava: um commit só do `PROGRESSO.md` com a parte, os arquivos que vai mexer e a base. É também o teste de gravação.
5. Dizer ao usuário, em no máximo 3 linhas, onde a conversa anterior parou e o que vai fazer agora.

## 2. Trabalhar por partes
1. Parte = o menor pedaço que deixa o projeto funcionando = 1 commit. Detalhes da etapa atual: o arquivo dela em `docs/roadmap/` (índice em `ROADMAP.md`).
2. Uma parte por vez; a próxima só começa depois de gravar a anterior. Ao fim da etapa, parar e resumir.
3. Se a parte não couber com segurança na conversa, só registrar em “Próximo passo exato” (1 a 3 linhas: arquivo, função, o que falta, armadilhas).
4. 🔒 Só entra o que o usuário pediu. Melhorias achadas no caminho vão para “Pendências”, sem implementar.
5. Se o pedido puder ser sobre o jogo (código) ou sobre o sistema de trabalho (estas regras), perguntar uma vez, em uma linha.
6. Papéis: `prossiga` = Executor (padrão); `planeje a etapa X` = Planejador; `audite o sistema` = Auditor. Detalhes em `docs/regras/papeis.md`.

## 3. Gravar (resumo; detalhes em `docs/regras/gravar.md`)
1. 🔒 Sempre juntar na `main`, sem perguntar: autorizado de forma permanente. Sem pull request e sem apagar arquivos.
2. Testar, conferir se a `main` andou, gravar código + `PROGRESSO.md` num único commit, reler o fim dos arquivos gravados.
3. 🔒 Se qualquer gravação falhar ou expirar, avisar o usuário em 2 linhas (o que falhou e o que ficou gravado). Nunca fingir que gravou.
4. Cada commit deixa o projeto funcionando; nada importante fica só na conversa.

## 4. Fim da conversa (resposta final, curta)
Seis linhas: **Feito** / **Gravado** (hashes) / **Testado** / **Não testado** / **Teste para você** / **Próxima parte**. A última linha é sempre a próxima parte: número, nome e **Esforço: Alto** ou **Esforço: Máximo**, copiado de `docs/roadmap/` (se for Máximo, o motivo em meia linha). Se a etapa acabou, é a primeira parte da etapa seguinte. Se a parte terminou: tirar a trava e atualizar “Próximo passo exato” (com o esforço). Em “Teste para você”, escrever “nenhum” quando o teste não for realmente necessário (ver 🔒 Testes do usuário).

## Índice: o que ler e quando (além dos 3 de sempre)
| Tarefa | Ler |
|---|---|
| Vai gravar, ou a gravação falhou | `docs/regras/gravar.md` |
| Trava aberta, ou “voltar atrás” | `docs/regras/recuperacao.md` |
| Vai rodar testes | `docs/regras/testes.md` |
| Vai escrever código | `docs/regras/codigo.md` |
| Usuário aprovou ou pediu algo; itens “A testar” | `docs/regras/aprovacao.md` |
| “planeje...” ou “audite...” | `docs/regras/papeis.md` |
| Mudar uma regra | `docs/regras/mudancas.md` |
| Detalhes da etapa atual | `docs/roadmap/etapa-NN.md` (ou `fase-x.md`), ver `ROADMAP.md` |
| Esforço (Alto ou Máximo) de uma parte | a linha da parte em `docs/roadmap/`; legenda no `ROADMAP.md` |
| Física das engrenagens | `docs/gdd/engrenagens.md` |
| Unidades e formatos | `docs/gdd/unidades.md` |
| Peças, painel, controles, câmeras, materiais | `docs/gdd/jogo.md` |
| Visual | `docs/gdd/arte.md` |
| Padrão de qualidade e limites técnicos | `docs/gdd/qualidade-tecnico.md` |
