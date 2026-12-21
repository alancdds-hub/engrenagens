# Etapa 2: eixos, volantes e motor (rotação sem engrenagens)

Planejada em 21/12/2026: 25 partes, 1 por conversa, na ordem abaixo.
Objetivo: o motor liga, o volante acelera, o tacômetro mostra a rpm.
Ler: só a linha da parte; `docs/gdd/engrenagens.md` nas de 2.3 a 2.5.

Vale para todas (caminhos em `engrenagens/`): peça nova herda `Peca` ou `PecaCilindro`, entra em `ListaPecas.criar_por_tipo` e no botão Adicionar, e o check confere salvar/abrir, copiar e desfazer. Parte sem tela = check em `teste/checks/`; com tela = `teste/integracao_*.gd` novo. Não ampliar `principal.gd` nem `manipulador.gd`: ligar em script novo.

## 2.1 eixo, ligação e mancal (eixos em Z)
- 2.1-1 peça eixo: `scripts/pecas/peca_eixo.gd` herda `PecaCilindro` (cilindro fino; comprimento, raio, material, massa pelo volume); `check_eixo.gd`. · **Alto**
- 2.1-2 botão “Adicionar” na coluna da direita (começa com Eixo), com desfazer (`ComandoCriarPeca`): `scripts/ui/botoes_adicionar.gd`. Vê: cria um eixo no centro da vista. · **Alto**
- 2.1-3 ligação entre peças: `preso_a` (id); salvar/abrir, desfazer, excluir (solta as presas), copiar (não leva a ligação), recusa ciclo; `scripts/nucleo/ligacao_pecas.gd` e check. Sem tela. · **Máximo** (estrutura que toda a transmissão usa)
- 2.1-4 mancal (suporte fixo): `peca_mancal.gd`; soltar o eixo perto do furo alinha e prende (encaixe automático, como o das engrenagens no GDD); arrastar para longe solta. Vê: o eixo encaixa. · **Alto**
- 2.1-5 atrito de mancal como dado (viscoso N·m·s/rad e seco N·m): guardado, validado, salvo e no painel, ainda sem efeito. · **Alto**

## 2.2 volante
- 2.2-1 peça volante (disco: raio, espessura, material) com risco colorido de referência; `peca_volante.gd`; entra no Adicionar. · **Alto**
- 2.2-2 inércia de disco (½·m·r²), cilindro oco e eixo em funções puras: `scripts/sim/inercia.gd`, check com contas de caderno. · **Alto**
- 2.2-3 painel mostra J (kg·m²) e massa do volante em cinza. · **Alto**
- 2.2-4 volante encaixa no eixo (`preso_a`); mover o eixo leva o que está preso; J do conjunto = soma. · **Alto**

## 2.3 integrador rotacional (`scripts/sim/`)
- 2.3-1 estado (ângulo, ω, J, τ) e passo α = τ/J sem atrito; teste ω = τ·t/J. · **Máximo**
- 2.3-2 viscoso implícito ω' = (J·ω + τ·dt)/(J + b·dt), contra a queda exponencial. · **Máximo**
- 2.3-3 ligar ao relógio (`subpasso`, `verificar` contra NaN) e às peças presas, que giram pelo ângulo. O ângulo da simulação não entra no arquivo, no desfazer nem no autosave. · **Alto**
- 2.3-4 estabilidade: J pequeno, b grande, dt 1/60 e 1/240 s; a energia nunca cresce sozinha. · **Máximo**

## 2.4 motor ideal
- 2.4-1 peça motor (corpo; dados: rpm alvo e torque máximo); eixo ou volante prende na saída; entra no Adicionar. · **Alto**
- 2.4-2 curva τ = τmáx·(1 − ω/ω₀) em função pura, com check. · **Alto**
- 2.4-3 motor no integrador: liga e desliga, acelera o volante até a rpm alvo; teste analítico. · **Alto**

## 2.5 freio e carga
- 2.5-1 carga de torque constante contra o giro: em ω = 0 fica parada, sem tremer nem inverter. · **Máximo**
- 2.5-2 carga proporcional à rpm (τ = k·ω). · **Alto**
- 2.5-3 freio de 0 a 100%; campos de carga e freio no painel. · **Alto**

## 2.6 visual
- 2.6-1 giro na tela com interpolação entre sub-passos (sem degraus a 0,1×). · **Alto**
- 2.6-2 setas 3D de torque, tamanho proporcional. · **Alto**

## 2.7 medidores
- 2.7-1 tacômetro (rpm). · **Alto**
- 2.7-2 torquímetro e potência (W e cv). · **Alto**
- 2.7-3 gráfico no tempo (`Control`, uma série, buffer circular). · **Alto**
- 2.7-4 escolher a peça medida e mostrar os medidores; integração com fotos. · **Alto**
