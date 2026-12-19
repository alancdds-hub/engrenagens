# Engrenagens: progresso

Regras de trabalho e de troca de contas: `REGRAS.md` (ler primeiro). Desenho do jogo: `GDD.md` (índice). Ordem das etapas: `ROADMAP.md` (índice). Mapa dos arquivos do jogo: `engrenagens/MAPA.md`.

## Em andamento (trava)
**Etapa 0, parte 0.2 (executor de testes)** · base `de91e9754363fc68ce888b4e492360086f0af4a5` · `engrenagens/teste/rodar.gd`, `engrenagens/teste/checks/`, script de imagem em `engrenagens/teste/`, `docs/regras/testes.md`, `engrenagens/MAPA.md`, `PROGRESSO.md` · 19/12/2026 (assumida: a conversa anterior parou só com a trava gravada, sem código).
Formato: **parte** · base `hash` · arquivos que vai mexer · data. Quem assume uma trava aberta segue `docs/regras/recuperacao.md`.

## Próximo passo exato
Etapa 0, parte 0.2 (modelos em `docs/roadmap/etapa-00.md`): criar `engrenagens/teste/rodar.gd` e `teste/checks/` com um check de exemplo, o laço de `--check-only` sobre todos os scripts e o script de imagem; anotar em `docs/regras/testes.md` como rodar. Armadilhas: o ambiente zera a cada conversa (baixar o Godot de novo; sempre `timeout` e `--import` primeiro); o `.gd.uid` que o Godot gera ao importar também vai para o Git; `teste/saida/` não existe em projeto novo (criar antes do `save_png`).

## Estável (último estado que o usuário aprovou jogando)
Nenhum aprovado ainda. Só existe a cena mínima da 0.1 (caixa laranja e um texto).

## A testar pelo usuário
Opcional: o usuário só testa quando for realmente necessário (🔒 em `REGRAS.md`). Marque [x] quando aprovar; o Claude anota aqui tudo o que for útil testar.
- [ ] (opcional, sem pressa) Parte 0.1: instalar o Godot 4.8 (versão padrão, não a .NET), baixar o repositório (Code > Download ZIP), importar `engrenagens/project.godot` e apertar F5. Deve aparecer uma caixa laranja sobre fundo cinza e o texto “Engrenagens: projeto aberto (parte 0.1)” no canto. Só foi testado por imagem de software.

## Pedidos do usuário
- 19/12/2026: o jogo é um simulador de física para projetar construções (ex.: carrinho de brinquedo): engrenagens, correntes, pesos, água, velocidade; depois eletricidade (gerador por peso, ímã, resistência).
- 19/12/2026: clicar em qualquer objeto e editar todas as configurações: peso em kg, velocidade em km/h, medidas em m e cm.
- 19/12/2026: usar as unidades do Brasil em tudo, inclusive temperatura em °C.
- 19/12/2026: começar pelo básico: um sistema consistente de engrenagens.
- 19/12/2026: por ora só GDD e roadmap, no maior número de partes possível; nada do simulador ainda.
- 19/12/2026: autorização permanente para gravar e juntar direto na main; responder em português, curto e direto.
- 19/12/2026: o jogo é em 3D e usa o Godot.
- 19/12/2026: as instruções ficam no Git, separadas do jogo e em arquivos pequenos, para cada conversa ler só o que precisa (economia de tokens).
- 19/12/2026: ajustar tudo, verificar se nada vai dar errado e testar a gravação.
- 19/12/2026: reunir tudo o que foi ajustado e achado de errado no sistema de contas num documento `variascontas` v2.
- 19/12/2026: o usuário só testa se realmente precisar; se algo precisar, ele faz os ajustes finais. O Claude testa tudo o que puder e não pede teste por rotina.

## Como voltar atrás
Ver `docs/regras/recuperacao.md`.

## Estado do projeto
Código: só a cena mínima da 0.1 (câmera, luz, caixa e texto, montados por código). Tecnologia: Godot 4.8 em 3D, GDScript. Para jogar: instalar o Godot 4.8 (versão padrão, não a .NET), abrir `engrenagens/project.godot`, F5.

