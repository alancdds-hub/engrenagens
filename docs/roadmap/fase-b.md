# Fase B: corpos, pesos e gravidade (etapas 7 a 10)

Redividida em 20/12/2026 em peços menores (1 por conversa; ver “Tamanho de uma parte” no `ROADMAP.md`). 73 partes. Ler quando: o Planejador for detalhar uma destas etapas. O motor de física (Jolt) entra aqui, só para corpos livres. Esforço provisório: o Planejador confere ao detalhar.

**Etapa 7: corpos rígidos 3D** (18 partes)
- 7.1-1 peça caixa (dados, malha, volume) · **Esforço: Alto**
- 7.1-2 peça esfera (raio, malha, volume) · **Esforço: Alto**
- 7.1-3 inércia de caixa, cilindro e esfera (funções puras, respostas de caderno) · **Esforço: Alto**
- 7.1-4 corpo no Jolt criado dos dados (massa e inércia); velocidade em km/h no painel · **Esforço: Alto**
- 7.2-1 gravidade (9,80665 m/s², editável) · **Esforço: Alto**
- 7.2-2 piso como corpo fixo com atrito · **Esforço: Alto**
- 7.2-3 guardar a montagem ao simular e voltar a ela ao reiniciar (pendência da 0.5: zerar o relógio) · **Esforço: Alto**
- 7.3-1 formas de colisão por peça · **Esforço: Alto**
- 7.3-2 atrito e quique por material · **Esforço: Alto**
- 7.3-3 camadas: peças da transmissão não colidem com corpos livres até serem ligadas · **Esforço: Alto**
- 7.4-1 ponto de ligação entre eixo e corpo (dado e junta) · **Esforço: Alto**
- 7.4-2 corpo que gira em torno do eixo (junta de eixo do Jolt), com a ω lida de volta · **Esforço: Máximo** (acopla a transmissão ao Jolt sem perder energia)
- 7.4-3 torque da transmissão aplicado ao corpo · **Esforço: Máximo**
- 7.4-4 inércia do corpo devolvida à ilha (as duas ω concordam) · **Esforço: Máximo**
- 7.4-5 teste de energia: potência do motor = variação da energia cinética + perdas · **Esforço: Máximo**
- 7.5-1 teste: queda livre (h = ½·g·t²) · **Esforço: Alto**
- 7.5-2 teste: plano inclinado sem atrito (a = g·sen θ) · **Esforço: Alto**
- 7.5-3 teste: plano inclinado com atrito e cilindro rolando (a = 2/3·g·sen θ) · **Esforço: Alto**

**Etapa 8: rodas e tração** (21 partes)
- 8.1-1 peça roda (raio, largura, pneu; malha) · **Esforço: Alto**
- 8.1-2 massa e inércia da roda · **Esforço: Alto**
- 8.1-3 contato com o piso: atrito do pneu · **Esforço: Alto**
- 8.2-1 roda presa ao eixo (mesma ω) · **Esforço: Alto**
- 8.2-2 torque do eixo vira força no contato (F = τ/r) · **Esforço: Alto**
- 8.2-3 teste com motor ideal · **Esforço: Alto**
- 8.3-1 força máxima de tração por roda (μ·N) · **Esforço: Alto**
- 8.3-2 carga normal em cada roda (peso repartido) · **Esforço: Alto**
- 8.3-3 patinação: se F > μ·N a roda escorrega e a ω sobe · **Esforço: Máximo** (modelo de aderência e patinação)
- 8.3-4 aceleração e velocidade em km/h no painel; teste · **Esforço: Alto**
- 8.4-1 peça chassi (placa, massa, pontos de fixação) · **Esforço: Alto**
- 8.4-2 eixos e rodas presos ao chassi · **Esforço: Alto**
- 8.4-3 motor no chassi e a cadeia motor, engrenagens, roda · **Esforço: Alto**
- 8.4-4 primeiro carrinho andando (projeto de exemplo) e foto · **Esforço: Alto**
- 8.5-1 peça diferencial (caixa, satélites) · **Esforço: Alto**
- 8.5-2 cinemática (ω_esq + ω_dir = 2·ω_caixa) em função pura · **Esforço: Máximo** (dois graus de liberdade)
- 8.5-3 grafo com 2 graus de liberdade (reusa o do planetário, 4.5-4) · **Esforço: Máximo**
- 8.5-4 curva: roda de dentro mais lenta; teste · **Esforço: Alto**
- 8.6-1 teste: aceleração sem patinar · **Esforço: Alto**
- 8.6-2 teste: velocidade final (motor e atrito viscoso) · **Esforço: Alto**
- 8.6-3 teste: patinação e subida de rampa · **Esforço: Alto**

