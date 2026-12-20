# Regras de trabalho (v2, 20/12/2026)

Única porta de entrada do projeto. Ordem de autoridade: o que o usuário disser na conversa, as instruções do Projeto, este arquivo. Regras com 🔒 só o usuário muda; as outras o Claude pode ajustar quando ajudar, avisando o usuário e registrando em `docs/regras/mudancas.md`.

🔒 **Economia de tokens:** toda conversa lê SÓ `REGRAS.md`, `PAINEL.md` e `engrenagens/MAPA.md` (juntos, hoje uns 11 KB e no máximo 16 KB). `PROGRESSO.md` está CONGELADO como arquivo morto (tem 54 KB): não ler e não gravar. Depois abre apenas os arquivos do índice no fim deste arquivo que a parte exige. Nunca ler a pasta `docs/` inteira, nem o GDD, nem o roadmap inteiros. Tamanhos máximos: `PAINEL.md` 4 KB, `FILA.md` 3 KB, `MAPA.md` 6 KB; se passar, encurtar antes de gravar. Não ampliar arquivos grandes (mais de 15 KB): criar arquivo novo.

🔒 **Testes do usuário:** o usuário só testa jogando quando for realmente necessário (sensação de uso, fluidez, visual que a imagem não mostra). O Claude testa tudo o que puder no ambiente de trabalho e não pede teste por rotina. O que vale testar fica em uma linha no resumo final, opcional.

🔒 **Uma parte por conversa**, na ordem da `FILA.md`. Autorização permanente do usuário: gravar e juntar direto na `main`, sem perguntar. Responder em português, curto e direto.

## Como o sistema funciona
O usuário trabalha com várias contas do Claude, uma de cada vez. Cada conversa começa sem memória e pode acabar (limite de tokens) a qualquer momento. **O GitHub é a única memória:** tudo o que a próxima conversa precisa está em `PAINEL.md` (estado) e `FILA.md` (ordem das partes). Quando o usuário diz “prossiga” numa conversa nova, significa: a conversa anterior parou; assuma de onde ela parou e faça a próxima parte. Se a mensagem trouxer também um “Problema da conversa anterior”, corrija só esse problema, como ela mandar, e não avance a fila (uma IA monitora pode mandar isso, ver `docs/MONITOR.md`).

## 1. Começo de toda conversa (nesta ordem, sem perguntar nada)
1. Pegar o hash da `main` (`get_commit` com sha `main` e detail `none`): é a **base** desta conversa.
2. Ler `REGRAS.md`, `PAINEL.md` e `engrenagens/MAPA.md` pelo hash (`sha`), não pelo nome da branch (a leitura pelo nome pode vir velha).
3. `ESTADO: LIVRE` no `PAINEL.md`: fazer a 1ª linha da `FILA.md`. `ESTADO: TRAVA`: é de uma conversa que parou (o usuário só abre conta nova quando a anterior acabou): seguir `docs/regras/recuperacao.md` (lá diz como ver se a `main` ainda anda; se andar, não assumir) e continuar a parte.
4. Gravar a trava: um commit só do `PAINEL.md` (ESTADO: TRAVA, parte, base, arquivos). É também o teste de gravação.
5. Dizer ao usuário, em no máximo 3 linhas, onde a conversa anterior parou e o que vai fazer agora.

## 2. Trabalhar por partes
1. Parte = o menor pedaço que deixa o projeto funcionando = 1 commit. Ler só a linha da parte no arquivo dela em `docs/roadmap/`.
2. Uma parte por vez. Ao fim da etapa, parar e resumir.
3. Se a parte não couber com segurança na conversa, só registrar em “Próximo passo exato” do `PAINEL.md` (1 a 5 linhas: arquivo, função, o que falta, armadilhas).
4. 🔒 Só entra o que o usuário pediu. Melhorias achadas no caminho vão para “Avisos” do `PAINEL.md` (1 linha cada), sem implementar.
5. Se o pedido puder ser sobre o jogo (código) ou sobre o sistema de trabalho (estas regras), perguntar uma vez, em uma linha.
6. Papéis: `prossiga` = Executor (padrão); `planeje a etapa X` = Planejador; `audite o sistema` = Auditor. Detalhes em `docs/regras/papeis.md`.

## 3. Gravar (resumo; detalhes em `docs/regras/gravar.md`)
1. 🔒 Sempre juntar na `main`, sem perguntar. Sem pull request e sem apagar arquivos.
2. Testar (teste econômico, `testes.md`), conferir se a `main` andou, gravar código + `PAINEL.md` + `FILA.md` num único commit.
3. Conferir a gravação com `get_commit` (detail `stats`: arquivos e linhas), NÃO relendo os arquivos inteiros.
4. 🔒 Se qualquer gravação falhar ou expirar, avisar o usuário em 2 linhas (o que falhou e o que ficou gravado). Nunca fingir que gravou.
5. Cada commit deixa o projeto funcionando; nada importante fica só na conversa.

## 4. Fim da conversa (resposta final, curta)
Antes: `PAINEL.md` com `ESTADO: LIVRE`, `PARTE:` = próxima da fila, trava tirada, “Onde parou” e “Próximo passo exato” da próxima parte; `FILA.md` sem a linha feita; um arquivo novo `docs/historico/<parte>.md` (5 linhas: data, commits, arquivos, o que foi testado, o que não foi). Não atualizar `ROADMAP.md` nem `docs/roadmap/` (só o Planejador).
Resposta com seis linhas: **Feito** / **Gravado** (hashes) / **Testado** / **Não testado** / **Teste para você** / **Próxima parte**. A última linha é sempre a próxima parte: número, nome e **Esforço: Alto** ou **Esforço: Máximo** (copiado da `FILA.md`; se for Máximo, o motivo em meia linha). Em “Teste para você”, escrever “nenhum” quando o teste não for realmente necessário.
**Palavra ERRO:** a IA monitora procura a palavra `ERRO:` (maiúsculas, com dois pontos) no resumo. Escrevê-la no começo da linha onde algo falhou, não foi gravado ou ficou sem testar por defeito, dizendo o que houve. Se nada falhou, NÃO usar essa palavra em lugar nenhum do resumo (nem citada).

## Índice: o que ler e quando (além dos 3 de sempre)
| Tarefa | Ler |
|---|---|
| Vai gravar, ou a gravação falhou | `docs/regras/gravar.md` |
| Trava aberta, ou “voltar atrás” | `docs/regras/recuperacao.md` |
| Vai rodar testes | `docs/regras/testes.md` |
| Vai escrever código | `docs/regras/codigo.md` |
| Usuário aprovou ou pediu algo | `docs/regras/aprovacao.md` |
| “planeje...” ou “audite...” | `docs/regras/papeis.md` |
| Mudar uma regra | `docs/regras/mudancas.md` |
| Detalhes da parte atual | a linha dela em `docs/roadmap/etapa-NN.md` (ou `fase-x.md`), ver `ROADMAP.md` |
| Física das engrenagens | `docs/gdd/engrenagens.md` |
| Unidades e formatos | `docs/gdd/unidades.md` |
| Peças, painel, controles, câmeras, materiais | `docs/gdd/jogo.md` |
| Visual | `docs/gdd/arte.md` |
| Padrão de qualidade e limites técnicos | `docs/gdd/qualidade-tecnico.md` |
| Passo a passo da IA monitora (o Claude não lê) | `docs/MONITOR.md` |
