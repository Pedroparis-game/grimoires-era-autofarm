#!/bin/sh
# Simula o hub fora do Roblox. Precisa do binario `luau` no PATH (https://github.com/luau-lang/luau/releases).
# Monta: ambiente Roblox simulado + mundo de teste + script (dentro de uma funcao) + testes.
# Sem argumento roda todos; com o nome de um arquivo, so ele.
set -e
DIR=$(cd "$(dirname "$0")" && pwd)
OUT=$(mktemp -d)/combined.luau
for TEST in ${1:-tests.luau mission.luau dialog.luau fight.luau act.luau hold.luau boss.luau afk.luau chamber.luau prize.luau broom.luau bosswait.luau talk.luau foe.luau dungeon.luau worldboss.luau mine.luau eco.luau gift.luau alias.luau}; do
    { cat "$DIR/prelude.luau" "$DIR/world.luau"; echo "local function SCRIPT()"; cat "$DIR/../src/GrimoiresHub.lua"; echo "end"; cat "$DIR/$TEST"; } > "$OUT"
    luau "$OUT"
done
