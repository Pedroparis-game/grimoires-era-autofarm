#!/bin/sh
# Simula o hub fora do Roblox. Precisa do binario `luau` no PATH (https://github.com/luau-lang/luau/releases).
# Monta: ambiente Roblox simulado + mundo de teste + script (dentro de uma funcao) + testes.
set -e
DIR=$(cd "$(dirname "$0")" && pwd)
OUT=$(mktemp -d)/combined.luau
{ cat "$DIR/prelude.luau" "$DIR/world.luau"; echo "local function SCRIPT()"; cat "$DIR/../src/GrimoiresHub.lua"; echo "end"; cat "$DIR/${1:-tests.luau}"; } > "$OUT"
luau "$OUT"
