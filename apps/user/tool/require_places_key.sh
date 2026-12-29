#!/bin/sh
set -eu

defines="${1:-}"
IFS=','
for encoded in $defines; do
  case "$(printf '%s' "$encoded" | base64 --decode 2>/dev/null || true)" in
    PLACES_API_KEY=?*) exit 0 ;;
  esac
done
echo "error: PLACES_API_KEY is missing, so the address search would not work. Build with: --dart-define-from-file=env/prod.json" >&2
exit 1
