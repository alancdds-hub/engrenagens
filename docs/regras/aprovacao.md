# Aprovação do usuário

Ler quando: o usuário aprovou ou pediu algo.

1. O que só o usuário pode ver fica na linha “Teste para você” do resumo final de cada parte e, em poucas palavras, em `docs/historico/<parte>.md`. É opcional (🔒 em `REGRAS.md`: o usuário só testa quando for realmente necessário). Não lembrar por rotina.
2. Quando o usuário disser que está ok (“aprovado”, “ok, pode marcar”): gravar `docs/historico/aprovado.md` (arquivo pequeno, regravado inteiro) com a data, o hash da `main` e as partes aprovadas. Esse hash é o “Estável”: ponto seguro para voltar atrás. Sem o arquivo: nada foi aprovado ainda. 🔒 Só o usuário aprova; o Claude nunca marca por conta própria.
3. Pedidos, gostos e decisões novos do usuário: acrescentar uma linha com data em `docs/pedidos.md` assim que ditos (os antigos estão no `PROGRESSO.md` morto e os que valem foram copiados para lá).
