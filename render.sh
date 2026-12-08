#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="${1:-$ROOT/profile.json}"
OUT_DIR="$ROOT/assets"

command -v jq >/dev/null 2>&1 || { echo "error: jq is required" >&2; exit 1; }
[[ -f "$CONFIG" ]] || { echo "error: config not found: $CONFIG" >&2; exit 1; }

mkdir -p "$OUT_DIR"

# Official NixOS snowflake arm path, centered at (407.3, -715.8)
NIX_ARM='m 309.54892,-710.38827 122.19683,211.67512 -56.15706,0.5268 -32.6236,-56.8692 -32.85645,56.5653 -27.90237,-0.011 -14.29086,-24.6896 46.81047,-80.4901 -33.22946,-57.8256 z'

USER_TXT="$(jq -r '.user | @html' "$CONFIG")"
HOST_TXT="$(jq -r '.host | @html' "$CONFIG")"
ROW_COUNT="$(jq '.entries | length' "$CONFIG")"
MAX_KEY="$(jq '[.entries[][0] | length] | max // 6' "$CONFIG")"
(( MAX_KEY < 6 )) && MAX_KEY=6

WIDTH=680
KEY_X=232
VAL_X=$(( KEY_X + (MAX_KEY + 2) * 9 ))
HEADER_Y=42
DIV_Y=58
FIRST_ROW_Y=82
ROW_STEP=22
LAST_ROW_Y=$(( FIRST_ROW_Y + (ROW_COUNT - 1) * ROW_STEP ))
SWATCH_Y=$(( LAST_ROW_Y + 22 ))
HEIGHT=$(( SWATCH_Y + 10 + 30 ))
(( HEIGHT < 196 )) && HEIGHT=196
CENTER_Y=$(( HEIGHT / 2 ))
RULE_Y2=$(( HEIGHT - 26 ))

render_svg() {
  local mode="$1" out="$2"
  local bg border rule muted text accent1 accent2
  local -a swatches

  if [[ "$mode" == "dark" ]]; then
    # GitHub Dark surface + Catppuccin Mocha accents
    bg="#161b22" border="#30363d" rule="#262c36"
    muted="#6e7681" text="#e6edf3"
    accent1="#a6e3a1" accent2="#89b4fa"
    swatches=("#45475a" "#f38ba8" "#a6e3a1" "#f9e2af" "#89b4fa" "#cba6f7" "#94e2d5" "#bac2de")
  else
    # GitHub Light surface + Catppuccin Latte accents
    bg="#f6f8fa" border="#d0d7de" rule="#d8dee4"
    muted="#8c959f" text="#1f2328"
    accent1="#40a02b" accent2="#1e66f5"
    swatches=("#acb0be" "#d20f39" "#40a02b" "#df8e1d" "#1e66f5" "#8839ef" "#179299" "#5c5f77")
  fi

  {
    cat <<EOF
<svg viewBox="0 0 $WIDTH $HEIGHT" width="$WIDTH" height="$HEIGHT" xmlns="http://www.w3.org/2000/svg" role="img" aria-label="${USER_TXT}@${HOST_TXT} fastfetch">
  <style>
    .f { font-family: ui-monospace, "JetBrains Mono", "Fira Code", SFMono-Regular, Menlo, Consolas, monospace; }
  </style>
  <rect x="0.5" y="0.5" width="$((WIDTH - 1))" height="$((HEIGHT - 1))" rx="8" fill="$bg" stroke="$border" />
  <g transform="translate(106, $CENTER_Y) scale(0.285) translate(-407.3, 715.8)">
    <path d="$NIX_ARM" fill="$accent2" />
    <path d="$NIX_ARM" fill="$accent1" transform="rotate(60, 407.3, -715.8)" />
    <path d="$NIX_ARM" fill="$accent2" transform="rotate(120, 407.3, -715.8)" />
    <path d="$NIX_ARM" fill="$accent1" transform="rotate(180, 407.3, -715.8)" />
    <path d="$NIX_ARM" fill="$accent2" transform="rotate(240, 407.3, -715.8)" />
    <path d="$NIX_ARM" fill="$accent1" transform="rotate(300, 407.3, -715.8)" />
  </g>
  <line x1="208" y1="26" x2="208" y2="$RULE_Y2" stroke="$rule" stroke-width="1" />
  <g class="f" font-size="14">
    <text x="$KEY_X" y="$HEADER_Y" font-weight="700" fill="$accent1">${USER_TXT}<tspan fill="$muted" font-weight="400">@</tspan><tspan fill="$accent2">${HOST_TXT}</tspan></text>
    <text x="$KEY_X" y="$DIV_Y" fill="$border" font-size="12">────────────────────────────</text>
EOF

    local i=0 k v y
    while IFS=$'\t' read -r k v; do
      y=$(( FIRST_ROW_Y + i * ROW_STEP ))
      printf '    <text x="%d" y="%d" fill="%s" font-weight="600">%s</text>\n' "$KEY_X" "$y" "$accent2" "$k"
      printf '    <text x="%d" y="%d" fill="%s">%s</text>\n' "$VAL_X" "$y" "$text" "$v"
      i=$(( i + 1 ))
    done < <(jq -r '.entries[] | "\(.[0] | @html)\t\(.[1] | @html)"' "$CONFIG")

    printf '    <g transform="translate(%d, %d)">\n' "$KEY_X" "$SWATCH_Y"
    local idx=0 sx
    for c in "${swatches[@]}"; do
      sx=$(( idx * 26 ))
      printf '      <rect x="%d" y="0" width="22" height="10" rx="2" fill="%s" />\n' "$sx" "$c"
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
