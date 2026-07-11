#!/usr/bin/env bash
set -euo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
TARX="$ROOT/bin/tarx"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

mkdir -p "$TMP/src/sub"
printf 'alpha\n' > "$TMP/src/sub/file.txt"
printf 'beta\n' > "$TMP/src/top.txt"

(
  cd "$TMP/src"
  "$TARX" create "$TMP/archive.tar" sub top.txt
)

"$TARX" list "$TMP/archive.tar" > "$TMP/list.txt"
grep -qx 'sub/file.txt' "$TMP/list.txt"
grep -qx 'top.txt' "$TMP/list.txt"

mkdir -p "$TMP/out"
"$TARX" extract "$TMP/archive.tar" "$TMP/out"
diff -u "$TMP/src/sub/file.txt" "$TMP/out/sub/file.txt"
diff -u "$TMP/src/top.txt" "$TMP/out/top.txt"

(
  cd "$TMP/src"
  "$TARX" --config "$ROOT/config/tarx.toml" --dry-run create "$TMP/dry.tar" sub
)
[[ ! -e "$TMP/dry.tar" ]]

python3 - "$ROOT/config/tarx.toml" <<'PY'
import sys
import tomllib

with open(sys.argv[1], "rb") as handle:
    data = tomllib.load(handle)
assert data["tarx"]["dry_run"] is False
assert data["tarx"]["default_dest"] == "."
PY

if tar -P -cf "$TMP/bad.tar" "$TMP/src/top.txt" 2>/dev/null; then
  if "$TARX" list "$TMP/bad.tar" >/dev/null 2>&1; then
    echo "expected absolute member rejection" >&2
    exit 1
  fi
fi

echo "ok"
