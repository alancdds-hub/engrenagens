# Jogo: modos, câmeras, controles, painel, materiais e peças

Ler quando: a parte mexe em interface, peças, materiais ou controles.

**Modos:** Montar (simulação pausada, edita tudo) e Simular (roda; pode pausar e editar). Velocidade: 0,1×, 0,25×, 0,5×, 1×, 2×, passo a passo.
**Vista:** 3D. Câmera orbital livre (padrão) e vistas ortográficas (frente, lado, topo) por atalho, úteis para conferir engrenagens. Na fase A os eixos são paralelos entre si (engrenagens retas), com a única exceção do sem-fim; outras direções (cônicas) ficam para “Depois”.
**Controles (padrão):** clique esquerdo seleciona; arrastar as setas move a peça; botão direito + arrastar orbita; botão do meio + arrastar desloca; roda do mouse = zoom; W mover, E girar; F enquadra a peça; teclas 1, 3, 7 = frente, lado, topo; Espaço = simular/pausar; Delete exclui; Ctrl+Z/Ctrl+Y desfaz/refaz; Ctrl+C/Ctrl+V copia e cola.
**Painel de propriedades:** ao selecionar uma peça mostra todos os campos editáveis (nome, posição em m/cm, ângulo, material, dimensões, massa em kg com opção “automática pelo material” ou “manual”, atrito, temperatura em °C, cor, fixa/solta) e os específicos da peça. Valores derivados (diâmetro primitivo, inércia J em kg·m², energia cinética, potência) aparecem em cinza, só leitura. Valor inválido volta ao anterior com aviso, sem quebrar nada. Cada campo tem dica com a fórmula.
**Materiais (catálogo editável):** densidade, atrito, cor. Ex.: aço 7.850 kg/m³, alumínio 2.700, latão 8.500, cobre 8.960, ferro fundido 7.200, ABS 1.050, PLA 1.240, nylon 1.140, acrílico 1.190, madeira pinus 500, MDF 750, borracha 1.100.

**Peças da fase A (engrenagens):** suporte fixo, eixo, volante, motor ideal (rpm alvo + torque máximo), freio/carga, engrenagem reta, trem composto, engrenagem interna, cremalheira e pinhão, sem-fim e coroa, planetário, polia e correia, roda dentada e corrente, medidores (tacômetro, torquímetro, potência).
**Fases seguintes:** corpos rígidos, rodas, pesos, cordas, polias, molas, juntas (B); água, empuxo, vazão, roda d'água (C); circuito DC, motor elétrico, geradores (inclusive por peso), ímãs, bobinas, resistências, baterias (D); carrinho de brinquedo completo, lista de materiais com custo em R$, biblioteca de peças (E). Ordem e partes: `ROADMAP.md`.
