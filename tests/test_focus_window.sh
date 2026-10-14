#!/bin/sh
# Summoning Mail must focus its own window wherever it is, and nothing else.
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
script="$root/scripts/focus-window.sh"
fail() { printf 'test_focus_window.sh: %s\n' "$1" >&2; exit 1; }

[ -x "$script" ] || fail "scripts/focus-window.sh must be executable"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/bin"
cat >"$tmp/bin/hyprctl" <<'STUB'
#!/bin/sh
case "$1" in
  clients) cat "$HYPRCTL_CLIENTS" ;;
  dispatch) shift; printf '%s\n' "$*" >>"$HYPRCTL_LOG" ;;
esac
STUB
chmod 755 "$tmp/bin/hyprctl"

run() {
  : >"$tmp/log"
  PATH="$tmp/bin:$PATH" HYPRCTL_CLIENTS="$tmp/clients.json" HYPRCTL_LOG="$tmp/log" \
    MAITRI_MAIL_FOCUS_ATTEMPTS=2 MAITRI_MAIL_FOCUS_DELAY=0.01 sh "$script"
}

cat >"$tmp/clients.json" <<'JSON'
[
  {"class": "org.quickshell", "title": "Settings", "address": "0xother"},
  {"class": "thunderbird", "title": "Mail", "address": "0xthunder"},
  {"class": "org.quickshell", "title": "Mail", "address": "0xmail"}
]
JSON
run
[ "$(cat "$tmp/log")" = 'hl.dsp.focus({ window = "address:0xmail" })' ] \
  || fail "must focus only the Mail window, got: $(cat "$tmp/log")"

cat >"$tmp/clients.json" <<'JSON'
[
  {"class": "org.quickshell", "title": "Settings", "address": "0xother"},
  {"class": "thunderbird", "title": "Mail", "address": "0xthunder"}
]
JSON
run
[ ! -s "$tmp/log" ] || fail "with no Mail window nothing may be focused, got: $(cat "$tmp/log")"

printf 'test_focus_window.sh ok\n'
