# Etapa 0: projeto Godot e testes

Objetivo: um projeto Godot que abre e roda, com cena 3D navegável, relógio de simulação e testes automáticos. O usuário vê: piso com grade, câmera que gira, relógio e botões de play e pausa.
Ler antes: `docs/regras/codigo.md` e `docs/regras/testes.md`.

- 0.1 projeto Godot 4 em `engrenagens/` (`project.godot`, cena principal montada por código, renderizador Compatibility, idioma pt_BR). No ambiente de trabalho: baixar o Godot (GitHub, godotengine/godot-builds), fixar a versão no `MAPA.md` e confirmar que roda com `--headless`; registrar os comandos reais em `docs/regras/testes.md`. Se não baixar, registrar e seguir em modo cuidadoso.
- 0.2 testes: `engrenagens/teste/rodar.gd` (executor de `teste/checks/*.gd`: imprime ok ou FALHA e sai com código 1 se falhar), check estático (todos os scripts carregam sem erro), tentativa de imagem por render de software
- 0.3 `scripts/nucleo/unidades.gd`: conversões, formato pt-BR (1.234,5), leitura de “1,5 kg”; testes
- 0.4 cena base: câmera orbital (órbita, deslocar, zoom, enquadrar), piso com grade de 1 m, luz, escala visível; vistas ortográficas (frente, lado, topo)
- 0.5 laço de simulação em passo fixo (sub-passos de 1/240 s dentro de `_physics_process`), separado do desenho; play, pausa, câmera lenta; relógio na tela; proteção contra NaN que pausa e avisa na tela
