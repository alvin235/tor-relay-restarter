#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
cd "$SCRIPT_DIR"

NEW_v4=$(curl -4 -sf --max-time 10 https://api.ipify.org) || NEW_v4=""
NEW_v6=$(curl -6 -sf --max-time 10 https://api6.ipify.org) || NEW_v6=""

write_atomic() {
    local tmp
    tmp="$(mktemp "${1}.XXXXXX")"
    printf '%s' "$2" > "$tmp" && mv -f "$tmp" "$1"
}

if [[ -f old_v4 && -f old_v6 ]]; then
    OLD_v4=$(< old_v4)
    OLD_v6=$(< old_v6)
else
    write_atomic old_v4 "$NEW_v4"
    write_atomic old_v6 "$NEW_v6"
    exit 0
fi

if [[ ( "$NEW_v4" == "$OLD_v4" && "$NEW_v6" == "$OLD_v6" ) || -z "$NEW_v4" || -z "$NEW_v6" ]]; then
    exit 0
fi

echo "$(date +'%Y %b %d %a %T') IP changed from $OLD_v4-$OLD_v6 to $NEW_v4-$NEW_v6" >> ip.log
/usr/bin/sudo -n /usr/bin/systemctl restart tor

write_atomic old_v4 "$NEW_v4"
write_atomic old_v6 "$NEW_v6"
