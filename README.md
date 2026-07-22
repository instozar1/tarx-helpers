# tarx-helpers

Small bash wrapper around tar for the two things I do constantly: pack a directory and unpack an archive without letting `..` or absolute paths escape.

## Quick start

```sh
git clone https://github.com/instozar1/tarx-helpers.git
cd tarx-helpers
./bin/tarx create backup.tar src config
./bin/tarx list backup.tar
./bin/tarx extract backup.tar /tmp/restore
```

Config defaults live in `config/tarx.toml`:

```toml
[tarx]
dry_run = false
verbose = false
default_dest = "."
```

Use `--config` to point at another file.

## Commands

| command | arguments | notes |
| --- | --- | --- |
| `create` | `ARCHIVE PATH...` | Writes a new archive. Paths must be relative and exist. |
| `list` | `ARCHIVE` | Prints members after safety validation. |
| `extract` | `ARCHIVE [DEST]` | Extracts into `DEST` (default `.`). |

## Flags

| flag | effect |
| --- | --- |
| `--config FILE` | Load TOML defaults before running. |
| `--dry-run` | Print the tar action without touching disk. |
| `-v`, `--verbose` | Print progress lines. |
| `-h`, `--help` | Show usage. |

## Exit codes

| code | meaning |
| --- | --- |
| `0` | command completed |
| `1` | validation or tar failure |
| `2` | usage error |

## Sample

```text
$ ./bin/tarx list backup.tar
src/
src/main.sh
config/
config/tarx.toml
```

Unsafe member example:

```text
$ ./bin/tarx list bad.tar
tarx: unsafe member: ../etc/passwd
```

## Tests

```sh
./tests/test_tarx.sh
```

The test script uses temporary directories, checks create/list/extract, and verifies that an absolute-member archive is rejected.
