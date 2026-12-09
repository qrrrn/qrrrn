#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="${1:-$ROOT/profile.json}"
OUT_DIR="$ROOT/assets"

command -v jq >/dev/null 2>&1 || { echo "error: jq is required" >&2; exit 1; }
[[ -f "$CONFIG" ]] || { echo "error: config not found: $CONFIG" >&2; exit 1; }

mkdir -p "$OUT_DIR"

USER_TXT="$(jq -r '.user | @html' "$CONFIG")"
HOST_TXT="$(jq -r '.host | @html' "$CONFIG")"
ROW_COUNT="$(jq '.entries | length' "$CONFIG")"
MAX_KEY="$(jq '[.entries[][0] | length] | max // 6' "$CONFIG")"
MAX_VAL="$(jq '[.entries[][1] | length] | max // 20' "$CONFIG")"
(( MAX_KEY < 6 )) && MAX_KEY=6

PAD_X=28
KEY_X=$PAD_X
VAL_X=$(( KEY_X + (MAX_KEY + 3) * 9 ))
WIDTH=$(( VAL_X + MAX_VAL * 9 + PAD_X + 24 ))
(( WIDTH < 580 )) && WIDTH=580

PROMPT_Y=34
HEADER_Y=60
RULE_Y=74
FIRST_ROW_Y=99
ROW_STEP=24
LAST_ROW_Y=$(( FIRST_ROW_Y + (ROW_COUNT - 1) * ROW_STEP ))
SWATCH_Y=$(( LAST_ROW_Y + 22 ))
HEIGHT=$(( SWATCH_Y + 10 + 26 ))

render_svg() {
  local mode="$1" out="$2"
  local bg border rule muted text accent1 accent2
  local -a swatches

  if [[ "$mode" == "dark" ]]; then
    # GitHub Dark surface + Catppuccin Mocha palette
    bg="#161b22" border="#30363d" rule="#262c36"
    muted="#6e7681" text="#e6edf3"
    accent1="#a6e3a1" accent2="#89b4fa"
    swatches=("#45475a" "#f38ba8" "#a6e3a1" "#f9e2af" "#89b4fa" "#cba6f7" "#94e2d5" "#bac2de")
  else
    # GitHub Light surface + Catppuccin Latte palette
    bg="#f6f8fa" border="#d0d7de" rule="#d8dee4"
    muted="#8c959f" text="#1f2328"
    accent1="#40a02b" accent2="#1e66f5"
    swatches=("#acb0be" "#d20f39" "#40a02b" "#df8e1d" "#1e66f5" "#8839ef" "#179299" "#5c5f77")
  fi

  {
    cat <<EOF
<svg viewBox="0 0 $WIDTH $HEIGHT" width="$WIDTH" height="$HEIGHT" xmlns="http://www.w3.org/2000/svg" role="img" aria-label="${USER_TXT}@${HOST_TXT} fastfetch">
  <style>
    .f { font-family: ui-monospace, "JetBrains Mono", "Fira Code", SFMono-Regular, Menlo, Consolas, monospace; font-variant-ligatures: none; font-feature-settings: "liga" 0, "calt" 0; }
  </style>
  <rect x="0.5" y="0.5" width="$((WIDTH - 1))" height="$((HEIGHT - 1))" rx="8" fill="$bg" stroke="$border" />
  <g class="f">
    <text x="$KEY_X" y="$PROMPT_Y" font-size="12" fill="$muted"><tspan fill="$accent1" font-weight="600">$</tspan> fastfetch</text>
    <text x="$KEY_X" y="$HEADER_Y" font-size="15" font-weight="700" fill="$accent1">${USER_TXT}<tspan fill="$muted" font-weight="400">@</tspan><tspan fill="$accent2">${HOST_TXT}</tspan></text>
    <line x1="$PAD_X" y1="$RULE_Y" x2="$((WIDTH - PAD_X))" y2="$RULE_Y" stroke="$rule" stroke-width="1" />
EOF

    local i=0 k v y
    while IFS=$'\t' read -r k v; do
      y=$(( FIRST_ROW_Y + i * ROW_STEP ))
      printf '    <text x="%d" y="%d" font-size="14.5" fill="%s" font-weight="600">%s</text>\n' "$KEY_X" "$y" "$accent2" "$k"
      printf '    <text x="%d" y="%d" font-size="14.5" fill="%s">%s</text>\n' "$VAL_X" "$y" "$text" "$v"
      i=$(( i + 1 ))
    done < <(jq -r '.entries[] | "\(.[0] | @html)\t\(.[1] | @html)"' "$CONFIG")

    printf '    <g transform="translate(%d, %d)">\n' "$KEY_X" "$SWATCH_Y"
    local idx=0 sx
    for c in "${swatches[@]}"; do
      sx=$(( idx * 29 ))
      printf '      <rect x="%d" y="0" width="24" height="10" rx="2.5" fill="%s" />\n' "$sx" "$c"
      idx=$(( idx + 1 ))
    done
    cat <<'EOF'
    </g>
  </g>
</svg>
EOF
  } > "$out"
}

render_svg dark  "$OUT_DIR/fastfetch-dark.svg"
render_svg light "$OUT_DIR/fastfetch-light.svg"
echo "Rendered $OUT_DIR/fastfetch-{dark,light}.svg (${WIDTH}x${HEIGHT}, ${ROW_COUNT} rows)"
