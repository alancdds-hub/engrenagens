# Engrenagens: GDD (resumo e índice)

Versão 2 (19/12/2026): Godot 4 em 3D. O que está marcado (padrão) foi assumido pelo Claude e o usuário pode trocar. Os detalhes ficam em arquivos pequenos em `docs/gdd/`: ler só o que a parte exige.

## Visão
Simulador 3D de bancada para projetar e testar construções mecânicas e elétricas antes de montar de verdade (ex.: um carrinho de brinquedo). O usuário monta peças (engrenagens, eixos, correntes, pesos, água, geradores, ímãs, resistências), liga a simulação e vê números reais: rpm, torque, km/h, kg, cm, °C, W.
Referência: bancada de oficina + sandbox de física (Algodoo, Besiege) + planilha de engenharia (números confiáveis). Diferencial: **tudo é clicável e editável**, com unidades do Brasil, e a física é consistente: bate com a conta de caderno.

## Princípios
1. Consistência primeiro: mesma montagem, mesmo resultado. Nada aleatório.
2. Números honestos: todo valor mostrado vem de fórmula física conhecida; a fórmula aparece na dica do campo.
3. Tudo editável: clicou numa peça, abre o painel com todas as propriedades.
4. Unidades do Brasil em toda a tela.
5. Crescer em camadas (engrenagens, corpos e pesos, água, eletricidade, projetos), sem quebrar a anterior.

## Índice
| Assunto | Arquivo |
|---|---|
| Unidades e formatos (Brasil) | `docs/gdd/unidades.md` |
| Modos, câmeras, controles, painel, materiais, peças | `docs/gdd/jogo.md` |
| Física das engrenagens (núcleo da fase A) | `docs/gdd/engrenagens.md` |
| Direção de arte | `docs/gdd/arte.md` |
| Qualidade e limites técnicos (Godot) | `docs/gdd/qualidade-tecnico.md` |

## Perguntas em aberto (responder quando a etapa chegar)
1. Nome do jogo: “Engrenagens” é provisório (nome do repositório).
2. Qual sistema você usa (Windows, Mac ou Linux)? Define como você abre o jogo e qual executável gerar na etapa 22.
3. Só sandbox (padrão) ou também desafios com objetivo (ex.: “suba uma rampa de 10°”)?
