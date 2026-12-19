# Aprovação do usuário

Ler quando: o usuário aprovou ou pediu algo, ou há itens em “A testar pelo usuário”.

1. “A testar pelo usuário” (no `PROGRESSO.md`) lista tudo o que só ele pode ver. Quando ele disser que está ok (“aprovado”, “ok, pode marcar”), marcar [x] e atualizar “Estável”.
2. “Estável” = hash do último commit que o usuário aprovou jogando; é o ponto seguro para voltar. Enquanto nada foi aprovado: “Nenhum aprovado ainda” + o último commit que passou nos testes. 🔒 Só o usuário aprova; o Claude nunca marca por conta própria.
3. Pedidos, gostos e decisões do usuário vão para “Pedidos do usuário” assim que ditos, com data.
4. Com 3 ou mais itens visuais sem aprovação, lembrar o usuário numa linha (“tem 3 coisas esperando seu teste”) e continuar trabalhando.
