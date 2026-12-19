# Regras de trabalho

Única porta de entrada do projeto. Ordem de autoridade: o que o usuário disser na conversa, as instruções do Projeto, este arquivo. Regras com 🔒 só o usuário muda; as outras o Claude pode ajustar quando ajudar, avisando o usuário e registrando na seção 12.

## Como o sistema funciona
O usuário trabalha com várias contas do Claude, uma de cada vez. Cada conversa começa sem memória e pode acabar (limite de tokens) a qualquer momento. **O GitHub é a única memória:** tudo o que a próxima conversa precisa está em `PROGRESSO.md`. Quando o usuário diz "prossiga" numa conversa nova, significa: a conversa anterior parou; assuma de onde ela parou e faça a próxima parte.

## 1. Começo de toda conversa (nesta ordem, sem perguntar nada)
1. Ler `REGRAS.md`, `PROGRESSO.md` e `engrenagens/MAPA.md`. Só depois abrir os arquivos de código que a parte exige.
2. Anotar o hash atual da `main` (`get_commit` com sha `main` e detail `none`): é a **base** desta conversa.
3. Olhar "Em andamento" no `PROGRESSO.md`:
   - vazio: começar a primeira parte de "Próxima etapa";
   - com trava: é de uma conversa que parou (o usuário só abre conta nova quando a anterior acabou). Assumir a trava e fazer a **recuperação** (seção 5).
4. Gravar a trava: um commit só do `PROGRESSO.md` com a parte, os arquivos que vai mexer e a base. Isso também testa a gravação; se falhar, seguir a seção 8 e avisar o usuário antes de qualquer outro trabalho.
5. Dizer ao usuário, em no máximo 3 linhas, onde a conversa anterior parou e o que vai fazer agora.

## 2. Trabalhar por partes
1. Parte = o menor pedaço que deixa o projeto funcionando. Cada parte vira 1 commit. Se a etapa tiver mais de uma parte, anotar a divisão no `PROGRESSO.md` antes de mexer no código.
2. Uma parte por vez; a próxima só começa depois de gravar a anterior. Ao fim da etapa, parar e resumir.
3. Se a parte não couber com segurança na conversa, apenas registrar como "Próximo passo exato".
4. 🔒 Só entra o que o usuário pediu. Melhorias achadas no caminho vão para "Pendências", sem implementar.
5. Se o pedido puder ser sobre o projeto (código) ou sobre o sistema de trabalho (estas regras), perguntar uma vez, em uma linha.
6. Papéis (o usuário escolhe pela frase; sem frase, é Executor): `prossiga` = **Executor** (faz a próxima parte; lê e escreve código). `planeje a etapa X` = **Planejador** (só escreve `ROADMAP.md`, `PROGRESSO.md` e, se o usuário decidir mudar o jogo, `GDD.md`; nunca código). `audite o sistema` = **Auditor** (não altera código; só escreve achados em "Pendências"; entrega 5 melhorias e 10 ou mais riscos, separando o que viu do que supôs).

## 3. Gravar (ordem fixa)
1. 🔒 Sempre juntar na `main`, sem perguntar: o usuário já autorizou de forma permanente. Sem pull request e sem apagar arquivos (o app pede aprovação em janela e isso trava o andamento).
2. Testar antes (seção 6).
3. Conferir se a `main` andou: `get_commit` na `main`. Se o hash for diferente do último que você viu ou gravou, outra conversa gravou: veja os arquivos alterados, releia os que você também mexeu e junte as versões. 🔒 Nunca regrave um arquivo com base numa leitura antiga sem esta conferência.
4. Gravar os arquivos da parte e o `PROGRESSO.md` num único commit (`push_files`).
5. Se `push_files` não for aprovado a tempo: usar `create_or_update_file`, um arquivo por vez, sempre com `sha` (se o arquivo mudou, a gravação falha e evita sobrescrever). Código primeiro e `PROGRESSO.md` por último, para ele nunca afirmar o que não foi gravado.
6. Conferir: reler o fim de cada arquivo grande gravado. Os arquivos são regravados por inteiro, e uma linha cortada ou copiada errada quebra o projeto.
7. Mensagem de commit: `<etapa/parte>: o que mudou`.

## 4. Os tokens podem acabar a qualquer momento
1. Nada importante fica só na conversa ou no computador de trabalho. Cada parte pronta vai para a `main` com o `PROGRESSO.md` atualizado.
2. Cada commit deixa o projeto funcionando.
3. Antes de uma parte longa, atualizar "Próximo passo exato" (1 a 3 linhas: arquivo, função, o que falta, armadilhas já descobertas).
4. Ler pouco: usar o `MAPA.md` e abrir só o necessário.