**Etapa 9: pesos, cordas e polias** (21 partes)
- 9.1-1 peça peso (massa, forma, gancho) · **Esforço: Alto**
- 9.1-2 peça corda (pontos, comprimento fixo, não estica) · **Esforço: Alto**
- 9.1-3 polia fixa: a corda passa sem atrito · **Esforço: Alto**
- 9.1-4 teste: peso pendurado em queda controlada · **Esforço: Alto**
- 9.2-1 corda enrolada em tambor (raio) · **Esforço: Alto**
- 9.2-2 torque do peso (τ = m·g·r) e inércia refletida (m·r²) na ilha · **Esforço: Alto**
- 9.2-3 teste de energia (m·g·h = ½·J·ω² + perdas) · **Esforço: Alto**
- 9.3-1 corda que só puxa (restrição unilateral, sem tensão negativa) · **Esforço: Máximo** (restrições de corda com várias voltas)
- 9.3-2 várias polias móveis (vantagem n) · **Esforço: Máximo**
- 9.3-3 tensão em cada trecho da corda · **Esforço: Alto**
- 9.3-4 guincho: tambor, manivela e trava · **Esforço: Alto**
- 9.3-5 testes: 2:1 e 4:1, com o trabalho conservado · **Esforço: Máximo**
- 9.4-1 peça mola (k em N/m, comprimento livre; malha em hélice) · **Esforço: Alto**
- 9.4-2 força F = −k·x e limite (as espiras encostam) · **Esforço: Alto**
- 9.4-3 mola ligada a corpo e eixo; teste do oscilador (T = 2π·√(m/k)) · **Esforço: Alto**
- 9.5-1 peça alavanca (pivô e braços) · **Esforço: Alto**
- 9.5-2 equilíbrio de momentos · **Esforço: Alto**
- 9.5-3 rampa (ângulo editável) e teste · **Esforço: Alto**
- 9.6-1 medidor de energia (cinética, potencial, elástica) por corpo · **Esforço: Alto**
- 9.6-2 energia total e perdas do sistema · **Esforço: Alto**
- 9.6-3 testes: peso e polia, mola, rampa · **Esforço: Alto**

**Etapa 10: juntas e montagem** (13 partes)
- 10.1-1 junta rígida entre duas peças (dado) · **Esforço: Alto**
- 10.1-2 grupo soldado vira um corpo (centro de massa e inércia compostos) · **Esforço: Alto**
- 10.1-3 comandos “soldar” e “soltar” na interface · **Esforço: Alto**
- 10.2-1 pino (1 grau de rotação) · **Esforço: Alto**
- 10.2-2 limites de ângulo · **Esforço: Alto**
- 10.2-3 atrito do pino; teste do pêndulo (T = 2π·√(L/g)) · **Esforço: Alto**
- 10.3-1 pontos de encaixe (âncoras) nas peças · **Esforço: Alto**
- 10.3-2 ímã de encaixe ao arrastar (âncora com âncora) · **Esforço: Alto**
- 10.3-3 encaixar peça num eixo (furo e eixo) · **Esforço: Alto**
- 10.3-4 lista de peças da cena (painel lateral) · **Esforço: Alto**
- 10.4-1 força na junta lida do Jolt · **Esforço: Alto**
- 10.4-2 limite por material e tipo de junta · **Esforço: Alto**
- 10.4-3 a junta quebra e avisa · **Esforço: Alto**
