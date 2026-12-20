# Etapa 3: engrenagens retas (núcleo consistente)

Redividida em 20/12/2026 em partes menores (1 por conversa; ver “Tamanho de uma parte” no `ROADMAP.md`). Pedaços N.x-k: fazer na ordem. 36 partes.

Objetivo: montar um trem de engrenagens e ver rpm, torque e sentido corretos. O usuário vê: duas engrenagens engrenadas, a menor gira rápido, a maior devagar e ao contrário; o painel mostra relação, rpm, torque e perdas.
Ler antes: `docs/gdd/engrenagens.md`.

**3.1 engrenagem reta** (5 pedaços)
- 3.1-1 geometria pura (primitivo = m·z, externo = m·(z+2), de base e de raiz; limites de módulo e dentes), com check de caderno · **Esforço: Alto**
- 3.1-2 perfil 2D do dente (evolvente, ângulo de pressão) como lista de pontos; check: número de dentes e simetria · **Esforço: Alto**
- 3.1-3 malha 3D por extrusão do perfil (largura, normais), gerada por código · **Esforço: Alto**
- 3.1-4 peça `PecaEngrenagem` (módulo, dentes, largura, ângulo de pressão; massa pelo volume; salvar e carregar) · **Esforço: Alto**
- 3.1-5 painel mostra diâmetros e passo em cinza; foto com 3 engrenagens de dentes diferentes · **Esforço: Alto**

**3.2 detecção de engrenamento** (4 pedaços)
- 3.2-1 regras puras: eixos paralelos, mesmo módulo, mesmo ângulo de pressão; check · **Esforço: Alto**
- 3.2-2 distância entre centros correta (m·(z₁+z₂)/2, com tolerância) e largura sobreposta · **Esforço: Alto**
- 3.2-3 resultado da detecção: “engrenada”, “longe”, “sobreposta”, “módulos diferentes”; check · **Esforço: Alto**
- 3.2-4 aviso na tela (cor e texto) para o par mais próximo da peça selecionada; integração · **Esforço: Alto**

**3.3 encaixe assistido ao mover** (3 pedaços)
- 3.3-1 posição ideal: ponto à distância certa da outra engrenagem, no sentido do arrasto · **Esforço: Alto**
- 3.3-2 fase dos dentes: ângulo que põe o dente no vão · **Esforço: Alto**
- 3.3-3 ligar ao arrastar (captura a poucos cm; tecla para desligar o encaixe); integração · **Esforço: Alto**

**3.4 grafo de transmissão e ilhas de movimento** (6 pedaços; base de toda a transmissão)
- 3.4-1 grafo: nós (peças com eixo) e arestas (engrenamento, mesmo eixo); só a estrutura · **Esforço: Alto**
- 3.4-2 ilhas de movimento (peças ligadas entre si) e check · **Esforço: Alto**
- 3.4-3 razão e sinal de cada engrenamento (ω₂ = −ω₁·z₁/z₂) · **Esforço: Máximo**
- 3.4-4 propagar a velocidade pela ilha, percorrendo o grafo com o sinal acumulado · **Esforço: Máximo**
- 3.4-5 peças montadas no mesmo eixo giram juntas (mesma ω): abre o trem composto · **Esforço: Máximo**
- 3.4-6 refazer o grafo quando a peça mexe, entra ou sai; integração · **Esforço: Alto**

**3.5 inércia e torque refletidos; dinâmica da ilha** (5 pedaços)
- 3.5-1 J refletido de um par (J_eq = J₁ + J₂·(z₁/z₂)²), com respostas de caderno · **Esforço: Máximo**
- 3.5-2 J_eq da ilha inteira, referido a um eixo de referência · **Esforço: Máximo**
- 3.5-3 torque refletido de cada fonte (motor, carga, freio) no eixo de referência · **Esforço: Máximo**
- 3.5-4 integrar a ilha com 1 grau de liberdade (usa a 2.3) e devolver ω a cada peça · **Esforço: Máximo**
- 3.5-5 testes: par 2:1 e trem composto contra a conta de caderno (energia cinética) · **Esforço: Alto**

**3.6 rendimento e perdas** (3 pedaços)
- 3.6-1 rendimento por engrenamento (padrão 0,98) como dado · **Esforço: Alto**
- 3.6-2 aplicar o rendimento ao torque refletido · **Esforço: Alto**
- 3.6-3 perda em W por engrenamento e check de balanço (entrada = saída + perdas) · **Esforço: Alto**

**3.7 conflitos** (4 pedaços)
- 3.7-1 ciclo ímpar (a ilha não pode girar) · **Esforço: Alto**
- 3.7-2 relações incompatíveis num ciclo par · **Esforço: Alto**
- 3.7-3 eixo duplo (duas ligações contraditórias na mesma peça) · **Esforço: Alto**
- 3.7-4 peças em vermelho e mensagem na tela; a ilha com conflito fica parada · **Esforço: Alto**

**3.8 painel de transmissão** (3 pedaços)
- 3.8-1 números da transmissão (relação total, rpm e torque de entrada e de saída, potência, perdas) em função pura · **Esforço: Alto**
- 3.8-2 painel de transmissão com esses números em unidades do Brasil · **Esforço: Alto**
- 3.8-3 escolher entrada e saída com dois cliques; integração · **Esforço: Alto**

**3.9 testes** (3 pedaços)
- 3.9-1 trem simples e trem composto (duas engrenagens no mesmo eixo) · **Esforço: Alto**
- 3.9-2 ciclo par e ímpar e conflitos · **Esforço: Alto**
- 3.9-3 conservação de energia com perdas · **Esforço: Alto**
