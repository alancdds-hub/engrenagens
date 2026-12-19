# Padrão de qualidade e limites técnicos

Ler quando: for medir, otimizar ou decidir tecnologia.

## Padrão de qualidade
- Engrenagem com o número certo de dentes, engrenando visualmente na fase certa.
- Rotação desenhada pelo ângulo real da simulação, nunca “girar X graus por quadro”.
- Todo cálculo físico novo tem teste com resposta analítica (tolerância 0,1%).
- Sem atrito, energia de entrada = energia de saída (erro menor que 0,1% após 10 s simulados).
- Mesma montagem simulada duas vezes dá resultado idêntico.
- Erro nunca congela o jogo nem passa calado: aparece em aviso na tela.
- Todo campo editável aceita unidade digitada, mostra a unidade e tem dica com a fórmula.
- Textos e mensagens em português do Brasil.

## Limites técnicos
- Motor: Godot 4.8-stable (versão padrão, não a .NET; verificada em 19/12/2026), GDScript tipado. Só muda de versão se o usuário pedir. Registrada no `MAPA.md`.
- Renderizador: Compatibility (padrão, roda em mais computadores; revisar depois).
- Física do motor: Jolt (opção do 4.8, ligada em `project.godot` com `3d/physics_engine="Jolt Physics"`; a leitura da configuração foi confirmada, a simulação com Jolt só será testada na etapa 7), só para corpos livres (fase B em diante). Transmissão própria em `scripts/sim/`, em sub-passos de 1/240 s dentro de `_physics_process` (o motor roda a 60 Hz por padrão, ajustar após medir), testável sem tela.
- Orçamento (a medir): 100 engrenagens e 50 outras peças a 60 quadros/s num notebook comum (o usuário confirma jogando); simulação abaixo de 2 ms por quadro com 100 engrenagens (medida em Godot headless).
- Projeto salvo em JSON com número de versão; exportar e importar arquivo; autosave.
- Como o usuário joga: instala o Godot 4.8 (grátis), abre `engrenagens/project.godot` e aperta F5. Executável pronto (Windows ou web) fica para a etapa 22.
- Testes: ver `docs/regras/testes.md`.
