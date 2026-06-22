# shellcheck shell=bash
# Shared helpers for bin/tarx. Sourced by the entry point.

die() { printf 'tarx: %s\n' "$*" >&2; exit 1; }

info() {
  if [[ ${VERBOSE:-false} == true ]]; then
    printf '%s\n' "$*"
  fi
}

is_safe_member() {
  local p=$1
  [[ -n $p ]] || return 1
  while [[ $p == ./* ]]; do p=${p#./}; done
  [[ -n $p ]] || return 1
  [[ $p != /* ]] || return 1
  case "$p" in
    ..|../*|*/../*|*/..) return 1 ;;
    *//*) return 1 ;;
    */./*|*/.) return 1 ;;
  esac
  return 0
}

assert_safe_archive() {
  local archive=$1
  local member
  [[ -f $archive ]] || die "archive not found: $archive"
  while IFS= read -r member; do
    is_safe_member "$member" || die "unsafe member: $member"
  done < <(tar -tf "$archive")
}

list_archive() {
  local archive=$1
  local member
  assert_safe_archive "$archive"
  while IFS= read -r member; do
    printf '%s\n' "$member"
  done < <(tar -tf "$archive")
}

create_archive() {
  local archive=$1
  shift
  local -a paths=("$@")
  local p
  [[ ${#paths[@]} -gt 0 ]] || die "no paths given"
  [[ $archive != -* ]] || die "archive name may not start with -"
  for p in "${paths[@]}"; do
    is_safe_member "$p" || die "unsafe path: $p"
    [[ -e $p ]] || die "path not found: $p"
  done
  if [[ ${DRY_RUN:-false} == true ]]; then
    printf 'tar -cf %q' "$archive"
    printf ' %q' "${paths[@]}"
    printf '\n'
    return 0
  fi
  tar -cf "$archive" "${paths[@]}"
  info "wrote $archive"
}

extract_archive() {
  local archive=$1
  local dest=$2
  assert_safe_archive "$archive"
  if [[ ${DRY_RUN:-false} == true ]]; then
    printf 'extract %q to %q\n' "$archive" "$dest"
    return 0
  fi
  mkdir -p -- "$dest"
  tar -xf "$archive" -C "$dest"
  info "extracted $archive to $dest"
}

load_config() {
  local file=$1
  local line key value
  [[ -f $file ]] || die "config not found: $file"
  while IFS= read -r line || [[ -n $line ]]; do
    line=${line%%#*}
    line=${line#"${line%%[![:space:]]*}"}
    line=${line%"${line##*[![:space:]]}"}
    [[ -n $line ]] || continue
    if [[ $line =~ ^([A-Za-z_][A-Za-z0-9_]*)[[:space:]]*=[[:space:]]*(.+)$ ]]; then
      key=${BASH_REMATCH[1]}
      value=${BASH_REMATCH[2]}
      value=${value%"${value##*[![:space:]]}"}
      value=$(printf '%s' "$value" | tr -d '"')
      case "$key" in
        dry_run)
          [[ $value == true || $value == false ]] || die "dry_run must be true or false"
          DRY_RUN=$value
          ;;
        verbose)
          [[ $value == true || $value == false ]] || die "verbose must be true or false"
          VERBOSE=$value
          ;;
        default_dest)
          DEFAULT_DEST=$value
          ;;
      esac
    fi
  done < "$file"
}
