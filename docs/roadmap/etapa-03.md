# Etapa 3: engrenagens retas (núcleo consistente)

Objetivo: montar um trem de engrenagens e ver rpm, torque e sentido corretos. O usuário vê: duas engrenagens engrenadas, a menor gira rápido, a maior devagar e ao contrário; o painel mostra relação, rpm, torque e perdas.
Ler antes: `docs/gdd/engrenagens.md`.

- 3.1 engrenagem reta: módulo, dentes, largura, ângulo de pressão; diâmetros calculados; malha gerada por código com o número certo de dentes
- 3.2 detecção de engrenamento (eixos paralelos, mesmo módulo, largura sobreposta, distância correta); aviso de “sobreposta” ou “longe”
- 3.3 encaixe assistido ao mover (distância e fase dos dentes)
- 3.4 grafo de transmissão e ilhas de movimento; velocidades acopladas (relação e sinal); peças montadas no mesmo eixo giram juntas (mesma ω), o que permite o trem composto
- 3.5 inércia e torque refletidos (J_eq); dinâmica da ilha inteira
- 3.6 rendimento por engrenamento e perdas em W
- 3.7 conflitos (ciclo ímpar, relações incompatíveis, eixo duplo) com peças em vermelho e mensagem
- 3.8 painel de transmissão: relação, rpm e torque de entrada e saída, potência, perdas
- 3.9 testes: trem simples, trem composto (duas engrenagens no mesmo eixo), ciclo par e ímpar, conservação de energia