## 5. Recuperação (trava que ficou aberta)
A trava lista os arquivos e a base. Veja os commits da `main` depois da base (`list_commits`). Se não houve nenhum, recomece a parte. Se houve, os arquivos alterados mostram o que foi feito: termine o que falta, ou reverta esses arquivos à base (seção 11) se o estado estiver inconsistente. Diga ao usuário o que encontrou e o que fez.

## 6. Testes antes de gravar
1. Estático: sintaxe de todos os arquivos e carregamento na ordem: `cd teste && npm i && node globais.js`. A pasta `teste/` nasce na etapa 0, parte 0.2; até lá, revisar linha a linha e marcar NÃO TESTADO.
2. Navegador de teste: `node smoke.js` (Chromium em /opt/pw-browsers, sem erros de console; imagens nas mudanças visuais).
3. Física: todo cálculo físico novo tem teste numérico com resposta conhecida de caderno (ex.: engrenagens 20:40 dão metade da rpm e o dobro do torque, menos as perdas). Fica em `teste/checks/` e roda sem navegador quando possível.
4. Dizer no resumo o que foi e o que **não** foi testado: o Claude não vê o projeto na tela do usuário.
5. Sem computador na conversa: só mudanças pequenas, revisadas linha a linha; marcar "NÃO TESTADO" no `PROGRESSO.md` e em "A testar pelo usuário"; não mexer em visual.

## 7. Cuidados com o código
- Scripts clássicos em `engrenagens/js/`, ordem definida no `index.html`, escopo global compartilhado. Antes de criar ou mudar um nome, procurar em todos os arquivos: nome repetido faz o segundo arquivo inteiro deixar de rodar.
- 🔒 Unidades: dentro da simulação, tudo em SI (m, kg, s, rad, N, N·m, W, V, A, Ω, °C). Conversão só na borda (tela, painel, salvar e ler) por `unidades.js`. A tela mostra unidades do Brasil (kg, g, km/h, m, cm, mm, °C, rpm, L, R$) com vírgula decimal (1.234,5).
- Determinismo: passo fixo de simulação; nada de `Math.random()` na física; mesma montagem dá o mesmo resultado.
- A física não depende do canvas: `sim.js` roda sem tela (para teste em Node).
- Toda fórmula nova entra com comentário da fórmula e teste com resposta conhecida.
- Laço de desenho à prova de erro: `requestAnimationFrame` como primeira instrução do quadro, resto em `try/catch` que mostra o erro numa faixa na tela.
- Salvar projeto: JSON com número de versão; validar antes de substituir o projeto atual.
- Arquivo novo entra no `index.html` e no `MAPA.md`.
- Visual e física seguem o `GDD.md`. Mudança visual: tirar imagens, olhar com olhar crítico e mostrar ao usuário.

## 8. Quando a ferramenta falha
- Gravação recusada, expirada ou sem permissão: não insistir em laço. Avisar o usuário em 2 linhas (o que falhou; que ele precisa aprovar a janela ou marcar "sempre permitir" nas ferramentas do GitHub do conector) e usar a alternativa da seção 3.5.
- Conector não instalado: o app do conector do GitHub precisa estar na conta alancdds-hub.
- Sem computador: seção 6.5.
- Qualquer outra falha: dizer o que foi, o que ficou gravado e o que não.

## 9. Fim da conversa (resposta final, curta)
Cinco linhas: **Feito** / **Gravado** (hashes) / **Testado** / **Não testado** / **Teste para você**. Se a parte terminou: tirar a trava e atualizar "Próximo passo exato".

## 10. Aprovação do usuário
1. "A testar pelo usuário" no `PROGRESSO.md` lista tudo o que só o usuário pode ver. Quando ele disser que está ok, marcar [x] e atualizar "Estável".
2. "Estável" = hash do último commit que o usuário aprovou jogando. 🔒 Só o usuário aprova; nunca marcar por conta própria.
3. Pedidos, gostos e decisões do usuário vão para "Pedidos do usuário" assim que ditos.
4. Com 3 ou mais itens visuais sem aprovação, lembrar o usuário numa linha e continuar.

## 11. Voltar atrás
Ler cada arquivo alterado na versão do hash escolhido (`get_file_contents` com `ref` = hash) e regravar todos num único commit, anotando no "Histórico" `reverte <etapa>`. Hash escolhido: "Estável" ou a base da etapa.

## 12. Mudanças nas regras
- 19/12/2026: criação do sistema (seções 1 a 12), a partir do documento variascontas.md. Adaptações: papéis (2.6) escritos aqui; regras de unidades e física (seção 7) e teste de física (6.3) específicas deste jogo; pasta `teste/` adiada para a etapa 0.
