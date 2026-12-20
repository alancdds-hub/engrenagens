# Roteiro da IA monitora (só copiar, sem pensar)

Ler apenas `PAINEL.md` e `FILA.md` da `main` do repositório `alancdds-hub/engrenagens` (endereço bruto: `https://raw.githubusercontent.com/alancdds-hub/engrenagens/main/PAINEL.md`, e o mesmo para `FILA.md`). Não ler mais nada. Nunca editar arquivo.

1. No `PAINEL.md`, achar a linha `ESTADO:`.
   - `ESTADO: TRAVA`: há parte em andamento; é a da linha `PARTE:`.
   - `ESTADO: LIVRE`: a próxima é a 1ª linha do `FILA.md`.
2. Dizer ao usuário, em 1 linha: “Parte: (copiar). Esforço: (copiar). Cole na conta nova: prossiga”.
3. A conversa do Claude acabou quando aparecer uma destas duas coisas:
   - “Em pausa: seu uso gratuito volta às HH:MM”: a conta parou no meio da parte. Anotar HH:MM, usar OUTRA conta (ou esperar essa hora) e colar `prossiga`.
   - Resposta de 6 linhas (Feito / Gravado / Testado / Não testado / Teste para você / Próxima parte): a parte terminou. Conferir se a linha “Próxima parte” é igual à 1ª linha do `FILA.md`; colar `prossiga` na conta seguinte.
4. Se o Claude disser que não conseguiu ler o `REGRAS.md`: o conector do GitHub está desligado nessa conta. Avisar o usuário e não colar nada.
5. Se duas contas parecerem estar gravando ao mesmo tempo: avisar o usuário e não fazer mais nada.
6. Nunca inventar passo. Em dúvida: copiar a linha do `PAINEL.md` e perguntar ao usuário.
