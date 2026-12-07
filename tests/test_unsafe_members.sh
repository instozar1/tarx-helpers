#!/usr/bin/env bash
set -euo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
TARX="$ROOT/bin/tarx"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

printf 'payload\n' > "$TMP/payload.txt"
if ! tar -P -cf "$TMP/absolute.tar" "$TMP/payload.txt" 2>/dev/null; then
  echo "tar cannot create absolute-member archive; skipping"
  exit 0
fi

if "$TARX" list "$TMP/absolute.tar" >/dev/null 2>&1; then
  echo "absolute member was not rejected" >&2
  exit 1
fi

echo "ok"
