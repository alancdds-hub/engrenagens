# Engrenagens: roadmap (índice)

Cada etapa cabe em uma conversa; cada parte (N.x) é 1 commit e deixa o projeto funcionando. Os detalhes das partes ficam em `docs/roadmap/`: ler só o arquivo da etapa atual. Só se faz o que está em “Próxima etapa” do `PROGRESSO.md`.

## Esforço (marcado em cada parte)
Cada parte tem **Esforço: Alto** ou **Esforço: Máximo**: é o nível a escolher na conversa para aquela parte.
- **Alto** (padrão): estrutura, interface, geometria, gravação, testes de rotina. Os testes automáticos e as imagens pegam os erros.
- **Máximo**: numérica e física em que um erro silencioso estraga as etapas seguintes (integradores, grafo de transmissão e inércia refletida, atrito seco, restrições de corda, solver elétrico, acoplamento entre domínios) e decisões de estrutura que tudo depois usa (desfazer e refazer).
- Se uma parte marcada Alto falhar nos testes duas vezes, subir para Máximo só nela e voltar ao Alto na seguinte.
- Fases B a E: marcas provisórias; o Planejador confere ao detalhar cada etapa.
- O resumo final de cada conversa termina com o esforço da próxima parte (`REGRAS.md`, seção 4).

## Feito
- Sistema de trabalho, GDD e roadmap, já para Godot 4 em 3D (19/12/2026). Nenhum código.
- Etapa 0 (partes 0.1 a 0.5): projeto Godot, executor de testes, unidades, câmera e grade, relógio de simulação (19/12/2026).
- Esforço Alto ou Máximo marcado em cada parte (19/12/2026).

## Em andamento
- Nada.

## Etapas (113 partes; Máximo = partes marcadas com esforço Máximo)
Fase A: engrenagens (mecânica pura, eixos paralelos)
- [x] 0 Projeto Godot e testes (5 partes): `docs/roadmap/etapa-00.md`
- [ ] 1 Peças e painel de propriedades (8 partes; Máximo: 1.7): `etapa-01.md`
- [ ] 2 Eixos, volantes e motor (7 partes; Máximo: 2.3): `etapa-02.md`
- [ ] 3 Engrenagens retas, núcleo consistente (9 partes; Máximo: 3.4, 3.5): `etapa-03.md`
- [ ] 4 Mais tipos de engrenagem (6 partes; Máximo: 4.4, 4.5): `etapa-04.md`
- [ ] 5 Correias e correntes (6 partes; Máximo: 5.5): `etapa-05.md`
- [ ] 6 Realismo mecânico (5 partes; Máximo: 6.1, 6.2): `etapa-06.md`

Fase B: corpos, pesos e gravidade, etapas 7 a 10 (21 partes; Máximo: 7.4, 8.3, 8.5, 9.3): `docs/roadmap/fase-b.md`
Fase C: água, etapas 11 a 13 (12 partes; Máximo: 11.2, 13.4): `docs/roadmap/fase-c.md`
Fase D: eletricidade, etapas 14 a 18 (21 partes; Máximo: 14.3, 15.3, 16.2, 17.2, 17.3): `docs/roadmap/fase-d.md`
Fase E: projetos, etapas 19 a 22 (13 partes; Máximo: 22.1): `docs/roadmap/fase-e.md`

Quando uma etapa das fases B a E chegar, o Planejador a separa em `etapa-NN.md` e ajusta este índice.

## Depois (ideias, sem ordem)
Engrenagens cônicas e helicoidais (eixos fora do paralelo); vento; exportar para impressão 3D; desafios com objetivo; água com partículas realistas.
