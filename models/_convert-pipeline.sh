#!/bin/bash
set -e
ZIP="$1"; INNER="$2"; OUT="$3"; RATIO="${4:-0.2}"; TEX="${5:-1024}"
W=/tmp/ecoassets; bin="$W/node_modules/.bin/gltf-transform"
rm -rf "$W/work" && mkdir -p "$W/work"
unzip -o -j "$ZIP" "$INNER" -d "$W/work" >/dev/null 2>&1 || { echo "  unzip FAIL"; exit 1; }
OBJ=$(ls "$W"/work/*.obj 2>/dev/null | head -1)
[ -z "$OBJ" ] && { echo "  no OBJ"; exit 1; }
echo "  OBJ $(du -h "$OBJ"|cut -f1)"
node -e "require('$W/node_modules/obj2gltf')(process.argv[1],{binary:true}).then(b=>require('fs').writeFileSync('$W/work/raw.glb',b)).catch(e=>{console.error(e.message);process.exit(1)})" "$OBJ" || { echo "  obj2gltf FAIL"; exit 1; }
"$bin" weld "$W/work/raw.glb" "$W/work/a.glb" >/dev/null 2>&1 || cp "$W/work/raw.glb" "$W/work/a.glb"
"$bin" simplify "$W/work/a.glb" "$W/work/b.glb" --ratio "$RATIO" --error 0.02 >/dev/null 2>&1 || cp "$W/work/a.glb" "$W/work/b.glb"
"$bin" resize "$W/work/b.glb" "$W/work/c.glb" --width "$TEX" --height "$TEX" >/dev/null 2>&1 || cp "$W/work/b.glb" "$W/work/c.glb"
"$bin" webp "$W/work/c.glb" "$W/work/d.glb" --quality 80 >/dev/null 2>&1 || cp "$W/work/c.glb" "$W/work/d.glb"
"$bin" meshopt "$W/work/d.glb" "$OUT" >/dev/null 2>&1 || cp "$W/work/d.glb" "$OUT"
echo "  -> $(basename "$OUT") $(du -h "$OUT"|cut -f1)"
