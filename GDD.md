# Engrenagens: GDD

Versão 1 (19/12/2026). O que está marcado (padrão) foi assumido pelo Claude e o usuário pode trocar.

## Visão
Simulador de bancada para projetar e testar construções mecânicas e elétricas antes de montar de verdade (ex.: um carrinho de brinquedo). O usuário monta peças (engrenagens, eixos, correntes, pesos, água, geradores, ímãs, resistências), liga a simulação e vê números reais: rpm, torque, km/h, kg, cm, °C, W.
Referência de sensação: bancada de oficina + Algodoo/Phun (física 2D visual) + planilha de engenharia (números confiáveis).
O que o torna único: **tudo é clicável e editável**, com unidades do Brasil, e a física é consistente: o resultado bate com a conta de caderno.

## Princípios
1. Consistência primeiro: mesma montagem, mesmo resultado. Nada aleatório.
2. Números honestos: todo valor mostrado vem de uma fórmula física conhecida; a fórmula aparece na dica do campo.
3. Tudo editável: clicou numa peça, abre o painel com todas as propriedades.
4. Unidades do Brasil em toda a tela.
5. Crescer em camadas: engrenagens, depois corpos e pesos, água, eletricidade e projetos. Cada camada se soma sem quebrar a anterior.

## Unidades (Brasil)
Interno sempre em SI; a tela converte. Número com vírgula decimal e ponto de milhar (1.234,56); datas dd/mm/aaaa; interface em português do Brasil. O campo aceita unidade digitada ("1,5 kg", "30 km/h", "25 cm") e mostra a unidade.

| Grandeza | Interno | Tela (padrão primeiro) |
|---|---|---|
| Comprimento | m | m, cm, mm, km |
| Massa | kg | kg, g, t |
| Velocidade linear | m/s | km/h, m/s |
| Rotação | rad/s | rpm, °/s |
| Ângulo | rad | ° |
| Força | N | N, kgf |
| Torque | N·m | N·m, N·cm, kgf·m |
| Potência | W | W, kW, cv |
| Energia | J | J, kJ, Wh, kWh |
| Temperatura | °C | °C |
| Tempo | s | s, min, h |
| Volume | m³ | L, mL, m³ |
| Vazão | m³/s | L/min, L/s |
| Pressão | Pa | kPa, bar |
| Densidade | kg/m³ | kg/m³, g/cm³ |
| Elétrica | V, A, Ω | V, mA, A, Ω, kΩ |
| Bateria | C | mAh, Ah |
| Custo | R$ | R$ |

Gravidade padrão 9,80665 m/s² (editável por projeto).

## Jogo (o que existe)
**Modos:** Montar (simulação pausada, edita tudo) e Simular (roda; pode pausar e editar). Velocidade: 0,1×, 0,25×, 0,5×, 1×, 2×, passo a passo.
**Vista (padrão):** 2D lateral, plano XY, com espessura (cm) para calcular massa e inércia. 3D fica para "Depois".
**Controles (padrão):** clique seleciona; arrastar move; roda do mouse = zoom; botão do meio ou direito arrasta a câmera; Espaço = simular/pausar; Delete exclui; Ctrl+Z/Ctrl+Y desfaz/refaz; Ctrl+C/Ctrl+V copia e cola.
**Painel de propriedades:** ao selecionar uma peça mostra todos os campos editáveis (nome, posição em m/cm, ângulo, material, dimensões, massa em kg com opção "automática pelo material" ou "manual", atrito, temperatura em °C, cor, fixa/solta) e os específicos da peça. Valores derivados (diâmetro primitivo, inércia J em kg·m², energia cinética, potência) aparecem em cinza, só leitura. Valor inválido volta ao anterior com aviso, sem quebrar nada.
**Materiais (catálogo editável):** densidade, atrito, cor. Ex.: aço 7.850 kg/m³, alumínio 2.700, latão 8.500, cobre 8.960, ferro fundido 7.200, ABS 1.050, PLA 1.240, nylon 1.140, acrílico 1.190, madeira pinus 500, MDF 750, borracha 1.100.

**Peças da fase A (engrenagens):** suporte fixo, eixo, volante, motor ideal (rpm alvo + torque máximo), freio/carga, engrenagem reta, trem composto, engrenagem interna, cremalheira e pinhão, sem-fim e coroa, planetário, polia e correia, roda dentada e corrente, medidores (tacômetro, torquímetro, potência).
**Fases seguintes:** corpos rígidos, rodas, pesos, cordas, polias, molas, juntas (B); água, empuxo, vazão, roda d'água (C); circuito DC, motor elétrico, geradores (inclusive por peso), ímãs, bobinas, resistências, baterias (D); carrinho de brinquedo completo, lista de materiais com custo em R$, biblioteca de peças (E). Ordem e partes no `ROADMAP.md`.

