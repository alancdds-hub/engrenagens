# Cuidados com o código (Godot 4, GDScript)

Ler quando: for escrever ou mudar código.

1. **Organização** (dentro de `engrenagens/`): `scripts/sim/` física e dados, sem depender de Node (roda e testa sem tela); `scripts/nucleo/` unidades, projeto salvo, catálogo de materiais; `scripts/pecas/` as peças; `scripts/ui/` painel e HUD; `cenas/`; `teste/`.
2. **GDScript tipado:** declarar tipos (`var massa: float`, `func f(x: float) -> float`). Pega erro cedo e roda mais rápido.
3. **Nomes:** `class_name` é global e único: antes de criar um, procurar em todos os arquivos (nome repetido é erro). Arquivos em snake_case; um `class_name` por arquivo.
4. 🔒 **Unidades:** dentro da simulação tudo em SI (m, kg, s, rad, N, N·m, W, V, A, Ω, °C). Conversão só na borda (tela, painel, salvar e ler) por `unidades.gd`. A tela mostra unidades do Brasil (kg, g, km/h, m, cm, mm, °C, rpm, L, R$) com vírgula decimal (1.234,5).
5. **Determinismo:** passo fixo de simulação (sub-passos de 1/240 s); nada de `randf()` na física; mesma montagem dá o mesmo resultado.
6. **GDScript não tem try/catch:** validar entradas antes de usar, usar `assert` nos testes, e a simulação checa NaN e infinito a cada passo: se achar, pausa e mostra aviso na tela (nunca congelar nem travar calado).
7. **Cenas (.tscn) e recursos (.tres):** preferir montar nós por código. Não editar `.tscn` à mão além do mínimo (a cena principal); UIDs e formato quebram fácil. Sem arquivos externos (modelos, texturas): malhas e materiais são gerados por código.
8. **Física do motor (Jolt) só onde há movimento livre** (chassi, pesos, rodas no chão). Engrenagens, eixos, correias e correntes são resolvidos pela transmissão própria (ver `docs/gdd/engrenagens.md`), não por corpos rígidos.
9. **Toda fórmula nova:** comentário com a fórmula e teste com resposta conhecida.
10. **Salvar projeto:** JSON com número de versão; validar antes de substituir o projeto atual; peças por nome de tipo, nunca por índice.
11. **Arquivo novo** entra no `MAPA.md` com uma linha só. Antes de renomear ou mover, procurar o nome em todos os arquivos (inclusive `project.godot` e `.tscn`).
12. **Visual:** segue `docs/gdd/arte.md`. Mudança visual: tirar imagem, olhar com olhar crítico e, se só o usuário puder julgar, dizer em “Teste para você” no resumo final.
13. **Escopo:** o que o usuário não pediu vai para “Avisos” do `PAINEL.md` (1 linha), sem implementar.
