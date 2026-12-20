# Fase D: eletricidade (etapas 14 a 18)

Redividida em 20/12/2026 em pedaços menores (1 por conversa; ver “Tamanho de uma parte” no `ROADMAP.md`). 69 partes. Ler quando: o Planejador for detalhar uma destas etapas. Esforço provisório: o Planejador confere ao detalhar.

**Etapa 14: circuito DC** (18 partes)
- 14.1-1 peça nó (terminal de ligação) · **Esforço: Alto**
- 14.1-2 fio (liga dois terminais; resistência do fio) · **Esforço: Alto**
- 14.1-3 desenho do fio e grafo elétrico · **Esforço: Alto**
- 14.2-1 bateria (V e resistência interna) · **Esforço: Alto**
- 14.2-2 resistor (Ω e potência máxima) · **Esforço: Alto**
- 14.2-3 lâmpada (Ω; brilho pela potência) · **Esforço: Alto**
- 14.2-4 chave (aberta e fechada) · **Esforço: Alto**
- 14.3-1 matriz de condutâncias dos nós · **Esforço: Máximo** (matrizes do circuito)
- 14.3-2 fontes de tensão (análise nodal modificada) · **Esforço: Máximo**
- 14.3-3 solução do sistema linear (eliminação com pivô; detecta matriz singular) · **Esforço: Máximo**
- 14.3-4 nós soltos, curto-circuito e circuitos separados · **Esforço: Máximo**
- 14.3-5 série e paralelo (respostas de caderno) · **Esforço: Alto**
- 14.4-1 voltímetro · **Esforço: Alto**
- 14.4-2 amperímetro · **Esforço: Alto**
- 14.4-3 ohmímetro e watímetro · **Esforço: Alto**
- 14.5-1 testes: série e paralelo · **Esforço: Alto**
- 14.5-2 testes: divisor de tensão e ponte · **Esforço: Alto**
- 14.5-3 testes: potência (P = V·I) conservada · **Esforço: Alto**

**Etapa 15: motor elétrico** (12 partes)
- 15.1-1 peça motor DC (R, kt, ke, J do rotor) · **Esforço: Alto**
- 15.1-2 equações (V = R·i + ke·ω; τ = kt·i) em função pura · **Esforço: Alto**
- 15.1-3 painel: corrente e torque · **Esforço: Alto**
- 15.2 curva torque × rpm do motor DC e gráfico (usa a 2.7-3) · **Esforço: Alto**
- 15.3-1 estado elétrico por passo (indutância ignorada) · **Esforço: Alto**
- 15.3-2 motor DC ligado ao eixo e à ilha · **Esforço: Máximo** (acoplamento elétrico-mecânico estável)
- 15.3-3 solver elétrico (14.3) acoplado ao motor: a corrente depende da ω · **Esforço: Máximo**
- 15.3-4 estabilidade: ordem de cálculo e sub-passos · **Esforço: Máximo**
- 15.3-5 teste: motor numa bateria com volante, com a energia conferida · **Esforço: Alto**
- 15.4-1 potência elétrica e energia (Wh e kWh) · **Esforço: Alto**
- 15.4-2 consumo acumulado no painel · **Esforço: Alto**
- 15.4-3 autonomia estimada · **Esforço: Alto**

**Etapa 16: geradores** (13 partes)
- 16.1-1 peça gerador DC (mesmo modelo do motor; ke) · **Esforço: Alto**
- 16.1-2 tensão gerada e corrente na carga · **Esforço: Alto**
- 16.1-3 teste: girar e acender um resistor · **Esforço: Alto**
- 16.2-1 montagem: peso, corda, eixo e gerador · **Esforço: Alto**
- 16.2-2 energia conservada em cada elo da cadeia · **Esforço: Máximo** (cadeia completa com a energia conservada)
- 16.2-3 lâmpada acesa pela potência gerada · **Esforço: Máximo**
- 16.2-4 teste: m·g·h = energia elétrica + perdas · **Esforço: Máximo**
- 16.3-1 torque resistente do gerador (kt·i) · **Esforço: Alto**
- 16.3-2 carga maior freia mais · **Esforço: Alto**
- 16.3-3 teste do freio elétrico · **Esforço: Alto**
- 16.4-1 perdas no cobre (i²·R) · **Esforço: Alto**
- 16.4-2 perdas mecânicas · **Esforço: Alto**
- 16.4-3 painel de rendimento · **Esforço: Alto**

**Etapa 17: ímãs e bobinas** (16 partes)
- 17.1-1 peça ímã (polos, intensidade em mT, forma) · **Esforço: Alto**
- 17.1-2 campo simplificado B(x) · **Esforço: Alto**
- 17.1-3 painel e linhas de campo (visual) · **Esforço: Alto**
- 17.2-1 peça bobina (espiras, resistência, área) · **Esforço: Alto**
- 17.2-2 fluxo φ(t) do ímã pela bobina · **Esforço: Alto**
- 17.2-3 fem = −N·dφ/dt (derivada numérica estável) · **Esforço: Máximo** (indução no tempo)
- 17.2-4 corrente da bobina no circuito (liga ao solver) · **Esforço: Máximo**
- 17.2-5 teste: ímã passando pela bobina (pulso de tensão) · **Esforço: Alto**
- 17.3-1 rotor com n ímãs em círculo · **Esforço: Alto**
- 17.3-2 estator com m bobinas · **Esforço: Alto**
- 17.3-3 fem total somada por bobina · **Esforço: Máximo** (vários ímãs e bobinas acoplados ao eixo)
- 17.3-4 torque resistente de indução no eixo · **Esforço: Máximo**
- 17.3-5 teste de energia do gerador de ímã · **Esforço: Máximo**
- 17.4-1 bobina com núcleo (eletroímã) · **Esforço: Alto**
- 17.4-2 campo proporcional a N·i · **Esforço: Alto**
- 17.4-3 atração sobre peça de ferro (força simplificada) e teste · **Esforço: Alto**

**Etapa 18: resistência, calor e armazenamento** (10 partes)
- 18.1-1 efeito Joule: P = i²·R por componente · **Esforço: Alto**
- 18.1-2 temperatura em °C (reusa a 6.4) · **Esforço: Alto**
- 18.1-3 resistor queima acima do limite e avisa · **Esforço: Alto**
- 18.2 resistência variável (potenciômetro, com cursor) · **Esforço: Alto**
- 18.3-1 peça capacitor (F e tensão máxima) · **Esforço: Alto**
- 18.3-2 i = C·dV/dt no solver (modelo implícito, passo a passo) · **Esforço: Máximo**
- 18.3-3 carga e descarga; teste RC (τ = R·C) · **Esforço: Alto**
- 18.4-1 capacidade (Ah) e carga restante · **Esforço: Alto**
- 18.4-2 queda de tensão com a descarga (curva simples) · **Esforço: Alto**
- 18.4-3 bateria descarregada; teste · **Esforço: Alto**
