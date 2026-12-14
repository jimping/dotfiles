#!/bin/bash
#
# Spielt ein Backup von secrets-backup.sh zurück.
#   secrets-restore.sh [--to <ordner>] [<datei.tar.gz.age>]
# Ohne Datei wird das neueste Backup aus iCloud Drive genommen, ohne --to
# landet alles im Home-Verzeichnis. Fragt nach dem privaten Schlüssel (1Password).

set -euo pipefail
umask 077

DEST="${SECRETS_DIR:-$HOME/Library/Mobile Documents/com~apple~CloudDocs/Mac-Secrets}"
TARGET="$HOME"
if [ "${1:-}" = "--to" ]; then
    TARGET="${2:?Ordner fehlt}"
    shift 2
fi

command -v age >/dev/null || { echo "age fehlt: brew install age" >&2; exit 1; }

file="${1:-}"
if [ -z "$file" ]; then
    for f in "$DEST"/secrets-*.tar.gz.age; do [ -e "$f" ] && file="$f"; done
fi
[ -f "$file" ] || { echo "Kein Backup gefunden in $DEST (iCloud schon synchronisiert?)" >&2; exit 1; }
echo "Backup: $file"

read -rsp 'Privater Schlüssel (AGE-SECRET-KEY-…): ' key
echo
decrypt() { age -d -i <(printf '%s\n' "$key") "$file"; }

list="$(decrypt | tar tzf -)"
echo "$list"
overwrite="$(while IFS= read -r f; do if [ -f "$TARGET/$f" ]; then echo "  $f"; fi; done <<<"$list")"
[ -z "$overwrite" ] || printf '\nÜberschreibt vorhandene Dateien in %s:\n%s\n' "$TARGET" "$overwrite"

read -rp "Nach $TARGET entpacken? (y/n) " reply
[[ $reply =~ ^[Yy]$ ]] || exit 0
mkdir -p "$TARGET"
decrypt | tar xpzf - -C "$TARGET"
echo "Fertig."