### Feito
- Sistema de trabalho, GDD v2 e roadmap (23 etapas, cerca de 100 partes), divididos em arquivos pequenos em `docs/` (19/12/2026).
- Verificação geral (19/12/2026): Godot 4.8-stable testado no ambiente de trabalho (baixa, import, check-only, executor de testes, Jolt lido, imagem por Xvfb); gravação testada pelos dois caminhos; regras e roadmap ajustados (ver `docs/regras/mudancas.md`).
- `docs/variascontas-v2.md`: modelo portátil do sistema de várias contas, com armadilhas e correções (19/12/2026).
- Parte 0.1 (19/12/2026): projeto Godot 4.8 em `engrenagens/` (Compatibility, Jolt, pt_BR) com cena principal mínima. Testado: `--import`, `--check-only`, execução sem janela, configuração lida (Jolt, Compatibility, pt_BR) e imagem por software.
- Regra 🔒 “Testes do usuário” no `REGRAS.md` (19/12/2026), a pedido do usuário.

### Próxima etapa
Etapa 0: projeto Godot e testes (`docs/roadmap/etapa-00.md`). Feita: 0.1. Faltam: 0.2 executor de testes; 0.3 `unidades.gd`; 0.4 cena base com câmera orbital e grade; 0.5 laço de simulação em passo fixo com play e pausa.

Teste: a partir da 0.2, ver `docs/regras/testes.md`.

### Pendências e avisos
- Responder as perguntas em aberto do `GDD.md` (nome do jogo, sistema operacional, sandbox ou desafios).
- Rendimentos, orçamento de desempenho e passo de simulação do GDD são estimativas a medir nas etapas 0 e 3.
- Comandos de teste repetidos em outra conta na 0.1 (19/12/2026): download, `--import`, `--check-only`, execução sem janela e imagem funcionaram como no `testes.md`, que não precisou mudar. O executor `rodar.gd` ainda não existe (0.2).
- Gravação testada em 19/12/2026 com `push_files` (`1395557`, `7b9847f`) e com `create_or_update_file` (`9170d6e`): os dois funcionaram. Cada conta nova prova a sua na trava da primeira parte.
- Decisão do usuário: se o conector do GitHub estiver desligado numa conta, a conversa não consegue ler o `REGRAS.md`. Sugestão: acrescentar nas instruções do Projeto a linha “Se não conseguir ler o REGRAS.md, avise na primeira linha e não comece”. (Já incluída no bloco de `docs/variascontas-v2.md`.)
- `docs/variascontas-v2.md` foi montado a partir do sistema atual do repositório (`REGRAS.md`, `docs/regras/`, `mudancas.md`): o `variascontas.md` original não estava acessível na conversa de 19/12/2026 (20h). Se o usuário quiser juntar algo que só está no original, enviar o arquivo.
- Leitura pelo nome da branch pode vir velha: em 19/12/2026 o `PROGRESSO.md` lido com `ref` main veio sem a trava que já estava na `main`; lido pelo hash (`sha`), veio certo. Correção proposta, ainda não aplicada: em `REGRAS.md`, seção 1, pegar o hash da `main` primeiro e ler os três arquivos com esse hash.
- A trava da variascontas v2 parecia de conversa parada, mas a outra conversa ainda estava gravando (commits de 20h13). Antes de assumir uma trava, conferir se a `main` ainda anda.

## Histórico de etapas concluídas
- **Criação do sistema, GDD e roadmap** (19/12/2026), versão web 2D. Commit anterior (para voltar): `10b8e9291e2765be676b3c8aa2162f29b3f69ce6`.
- **Troca para Godot 3D e documentação dividida em `docs/`** (19/12/2026). Commit anterior (para voltar): `dfa2495d24fff3375e3de3dff9b5f08a223bad67`.
- **Verificação geral e ajustes** (19/12/2026). Commit anterior (para voltar): `2106415f6fabf7a62fdd0042ec14e24d04d0ae40`.
- **Documento variascontas v2** (19/12/2026). Commit anterior (para voltar): `2ee53ce08f1713acd2a80f1a4b4a5ae1fb8ebac9`.
- **Etapa 0, parte 0.1: projeto Godot** (19/12/2026). Commit anterior (para voltar): `549c56eda104861cff3a5f7c68d92a961ad3336d`.
