#!/usr/bin/env bash
# Roda todos os testes do projeto (parte 0.2): importar, checar sintaxe de cada script e rodar os checks.
# Uso: bash engrenagens/teste/checar.sh   (variável GODOT = caminho do executável; ver docs/regras/testes.md)
G="${GODOT:-/home/claude/godot/Godot_v4.8-stable_linux.x86_64}"
cd "$(dirname "$0")/.." || exit 1
falhou=0

echo "== importar =="
timeout 120 "$G" --headless --path . --import >/dev/null 2>&1 || { echo "FALHA --import"; falhou=1; }

echo "== sintaxe e tipos (--check-only) =="
for f in $(find scripts teste -name '*.gd' 2>/dev/null | sort); do
	if timeout 60 "$G" --headless --path . --check-only --script "res://$f" >/dev/null 2>&1; then
		echo "ok    $f"
	else
		echo "FALHA $f"
		falhou=1
	fi
done

echo "== checks =="
# O rodar.gd diz "ok" mesmo quando o check dá SCRIPT ERROR (método inexistente): por isso a saída é lida aqui.
saida=$(timeout 60 "$G" --headless --path . --script res://teste/rodar.gd 2>&1)
codigo=$?
printf '%s\n' "$saida" | grep -v '^ALSA lib'
[ "$codigo" -eq 0 ] || falhou=1
if printf '%s\n' "$saida" | grep -qE 'SCRIPT ERROR|Parse Error'; then
	echo "FALHA erro de script na saida dos checks (ver SCRIPT ERROR acima)"
	falhou=1
fi

if [ "$falhou" -eq 0 ]; then echo "TUDO OK"; else echo "HOUVE FALHAS"; fi
exit "$falhou"
