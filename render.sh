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
KEY_X=248
VAL_X=$(( KEY_X + (MAX_KEY + 2) * 9 ))
ROW_STEP=22
RIGHT_H=$(( 72 + (ROW_COUNT - 1) * ROW_STEP ))
HEIGHT=$(( RIGHT_H + 64 ))
(( HEIGHT < 248 )) && HEIGHT=248

HEADER_Y=$(( (HEIGHT - RIGHT_H) / 2 + 6 ))
DIV_Y=$(( HEADER_Y + 16 ))
FIRST_ROW_Y=$(( DIV_Y + 24 ))
LAST_ROW_Y=$(( FIRST_ROW_Y + (ROW_COUNT - 1) * ROW_STEP ))
SWATCH_Y=$(( LAST_ROW_Y + 22 ))
RULE_Y2=$(( HEIGHT - 26 ))

# 17-row ASCII logo (line step 12px -> 192px baseline span), vertically centered
ASCII_Y0=$(( (HEIGHT - 192) / 2 + 6 ))

render_svg() {
  local mode="$1" out="$2"
  local bg border rule muted text accent1 accent2
  local body face eye limb sprout heart
  local -a swatches

  if [[ "$mode" == "dark" ]]; then
    # GitHub Dark surface + Catppuccin Mocha palette
    bg="#161b22" border="#30363d" rule="#262c36"
    muted="#6e7681" text="#e6edf3"
    accent1="#a6e3a1" accent2="#89b4fa"
    body="#c98878" face="#e5c095" eye=" " limb="#7f849c"
    sprout="#a6e3a1" heart="#f38ba8"
    swatches=("#45475a" "#f38ba8" "#a6e3a1" "#f9e2af" "#89b4fa" "#cba6f7" "#94e2d5" "#bac2de")
  else
    # GitHub Light surface + Catppuccin Latte palette
    bg="#f6f8fa" border="#d0d7de" rule="#d8dee4"
    muted="#8c959f" text="#1f2328"
    accent1="#40a02b" accent2="#1e66f5"
    body="#a25d4c" face="#bd8346" eye='<tspan fill="#1f2328" font-weight="700">o</tspan>' limb="#5c5f77"
    sprout="#40a02b" heart="#d20f39"
    swatches=("#acb0be" "#d20f39" "#40a02b" "#df8e1d" "#1e66f5" "#8839ef" "#179299" "#5c5f77")
  fi

  local -a logo=(
    "           .dMMMb.            "
    "         .dMMMMMMMb.  <tspan fill=\"$sprout\">_   __</tspan>  "
    "         dMMMMMMMP<tspan fill=\"$face\">8b</tspan> <tspan fill=\"$sprout\">( \\ / _)</tspan> "
    "         MMMMP<tspan fill=\"$face\">888888</tspan>  <tspan fill=\"$sprout\">\`\\|/'</tspan>   "
    "         <tspan fill=\"$face\">88${eye}88888${eye}88</tspan>   <tspan fill=\"$sprout\">/</tspan>      "
    "         <tspan fill=\"$face\">'88</tspan><tspan fill=\"$limb\">=====</tspan><tspan fill=\"$face\">88'</tspan>  <tspan fill=\"$sprout\">/</tspan>       "
    "       .dMMM<tspan fill=\"$limb\">=====</tspan>MMMb.        "
    "   <tspan fill=\"$limb\">.===</tspan>MMMMM <tspan fill=\"$heart\">VVV</tspan> MMMMM<tspan fill=\"$limb\">===.</tspan>    "
    "  <tspan fill=\"$limb\">===</tspan>  MMMMMM <tspan fill=\"$heart\">V</tspan> MMMMMM  <tspan fill=\"$limb\">===</tspan>   "
    " <tspan fill=\"$limb\">===</tspan>   MMMMMMMMMMMMMMM   <tspan fill=\"$limb\">===</tspan>  "
    " dMMMb MMMMMMMMMMMMMMM dMMMb  "
    " MM MM  MMMMMMMMMMMMM  MM MM  "
    " '' ''   'MMMMMMMMM'   '' ''  "
    "           'MMMMM'            "
    "          <tspan fill=\"$limb\">===</tspan>   <tspan fill=\"$limb\">===</tspan>           "
    "          <tspan fill=\"$limb\">===</tspan>   <tspan fill=\"$limb\">===</tspan>           "
    "         dMMMb dMMMb          "
  )

  {
    cat <<EOF
<svg viewBox="0 0 $WIDTH $HEIGHT" width="$WIDTH" height="$HEIGHT" xmlns="http://www.w3.org/2000/svg" role="img" aria-label="${USER_TXT}@${HOST_TXT} fastfetch">
  <style>
    .f { font-family: ui-monospace, "JetBrains Mono", "Fira Code", SFMono-Regular, Menlo, Consolas, monospace; font-variant-ligatures: none; font-feature-settings: "liga" 0, "calt" 0; }
    .a { white-space: pre; }
  </style>
  <rect x="0.5" y="0.5" width="$((WIDTH - 1))" height="$((HEIGHT - 1))" rx="8" fill="$bg" stroke="$border" />
  <g class="f a" font-size="11" xml:space="preserve" fill="$body">
EOF

    local li ay
    for (( li=0; li<${#logo[@]}; li++ )); do
      ay=$(( ASCII_Y0 + li * 12 ))
      printf '    <text x="14" y="%d">%s</text>\n' "$ay" "${logo[$li]}"
    done

    cat <<EOF
  </g>
  <line x1="224" y1="26" x2="224" y2="$RULE_Y2" stroke="$rule" stroke-width="1" />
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
