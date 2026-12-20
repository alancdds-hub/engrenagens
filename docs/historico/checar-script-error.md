# Correção: checar.sh não acusava SCRIPT ERROR (20/12/2026)

- Problema: `rodar.gd` imprime "ok" quando um check chama método inexistente (o Godot devolve lista vazia ao abortar `rodar()`), então `checar.sh` dava "TUDO OK" com `SCRIPT ERROR` na saída.
- Correção: `engrenagens/teste/checar.sh` lê a saída dos checks e falha se tiver `SCRIPT ERROR` ou `Parse Error`. `rodar.gd` não mudou.
- Arquivos: `engrenagens/teste/checar.sh`, `PAINEL.md`, este arquivo.
- Testado: `checar.sh` com Godot de mentira (saída limpa dá TUDO OK e código 0; com SCRIPT ERROR dá HOUVE FALHAS e código 1).
- Não testado: com o Godot de verdade e um método inexistente plantado num check.
