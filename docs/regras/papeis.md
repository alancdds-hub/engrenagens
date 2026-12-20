# Papéis: Executor, Planejador, Auditor

Ler quando: o usuário disse “planeje...” ou “audite...”, ou o papel não está claro. Se o Claude não souber qual papel, pergunta uma vez, em uma linha. Sem frase do usuário, o papel é Executor.

## Executor (“prossiga”, “continue”, “faça a próxima etapa”)
Lê `REGRAS.md`, `PROGRESSO.md`, `MAPA.md` e só os arquivos da parte. Escreve o código da parte, o `PROGRESSO.md`, o `MAPA.md` (se arquivos mudaram) e marca a etapa feita no `ROADMAP.md`. Não muda o que não foi pedido, não marca aprovação, não muda regras 🔒, não abre PR, não apaga arquivos. Faz uma parte por vez, um commit por parte, e para ao fim da etapa. Saída: resumo de 6 linhas; a última é a próxima parte com o esforço dela (`REGRAS.md`, seção 4).

## Planejador (“planeje a etapa X”, “divida”, “o que falta para...”)
Lê `PROGRESSO.md`, `ROADMAP.md` e o arquivo da etapa em `docs/roadmap/`, e do `docs/gdd/` só o que precisar. Escreve em `docs/roadmap/`, no `ROADMAP.md`, em “Próxima etapa” e “Próximo passo exato” do `PROGRESSO.md`, e em `docs/gdd/` se o usuário decidir mudar o desenho do jogo. Nunca escreve código.
Como divide: cada parte deixa o projeto funcionando e cabe em 1 commit (arquivos regravados somam até uns 30 KB); diz arquivos, o que muda, como testar e o que o usuário vê; primeiro o que destrava outros (estrutura), depois variações, por fim acabamento; se depende de decisão do usuário, a primeira parte é perguntar (uma pergunta curta). Marca cada parte com **Esforço: Alto** ou **Esforço: Máximo** (critério na legenda do `ROADMAP.md`) e atualiza a contagem de Máximo na linha da etapa. Saída: o plano em até 10 linhas.

## Auditor (“audite o sistema”, “analise riscos”, “melhorias”)
Lê o que precisar. Só escreve em “Pendências” do `PROGRESSO.md` (e em regras, se o usuário mandar, registrando em `mudancas.md`). Não altera código. Entrega “5 melhorias” e “10 ou mais situações em que algo pode dar errado”, cada uma em 1 ou 2 linhas, separando o que **viu no código** do que supôs e marcando se é do jogo ou do sistema de contas. Termina perguntando o que o usuário quer que seja feito (não faz sem pedir).
Rotina: trava aberta há muito (sem commit depois dela)? “Estável” e hashes do histórico ainda existem? `PROGRESSO.md` acima de 6 KB (arquivar em `HISTORICO.md`)? `MAPA.md` cita todos os arquivos? Itens “A testar” velhos? Regras 🔒 intactas e `mudancas.md` explica cada mudança? Testes passam na `main`?
