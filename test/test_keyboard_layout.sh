#!/usr/bin/env bash
# Checks that input.lua defines pl + de(us) and that XKB provides German characters.
set -euo pipefail

config="$(dirname "$0")/../hyprland/.config/hypr/input.lua"
fail() { echo "FAIL: $1" >&2; exit 1; }

# Read the value of an active (not commented out) setting.
setting() { sed -nE "s/^[[:space:]]*$1 = \"([^\"]*)\",.*/\1/p" "$config"; }

layout="$(setting kb_layout)"
variant="$(setting kb_variant)"
options="$(setting kb_options)"
[[ $layout == "pl,de" ]] || fail "kb_layout is '$layout'"
[[ $variant == ",us" ]] || fail "kb_variant is '$variant'"
[[ ,$options, == *,grp:ctrls_toggle,* ]] || fail "layout toggle missing"

keymap="$(xkbcli compile-keymap --layout "$layout" --variant "$variant" --options "$options")"
for symbol in adiaeresis odiaeresis udiaeresis Adiaeresis Odiaeresis Udiaeresis ssharp; do
    grep -qw "$symbol" <<<"$keymap" || fail "keymap lacks $symbol"
done
echo "PASS"
