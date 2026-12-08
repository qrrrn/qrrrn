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
ROBOT_Y=$(( HEIGHT / 2 + 4 ))
RULE_Y2=$(( HEIGHT - 26 ))

render_svg() {
  local mode="$1" out="$2"
  local bg border rule muted text accent1 accent2
  local outline body face limb sprout heart clip_id
  local -a swatches

  if [[ "$mode" == "dark" ]]; then
    # GitHub Dark surface + Catppuccin Mocha palette
    bg="#161b22" border="#30363d" rule="#262c36"
    muted="#6e7681" text="#e6edf3"
    accent1="#a6e3a1" accent2="#89b4fa"
    outline="#11111b" body="#a87061" face="#d9b28a" limb="#585b70"
    sprout="#a6e3a1" heart="#f38ba8" clip_id="head-clip-dark"
    swatches=("#45475a" "#f38ba8" "#a6e3a1" "#f9e2af" "#89b4fa" "#cba6f7" "#94e2d5" "#bac2de")
  else
    # GitHub Light surface + Catppuccin Latte palette
    bg="#f6f8fa" border="#d0d7de" rule="#d8dee4"
    muted="#8c959f" text="#1f2328"
    accent1="#40a02b" accent2="#1e66f5"
    outline="#24292f" body="#a26858" face="#d1a67c" limb="#5c5f77"
    sprout="#40a02b" heart="#d20f39" clip_id="head-clip-light"
    swatches=("#acb0be" "#d20f39" "#40a02b" "#df8e1d" "#1e66f5" "#8839ef" "#179299" "#5c5f77")
  fi

  {
    cat <<EOF
<svg viewBox="0 0 $WIDTH $HEIGHT" width="$WIDTH" height="$HEIGHT" xmlns="http://www.w3.org/2000/svg" role="img" aria-label="${USER_TXT}@${HOST_TXT} fastfetch">
  <defs>
    <clipPath id="$clip_id">
      <path d="M -22,-30 Q -24,-30 -24,-33 C -24,-62 -15,-76 0,-76 C 15,-76 24,-62 24,-33 Q 24,-30 22,-30 Z" />
    </clipPath>
  </defs>
  <style>
    .f { font-family: ui-monospace, "JetBrains Mono", "Fira Code", SFMono-Regular, Menlo, Consolas, monospace; }
  </style>
  <rect x="0.5" y="0.5" width="$((WIDTH - 1))" height="$((HEIGHT - 1))" rx="8" fill="$bg" stroke="$border" />
  <g transform="translate(104, $ROBOT_Y)" stroke="$outline" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round">
    <rect x="-15" y="42" width="10" height="16" fill="$limb" />
    <rect x="5" y="42" width="10" height="16" fill="$limb" />
    <line x1="-15" y1="49" x2="-5" y2="49" stroke-width="1.8" />
    <line x1="5" y1="49" x2="15" y2="49" stroke-width="1.8" />
    <path d="M -19,67 C -19,59 -15,56 -10,56 C -5,56 -2,59 -2,67 Z" fill="$body" />
    <path d="M 2,67 C 2,59 5,56 10,56 C 15,56 19,59 19,67 Z" fill="$body" />
    <path d="M -29,-8 C -41,-8 -48,1 -48,14" fill="none" stroke="$outline" stroke-width="12" stroke-linecap="butt" />
    <path d="M -29,-8 C -41,-8 -48,1 -48,14" fill="none" stroke="$limb" stroke-width="7.4" stroke-linecap="butt" />
    <path d="M -39.5,-8.3 L -34.7,-0.9 M -48.6,0.1 L -40.8,4.3 M -51.9,8.0 L -43.1,9.4" fill="none" stroke="$outline" stroke-width="1.8" />
    <path d="M 29,-8 C 41,-8 48,1 48,14" fill="none" stroke="$outline" stroke-width="12" stroke-linecap="butt" />
    <path d="M 29,-8 C 41,-8 48,1 48,14" fill="none" stroke="$limb" stroke-width="7.4" stroke-linecap="butt" />
    <path d="M 39.5,-8.3 L 34.7,-0.9 M 48.6,0.1 L 40.8,4.3 M 51.9,8.0 L 43.1,9.4" fill="none" stroke="$outline" stroke-width="1.8" />
    <path d="M -58,29 L -58,21 C -58,14 -53,11 -48,11 C -43,11 -38,14 -38,21 L -38,29 L -44,29 L -44,23 C -44,20 -46,19 -48,19 C -50,19 -52,20 -52,23 L -52,29 Z" fill="$body" />
    <path d="M 58,29 L 58,21 C 58,14 53,11 48,11 C 43,11 38,14 38,21 L 38,29 L 44,29 L 44,23 C 44,20 46,19 48,19 C 50,19 52,20 52,23 L 52,29 Z" fill="$body" />
    <rect x="-10" y="-30" width="20" height="10" fill="$limb" />
    <line x1="-10" y1="-25" x2="10" y2="-25" stroke-width="1.6" />
    <path d="M 23,-21 C 25,-32 30,-39 38,-43" fill="none" stroke="$sprout" stroke-width="2.4" />
    <path d="M 38,-43 C 31,-45 27,-51 30,-57 C 37,-55 41,-49 38,-43 Z" fill="$sprout" stroke="$outline" stroke-width="1.8" />
    <path d="M 38,-43 C 44,-49 52,-48 55,-42 C 50,-36 42,-37 38,-43 Z" fill="$sprout" stroke="$outline" stroke-width="1.8" />
    <path d="M -28,-21 L 28,-21 C 31,-21 31,4 28,22 C 24,38 14,45 0,45 C -14,45 -24,38 -28,22 C -31,4 -31,-21 -28,-21 Z" fill="$body" />
    <path d="M -6,-8 L 6,-8 Q 8,-8 7,-6 L 1.2,3.5 Q 0,5.5 -1.2,3.5 L -7,-6 Q -8,-8 -6,-8 Z" fill="$heart" stroke-width="2" />
    <path d="M -22,-30 Q -24,-30 -24,-33 C -24,-62 -15,-76 0,-76 C 15,-76 24,-62 24,-33 Q 24,-30 22,-30 Z" fill="$face" stroke="none" />
    <polygon points="-30,-82 30,-82 30,-64.2 -30,-44.8" fill="$body" stroke="none" clip-path="url(#$clip_id)" />
    <path d="M -23.2,-47 L 20,-61" fill="none" stroke="$outline" stroke-width="2.2" />
    <path d="M -22,-30 Q -24,-30 -24,-33 C -24,-62 -15,-76 0,-76 C 15,-76 24,-62 24,-33 Q 24,-30 22,-30 Z" fill="none" />
    <circle cx="-11" cy="-41" r="2.1" fill="$outline" stroke="none" />
    <circle cx="11" cy="-41" r="2.1" fill="$outline" stroke="none" />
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
