# Engrenagens: roadmap (índice)

Cada etapa se faz em várias conversas; cada parte (N.x ou N.x-k) é 1 commit, cabe em 1 conversa e deixa o projeto funcionando. Os detalhes das partes ficam em `docs/roadmap/`: ler só o arquivo da etapa atual. Só se faz o que está na 1ª linha do `FILA.md` (o estado do momento está no `PAINEL.md`). Este índice só é atualizado pelo Planejador, não a cada parte: os números de partes feitas abaixo podem estar atrasados, e quem manda é o `FILA.md`.

## Tamanho de uma parte (redividido em 20/12/2026: a conta grátis não aguentava partes grandes)
- Uma parte: no máximo 1 arquivo novo de até uns 250 linhas com o check dele, ou 1 ligação na cena com o teste de integração. Sempre 1 commit.
- N.x-k é um pedaço de uma parte maior (N.x): fazer na ordem (k = 1, 2, 3…), um por conversa, sem juntar pedaços.
- Se um pedaço ainda não couber na conversa, dividir em 3 a 8 pedaços menores, registrar a divisão no `FILA.md` e só então seguir. Não escrever código com a conversa no fim.
- Partes já feitas mantêm o nome antigo (1.3a, 1.3b-1, 1.3b-2, 1.4a).
- A ordem vai do básico ao difícil. O que estiver em aberto continua primeiro.

## Esforço (marcado em cada parte)
Cada parte tem **Esforço: Alto** ou **Esforço: Máximo**: é o nível a escolher na conversa para aquela parte.
- **Alto** (padrão): estrutura, interface, geometria, gravação, testes de rotina. Os testes automáticos e as imagens pegam os erros.
- **Máximo**: numérica e física em que um erro silencioso estraga as etapas seguintes (integradores, grafo de transmissão e inércia refletida, atrito seco, restrições de corda, solver elétrico, acoplamento entre domínios) e decisões de estrutura que tudo depois usa (desfazer e refazer). Com as partes divididas, só o pedaço crítico é Máximo; os pedaços de tela, malha e teste voltaram a Alto.
- Se uma parte marcada Alto falhar nos testes duas vezes, subir para Máximo só nela e voltar ao Alto na seguinte.
- Fases B a E: marcas provisórias; o Planejador confere ao detalhar cada etapa.
- O resumo final de cada conversa termina com o esforço da próxima parte (`REGRAS.md`, seção 4).

## Feito (parado em 20/12/2026, até a 1.4b-2; o que veio depois está em `docs/historico/`)
- Sistema de trabalho, GDD e roadmap, já para Godot 4 em 3D (19/12/2026). Nenhum código.
- Etapa 0 (partes 0.1 a 0.5): projeto Godot, executor de testes, unidades, câmera e grade, relógio de simulação (19/12/2026).
- Esforço Alto ou Máximo marcado em cada parte (19/12/2026).
- Etapa 1, partes 1.1, 1.2, 1.3 (1.3a, 1.3b-1, 1.3b-2), 1.4a, 1.4b-1 e 1.4b-2 (20/12/2026).
- Roadmap redividido em partes menores, do básico ao difícil, com o esforço de cada pedaço (20/12/2026; nenhum código).

## Em andamento
- A parte atual e a ordem das próximas estão no `PAINEL.md` e no `FILA.md` (este índice não acompanha cada parte).

## Etapas (385 partes: 13 feitas e 372 por fazer; 58 por fazer são Máximo)
Fase A: engrenagens (mecânica pura, eixos paralelos), 151 partes por fazer
- [x] 0 Projeto Godot e testes (5 partes): `docs/roadmap/etapa-00.md`
- [ ] 1 Peças e painel de propriedades (8 feitas, 20 por fazer; Máximo: 1.7-1): `etapa-01.md`
- [ ] 2 Eixos, volantes e motor (23 partes; Máximo: 2.3-1, 2.3-2, 2.3-4, 2.5-1): `etapa-02.md`
- [ ] 3 Engrenagens retas, núcleo consistente (36 partes; Máximo: 3.4-3, 3.4-4, 3.4-5, 3.5-1 a 3.5-4): `etapa-03.md`
- [ ] 4 Mais tipos de engrenagem (26 partes; Máximo: 4.4-3 a 4.4-5, 4.5-3 a 4.5-5): `etapa-04.md`
- [ ] 5 Correias e correntes (23 partes; Máximo: 5.5-2 a 5.5-4): `etapa-05.md`
- [ ] 6 Realismo mecânico (22 partes; Máximo: 6.1-2 a 6.1-4, 6.2-2 a 6.2-4): `etapa-06.md`

Fase B: corpos, pesos e gravidade, etapas 7 a 10 (73 partes; Máximo: 7.4-2 a 7.4-5, 8.3-3, 8.5-2, 8.5-3, 9.3-1, 9.3-2, 9.3-5): `docs/roadmap/fase-b.md`
Fase C: água, etapas 11 a 13 (39 partes; Máximo: 11.2-1, 11.2-3, 11.2-4, 13.4-3): `docs/roadmap/fase-c.md`
Fase D: eletricidade, etapas 14 a 18 (69 partes; Máximo: 14.3-1 a 14.3-4, 15.3-2 a 15.3-4, 16.2-2 a 16.2-4, 17.2-3, 17.2-4, 17.3-3 a 17.3-5, 18.3-2): `docs/roadmap/fase-d.md`
Fase E: projetos, etapas 19 a 22 (41 partes; Máximo: 22.1-3): `docs/roadmap/fase-e.md`

As fases B a E já estão divididas em pedaços, mas de forma provisória: quando uma etapa chegar, o Planejador a separa em `etapa-NN.md`, confere os pedaços e ajusta este índice.

## Depois (ideias, sem ordem)
Engrenagens cônicas e helicoidais (eixos fora do paralelo); vento; exportar para impressão 3D; desafios com objetivo; água com partículas realistas.
