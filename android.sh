#!/data/data/com.termux/files/usr/bin/bash
# Find the Wuthering Waves Convene Record URL on Android (Termux + Shizuku).
#
# MIT License, same terms as import.sh. The Client.log decoding comes from
# import.sh (WuWa Tracker; decoder thanks to @RabbyDevs and @kyuxu).
#
# Usage: bash android.sh [path/to/Client.log]
# Reads files and logcat only. Makes no network requests.

set -o pipefail

RISH="${RISH:-$HOME/rish}"
export RISH_APPLICATION_ID="${RISH_APPLICATION_ID:-com.termux}"
URL_RE='https://aki-gm-resources(-oversea)?\.aki-game\.(net|com)/aki/gacha/index\.html#/record[^"[:space:]]*'

die() { echo "ERROR: $*" >&2; exit 1; }

# Run a command as the shell user through Shizuku
# Capture stdout and stderr together: rish has been seen to work this way
priv() {
    local out
    out=$(sh "$RISH" -c "$1" </dev/null 2>&1)
    printf '%s\n' "$out" | tr -d '\r'
}

# Quote a string for the remote shell
quote() { printf "'%s'" "${1//\'/\'\\\'\'}"; }

# Each byte is XORed with 0xA5 (odd low nibble) or 0xEF (even).
# A fixed byte-to-byte map, so plain tr does it without python or perl.
decode() {
    local from="" to="" i key
    for ((i = 0; i < 256; i++)); do
        (( (i & 15) % 2 )) && key=0xA5 || key=0xEF
        from+=$(printf '\\%03o' "$i")
        to+=$(printf '\\%03o' "$((i ^ key))")
    done
    LC_ALL=C tr "$from" "$to"
}

last_url() { LC_ALL=C grep -aEo "$URL_RE" | tail -n 1; }

found() {
    echo "Found in: $2"
    printf '\nConvene Record URL:\n%s\n\n' "$1"
    if command -v termux-clipboard-set >/dev/null &&
        printf '%s' "$1" | timeout 5 termux-clipboard-set; then
        echo "Copied to clipboard."
    else
        echo "Long-press the URL to copy it (install Termux:API for auto copy)."
    fi
    exit 0
}

[[ -f "$RISH" ]] || die "rish not found at $RISH (set RISH=/path/to/rish)"
reply=$(priv 'echo ok')
[[ "$reply" == ok ]] ||
    die "rish check failed, it returned: [$reply]"

if [[ -n "${1:-}" ]]; then
    logs="$1"
else
    echo "Searching for Client.log..."
    # Current log and backups, newest first
    logs=$(priv "ls -1t ${DATA_DIR:-/sdcard/Android/data}/com.kurogame.*/files/UE4Game/Client/Client/Saved/Logs/Client*.log" | grep '^/.*\.log$')
    [[ -n "$logs" ]] || echo "  no log files found"
fi

tmp=$(mktemp) || die "cannot create a temp file"
trap 'rm -f "$tmp"' EXIT

while IFS= read -r log; do
    [[ -n "$log" ]] || continue
    echo "Checking $log"
    # base64 keeps the binary data intact on its way through rish
    priv "base64 $(quote "$log")" | base64 -d >"$tmp" 2>/dev/null
    [[ -s "$tmp" ]] || { echo "  could not read it"; continue; }
    url=$(decode <"$tmp" | last_url)
    [[ -n "$url" ]] || url=$(last_url <"$tmp")
    [[ -n "$url" ]] && found "$url" "$log"
    echo "  no URL in it ($(wc -c <"$tmp") bytes)"
done <<<"$logs"

echo "Checking logcat..."
url=$(priv "logcat -d 2>/dev/null | grep -a 'aki-game'" | last_url)
[[ -n "$url" ]] && found "$url" "logcat"

die "No URL found. Open Convene History in game, go back to Termux, and run this again."
