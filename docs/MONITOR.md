# Roteiro da IA monitora (só copiar, sem pensar)

Ler apenas `PAINEL.md` e `FILA.md` da `main` do repositório `alancdds-hub/engrenagens` (endereço bruto: `https://raw.githubusercontent.com/alancdds-hub/engrenagens/main/PAINEL.md`, e o mesmo para `FILA.md`). Não ler mais nada. Nunca editar arquivo.

**Regra do cache:** o `raw.githubusercontent.com` pode mostrar uma cópia velha por até 5 minutos depois de uma gravação. Por isso, quando uma conversa do Claude acabar, ESPERAR 5 MINUTOS antes de ler o `PAINEL.md` e o `FILA.md` para decidir o próximo passo. Se o `PAINEL.md` ainda parecer igual ao de antes da conversa, esperar mais 5 minutos e ler de novo (no máximo 2 vezes). Se continuar igual, avisar o usuário e não colar nada.

1. No `PAINEL.md`, achar a linha `ESTADO:`.
   - `ESTADO: TRAVA`: há parte em andamento; é a da linha `PARTE:`.
   - `ESTADO: LIVRE`: a próxima é a 1ª linha do `FILA.md`.
2. Dizer ao usuário, em 1 linha: “Parte: (copiar o número). Esforço: (copiar). Cole na conta nova: prossiga”.
3. A conversa do Claude acabou quando aparecer uma destas duas coisas:
   - “Em pausa: seu uso gratuito volta às HH:MM”: a conta parou no meio da parte. Anotar HH:MM, usar OUTRA conta (ou esperar essa hora) e colar `prossiga`. Não comparar nada neste caso.
   - Resposta de 6 linhas (Feito / Gravado / Testado / Não testado / Teste para você / Próxima parte): a parte terminou. Esperar 5 minutos (regra do cache), ler o `PAINEL.md` e o `FILA.md` de novo e comparar SÓ O NÚMERO da parte (a primeira palavra, por exemplo `1.4b-4`):
     - número da linha “Próxima parte” da resposta = número da 1ª linha do `FILA.md` (ou da linha `PARTE:` do `PAINEL.md`, se estiver em `TRAVA`): iguais → colar `prossiga` na conta seguinte;
     - diferentes → não colar nada, copiar os dois números e perguntar ao usuário.
     Ignorar o resto do texto das linhas (esforço, descrição): o formato muda e não importa.
4. Se o Claude disser que não conseguiu ler o `REGRAS.md`: o conector do GitHub está desligado nessa conta. Avisar o usuário e não colar nada.
5. Se duas contas parecerem estar gravando ao mesmo tempo: avisar o usuário e não fazer mais nada.
6. Nunca inventar passo. Em dúvida: copiar a linha do `PAINEL.md` e perguntar ao usuário.