## Modelo físico das engrenagens (núcleo da fase A)
- **Elemento rotativo:** ângulo θ, velocidade ω, inércia J (kg·m²), calculada da massa e da forma (disco: J = ½·m·r²) ou digitada.
- **Engrenagem reta externa:** módulo m (mm), dentes z, ângulo de pressão 20° (padrão), largura (mm). Diâmetro primitivo d = m·z. Duas engrenagens engrenam quando têm o mesmo módulo e a distância entre centros é a = m·(z1+z2)/2 (tolerância configurável, padrão ±0,5 mm).
- **Restrição de velocidade:** engrenamento externo: z1·ω1 = −z2·ω2 (sentidos opostos). Interno: mesmo sentido. Correia/corrente aberta: ω1·r1 = ω2·r2 (mesmo sentido); cruzada: invertido. Cremalheira: v = ω·r.
- **Ilhas de movimento:** peças ligadas por restrições formam uma ilha com **um** grau de liberdade (eixo mestre). Cada peça k tem razão n_k = ω_k/ω_mestre. Inércia equivalente J_eq = Σ J_k·n_k²; torque equivalente τ_eq = Σ τ_k·n_k. Equação: J_eq·α = τ_eq − perdas.
- **Perdas:** rendimento η por tipo (reta ≈ 0,98; corrente ≈ 0,97; correia ≈ 0,95; sem-fim 0,4 a 0,9). A perda vira torque oposto ao movimento proporcional ao torque transmitido; a potência perdida (W) vira calor. Sem-fim com η reverso ≤ 0 é autotravante.
- **Conflitos:** ciclo de engrenamentos com número ímpar de pares externos, relações incompatíveis, módulos diferentes ou distância errada: a ilha trava, as peças ficam em vermelho e aparece a mensagem do motivo (ex.: "Conflito: ciclo ímpar de engrenagens").
- **Encaixe assistido:** ao arrastar uma engrenagem perto de outra compatível, ela encaixa na distância correta e na fase dos dentes.
- **Integração:** passo fixo (padrão 1/240 s), semi-implícito; atrito viscoso tratado de forma implícita para não perder estabilidade.
- **Mais tarde (etapa 6):** folga (backlash), atrito seco, limite de torque do dente por material, aquecimento por atrito em °C.

## Direção de arte
Visual limpo de oficina/planta técnica: fundo claro com grade que muda com o zoom (1 m, 10 cm, 1 cm); peças com cor por material (aço cinza-azulado, latão amarelo, alumínio claro, plásticos coloridos), contorno fino, sombra mínima; seleção com contorno de destaque; setas de torque e velocidade em cores fixas; conflito sempre em vermelho; texto legível. Evitar: poluição visual, cor só de enfeite, texto pequeno. Tema escuro opcional depois.

## Padrão de qualidade
- Engrenagem desenhada com o número certo de dentes, engrenando visualmente na fase certa.
- Rotação desenhada pelo ângulo real da simulação, nunca "girar X graus por quadro".
- Todo cálculo físico novo tem teste com resposta analítica (tolerância 0,1%).
- Sem atrito, energia de entrada = energia de saída (erro menor que 0,1% após 10 s simulados).
- Mesma montagem simulada duas vezes dá resultado idêntico.
- Erro nunca congela a imagem: aparece numa faixa na tela.
- Todo campo editável aceita unidade digitada, mostra a unidade e tem dica com a fórmula.
- Textos e mensagens em português do Brasil.

## Limites técnicos
- (padrão) JavaScript puro + Canvas 2D, sem biblioteca obrigatória, abre direto no navegador, sem internet.
- Física em `sim.js`, separada do desenho, testável em Node sem tela. Passo fixo 1/240 s (ajustar após medir).
- Orçamento (a medir): 100 engrenagens e 50 outras peças a 60 quadros/s num notebook comum (o usuário confirma jogando); simulação abaixo de 2 ms por quadro com 100 engrenagens (medido em Node).
- Projeto salvo em JSON com número de versão; exportar e importar arquivo; autosave.
- Testes: Node + playwright-core (Chromium sem placa de vídeo) + acorn, conforme `teste/` (etapa 0.2).

## Perguntas em aberto (responder quando a etapa chegar)
1. Nome do jogo: "Engrenagens" é provisório (nome do repositório).
2. Confirmar vista 2D lateral e JavaScript + Canvas (padrão). Mudar só antes da etapa 0.
3. Só sandbox (padrão) ou também desafios com objetivo (ex.: "suba uma rampa de 10°")?
4. Só PC com mouse (padrão) ou também toque no celular?
