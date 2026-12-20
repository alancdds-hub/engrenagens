# Etapa 1: peças e painel de propriedades

Objetivo: criar, selecionar e editar peças. O usuário vê: clica numa peça, o painel abre, digita “2,5 kg” e a peça muda.
Ler antes: `docs/gdd/jogo.md` e `docs/gdd/unidades.md`.

- 1.1 peça base (`Node3D`): id, tipo, nome, transformação, dados salváveis; lista de peças na cena; peça de teste (cilindro) · **Esforço: Alto**
- 1.2 catálogo de materiais (densidade, atrito, cor e brilho); massa automática pelo volume ou manual · **Esforço: Alto**
- 1.3 seleção por raio da câmera e contorno de destaque · **Esforço: Alto**
- 1.4 mover (setas nos eixos) e girar (anel) com encaixe em cm e em graus. Na fase A as peças de transmissão só giram em torno de Z (eixos paralelos); girar em X e Y fica bloqueado (única exceção: o sem-fim, na 4.4) · **Esforço: Alto**
- 1.5 painel de propriedades (`Control`): campos com unidade, valor digitado com unidade, validação, valores derivados em cinza · **Esforço: Alto**
- 1.6 copiar, colar, excluir · **Esforço: Alto**
- 1.7 desfazer e refazer · **Esforço: Máximo** (a estrutura de comandos serve para toda edição futura)
- 1.8 salvar e carregar projeto (JSON com versão, validar antes de substituir), exportar e importar arquivo, autosave · **Esforço: Alto**
