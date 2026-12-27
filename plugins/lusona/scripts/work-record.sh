#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C

usage() {
  printf '%s\n' 'See the bundled work-record reference for commands and arguments'
}

json_string() {
  local value=$1 character index
  printf '"'
  for ((index=0; index<${#value}; index++)); do
    character=${value:index:1}
    case $character in
      '"') printf '\\"' ;;
      '\') printf '\\\\' ;;
      *)
        if [[ $character < ' ' ]]; then
          printf '\\u%04x' "'$character"
        else
          printf '%s' "$character"
        fi ;;
    esac
  done
  printf '"'
}

record_response() {
  printf '{"status":'
  json_string "$1"
  printf ',"path":'
  json_string "$2"
  printf ',"message":'
  json_string "$3"
  printf '}\n'
}

fail() {
  if [[ ${record_json:-0} == 1 ]]; then
    record_response error "${record_path:-}" "$*"
  else
    printf 'work-record: %s\n' "$*" >&2
  fi
  exit 1
}

read_template() {
  local resource_root
  resource_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
  cat "$resource_root/templates/$1.md.template"
}

validate_date() {
  local record_date=$1 year month day days
  [[ $record_date =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] || fail 'Date must be YYYY-MM-DD'
  year=$((10#${record_date:0:4}))
  month=$((10#${record_date:5:2}))
  day=$((10#${record_date:8:2}))
  (( year >= 1 && month >= 1 && month <= 12 )) || fail "Invalid date: $record_date"
  case $month in
    4|6|9|11) days=30 ;;
    2)
      days=28
      if (( year % 400 == 0 || (year % 4 == 0 && year % 100 != 0) )); then days=29; fi ;;
    *) days=31 ;;
  esac
  (( day >= 1 && day <= days )) || fail "Invalid date: $record_date"
}

history_path() {
  local record_date=${1-$(date +%F)} year month day week
  validate_date "$record_date"
  year=$((10#${record_date:0:4}))
  month=$((10#${record_date:5:2}))
  day=$((10#${record_date:8:2}))
  week=$(((day - 1) / 7 + 1))
  printf 'docs/lusona/history/%04d-%02d-week-%02d.md\n' "$year" "$month" "$week"
}

project_root() {
  [[ -d $1 ]] || fail "Project root is not a directory: $1"
  (cd -- "$1" && pwd -P)
}

# Require the on-disk spelling even on case-insensitive filesystems.
inventory_entry_exists() {
  local directory=$1 name=$2 entry
  for entry in "$directory"/*; do
    [[ ${entry##*/} != "$name" ]] || return 0
  done
  return 1
}

inventory_directory() {
  local directory=$1 parent=.
  [[ -e $directory || -L $directory ]] || return 1
  [[ -d $directory && ! -L $directory && -r $directory && -x $directory ]] ||
    fail "Not an accessible non-symlink directory: $directory"
  if [[ $directory == */* ]]; then parent=${directory%/*}; fi
  inventory_entry_exists "$parent" "${directory##*/}" || fail "Noncanonical directory spelling: $directory"
}

validate_inventory_extra() {
  local path=$1 current=. component remaining=$1
  case $path in
    ''|/*|*\\*|[a-zA-Z]:*) fail "Not a normalized project-relative path: $path" ;;
  esac
  case "/$path/" in
    *//*|*/./*|*/../*) fail "Not a normalized project-relative path: $path" ;;
  esac
  shopt -s nocasematch
  case $path in
    docs/lusona/archive|docs/lusona/archive/*|docs/agent/archive|docs/agent/archive/*)
      fail "Archive paths are excluded: $path" ;;
  esac
  shopt -u nocasematch
  while [[ $remaining == */* ]]; do
    component=${remaining%%/*}
    inventory_entry_exists "$current" "$component" || fail "Missing path or incorrect spelling: $path"
    current="$current/$component"
    [[ -d $current && ! -L $current && -r $current && -x $current ]] ||
      fail "Not an accessible non-symlink directory: $current"
    remaining=${remaining#*/}
  done
  inventory_entry_exists "$current" "$remaining" || fail "Missing file or incorrect spelling: $path"
  [[ -f $path && ! -L $path ]] || fail "Not a regular non-symlink file: $path"
}

inventory_paths() {
  local path directory
  while IFS= read -r -d '' path; do
    validate_inventory_extra "$path"
    printf '%s\0' "$path"
  done
  if inventory_directory docs; then
    for directory in docs/lusona docs/agent; do
      if inventory_directory "$directory"; then
        # Prune only immediate reserved directories. Print nonportable directory
        # paths for rejection instead of attempting to descend into them.
        find -P "$directory" \
          -type d \( -ipath "$directory/archive" -o -ipath "$directory/evidence" -o -ipath "$directory/visuals" \) -prune -o \
          -type d -name '*\\*' -print0 -prune -o \
          -type f -name '*.md' -print0 || fail "Could not discover files in $directory"
      fi
    done
  fi
}

inventory_sort_records() {
  local path index
  while IFS= read -r -d '' path; do
    [[ $path != *\\* ]] || fail "Nonportable backslash in record path: $path"
    # Hex keys preserve byte order; both keys and JSON values are single lines.
    # This avoids relying on a sort implementation that supports NUL delimiters.
    for ((index=0; index<${#path}; index++)); do
      printf '%02x' "'${path:index:1}"
    done
    printf '\t'
    json_string "$path"
    printf '\n'
  done
}

inventory_json() {
  local line separator=''
  printf '['
  while IFS= read -r line; do
    printf '%s%s' "$separator" "${line#*$'\t'}"
    separator=,
  done
  printf ']\n'
}

enter_inventory_root() {
  local root=$1
  [[ -d $root ]] || fail "Project root is not a directory: $root"
  [[ $root == /* ]] || root="${PWD%/}/$root"
  [[ $root != *\\* ]] || fail "Nonportable backslash in project root: $root"
  CDPATH= cd -P -- "$root" || fail "Could not enter project root: $root"
  [[ -r . && -x . ]] || fail "Project root is not accessible: $root"
  unset GLOBIGNORE
  shopt -s nullglob dotglob
  shopt -u nocasematch nocaseglob failglob
}

inventory_scan() {
  inventory_paths | inventory_sort_records | sort -u | inventory_json | iconv -f UTF-8 -t UTF-8
}

revision_inventory() (
  local root=$1 path output
  shift
  enter_inventory_root "$root"
  # Buffer the result until traversal, sorting and UTF-8 validation all succeed.
  output=$(for path in "$@"; do printf '%s\0' "$path"; done | inventory_scan) ||
    fail 'Could not produce revision inventory'
  printf '%s\n' "$output"
)

hash_stream() {
  local output digest
  output=$("${hash_command[@]}") || return 1
  digest=${output%% *}
  [[ $digest =~ ^[0-9a-f]{64}$ ]] || return 1
  printf '%s' "$digest"
}

hash_inventory() {
  local path digest separator=''
  printf '['
  while IFS= read -r -d '' path; do
    validate_inventory_extra "$path"
    digest=$(hash_stream < "$path") || fail "Could not hash record: $path"
    printf '%s{"path":' "$separator"
    json_string "$path"
    printf ',"sha256":"%s"}' "$digest"
    separator=,
  done
  printf ']\n'
}

revision_check() (
  local root=$1 review_file=$2 ledger inventory hashes ruling output outstanding jq_version
  local filter=${BASH_SOURCE[0]} filter_directory=.
  local -a hash_command
  jq_version=$(jq --version 2>/dev/null) || fail 'revision-check requires jq 1.6 or newer'
  [[ $jq_version =~ ^jq-([0-9]+)\.([0-9]+) ]] ||
    fail 'revision-check requires jq 1.6 or newer'
  (( 10#${BASH_REMATCH[1]} > 1 || (10#${BASH_REMATCH[1]} == 1 && 10#${BASH_REMATCH[2]} >= 6) )) ||
    fail 'revision-check requires jq 1.6 or newer'
  if command -v sha256sum >/dev/null; then
    hash_command=(sha256sum)
  elif command -v shasum >/dev/null; then
    hash_command=(shasum -a 256)
  else
    fail 'revision-check requires sha256sum or shasum'
  fi
  if [[ $filter == */* ]]; then filter_directory=${filter%/*}; fi
  [[ $filter_directory == /* ]] || filter_directory="${PWD%/}/$filter_directory"
  filter="$filter_directory/revision-check.jq"
  enter_inventory_root "$root"
  printf '%s' "$review_file" | iconv -f UTF-8 -t UTF-8 >/dev/null ||
    fail 'Review file path is not valid UTF-8'
  [[ $review_file == *.json ]] || fail "Review file must end in .json: $review_file"
  validate_inventory_extra "$review_file"
  # Read the ledger once. Pass only validated contract paths to discovery.
  ledger=$(iconv -f UTF-8 -t UTF-8 < "$review_file" |
    jq -Rsc -e --arg mode validate --arg value "$review_file" -f "$filter") ||
    fail "Invalid revision review: $review_file"
  ruling=$(printf '%s\n' "$ledger" |
    jq -j '[.id, .previous, .direction, .authority] | join("\u0000")' | hash_stream) ||
    fail 'Could not hash revision ruling'
  inventory=$(printf '%s\n' "$ledger" | jq -j '.contracts[] + "\u0000"' | inventory_scan) ||
    fail 'Could not produce revision inventory'
  # Never hash a path supplied by a saved review entry.
  hashes=$(printf '%s\n' "$inventory" | jq -j '.[] + "\u0000"' | hash_inventory) ||
    fail 'Could not inspect revision inventory'
  output=$(printf '%s\n%s\n' "$ledger" "$hashes" |
    jq -sce --arg mode compare --arg value "$ruling" -f "$filter") ||
    fail 'Could not compare revision review'
  outstanding=$(printf '%s\n' "$output" | jq -e '.outstanding | length') ||
    fail 'Could not count outstanding reviews'
  printf '%s\n' "$output"
  if (( outstanding > 0 )); then exit 2; fi
)

next_sequence() {
  local kind=$1 root directory file name number previous maximum=0
  local -a directories seen_names=() seen_directories=()
  root=$(project_root "$2")
  if [[ $kind == adr ]]; then
    directories=("$root/docs/lusona/adr")
  else
    directories=("$root/docs/lusona/specs" "$root/docs/lusona/plans")
  fi
  for directory in "${directories[@]}"; do
    [[ ! -e $directory || -d $directory ]] || fail "Not a directory: $directory"
    for file in "$directory"/*.md; do
      [[ -e $file || -L $file ]] || continue
      name=${file##*/}
      [[ $name != README.md ]] || continue
      if [[ $name =~ ^[0-9]{8}-[a-z0-9]+(-[a-z0-9]+)*\.md$ ]]; then
        validate_date "${name:0:4}-${name:4:2}-${name:6:2}"
        [[ -f $file && ! -L $file ]] || fail "Not a regular non-symlink record: $file"
        continue
      fi
      if [[ ! $name =~ ^[0-9]{4}-[a-z0-9]+(-[a-z0-9]+)*\.md$ ]]; then
        if [[ $kind == change && ! $name =~ ^[0-9] ]]; then continue; fi
        fail "Malformed $kind filename: $file"
      fi
      [[ -f $file && ! -L $file ]] || fail "Not a regular non-symlink record: $file"
      number=$((10#${name:0:4}))
      (( number > 0 )) || fail "Sequence must start at 0001: $file"
      if [[ $kind == change && $name =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}(-|\.md$) ]]; then
        fail "Date-prefixed change filename is not a sequence: $file"
      fi
      previous=${seen_names[number]-}
      if [[ -n $previous ]]; then
        [[ $kind == change && $previous == "$name" && ${seen_directories[number]} != "$directory" ]] ||
          fail "Duplicate sequence ${name:0:4}: $previous and $file"
      fi
      seen_names[number]=$name
      seen_directories[number]=$directory
      if (( number > maximum )); then maximum=$number; fi
    done
  done
  (( maximum < 9999 )) || fail 'Sequence exhausted at 9999'
  printf '%04d\n' "$((maximum + 1))"
}

create_record() {
  local kind=$1 root slug=$3 record_date=${4-$(date +%F)} directory template identifier destination result=0
  [[ -d $2 ]] || fail "Project root is not a directory: $2"
  root=$(cd -- "$2" 2>/dev/null && pwd -P) || fail "Could not resolve project root: $2"
  [[ $slug =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]] || fail 'Slug must contain lowercase ASCII letters/digits separated by single hyphens'
  validate_date "$record_date"
  identifier="${record_date//-/}-$slug"
  if [[ $kind == change ]]; then
    directory=specs
    template=$(read_template spec) || fail 'Could not read spec template'
    template=${template//<change-id>/$identifier}
  else
    directory=adr
    template=$(read_template adr) || fail 'Could not read ADR template'
    template=${template//<decision-id>/$identifier}
  fi
  template=${template//<YYYY-MM-DD>/$record_date}
  destination="$root/docs/lusona/$directory/$identifier.md"
  record_path=$destination
  if [[ -e $destination || -L $destination ]]; then
    record_response conflict "$destination" 'Path exists; inspect the record or choose a more specific functional slug'
    exit 3
  fi
  mkdir -p -- "${destination%/*}" 2>/dev/null || fail "Could not create record directory: ${destination%/*}"
  (
    set -o noclobber
    exec 3> "$destination" || exit 3
    trap 'rm -f -- "$destination"' EXIT
    printf '%s\n' "$template" >&3 || exit 1
    trap - EXIT
  ) 2>/dev/null || result=$?
  if [[ $result -eq 3 ]]; then
    if [[ -e $destination || -L $destination ]]; then
      record_response conflict "$destination" 'Path exists; inspect the record or choose a more specific functional slug'
      exit 3
    fi
    fail "Could not create: $destination"
  elif [[ $result -ne 0 ]]; then
    fail "Could not write record; inspect and remove any incomplete output before retrying: $destination"
  fi
  record_response created "$destination" 'Record created; fill the title and relevant template sections'
}

stamp_header() (
  local file=$1 record_date=${2-$(date +%F)} line newline
  local created='' updated='' created_count=0 updated_count=0 temporary
  [[ -f $file && ! -L $file ]] || fail "Not a regular non-symlink file: $file"
  validate_date "$record_date"
  while IFS= read -r line || [[ -n $line ]]; do
    case $line in
      Created:*) created_count=$((created_count + 1)); created=${line#Created: } ;;
      Updated:*) updated_count=$((updated_count + 1)); updated=${line#Updated: } ;;
    esac
  done < "$file"
  [[ $created_count -eq 1 && $updated_count -eq 1 ]] || fail 'Header requires exactly one Created: and one Updated: field'
  if [[ $created == '<YYYY-MM-DD>' ]]; then created=$record_date; else validate_date "$created"; fi
  [[ ! $record_date < $created ]] || fail 'Stamp date precedes Created date'
  if [[ $updated != '<YYYY-MM-DD>' ]]; then
    validate_date "$updated"
    [[ ! $updated < $created ]] || fail 'Updated date precedes Created date'
    [[ ! $record_date < $updated ]] || fail 'Stamp date precedes current Updated date'
  fi
  temporary=$(mktemp "${file}.stamp.XXXXXX") || fail 'Could not create temporary header file'
  trap 'rm -f -- "$temporary"' EXIT
  cp -p -- "$file" "$temporary"
  while :; do
    newline=''
    if IFS= read -r line; then newline=$'\n'; elif [[ -z $line ]]; then break; fi
    case $line in
      Created:*) line="Created: $created" ;;
      Updated:*) line="Updated: $record_date" ;;
    esac
    printf '%s%s' "$line" "$newline"
    [[ -n $newline ]] || break
  done < "$file" > "$temporary"
  mv -- "$temporary" "$file"
)

initialize() {
  local destination=$1 heading=$2
  [[ ! -L $destination ]] || fail "Refusing symlink: $destination"
  if [[ -e $destination ]]; then
    [[ -f $destination ]] || fail "Not a regular file: $destination"
  else
    mkdir -p -- "${destination%/*}"
    (set -o noclobber; printf '%s\n' "$heading" > "$destination") || fail "Could not create: $destination"
  fi
  printf '%s\n' "$destination"
}

[[ $# -ge 1 ]] || { usage >&2; exit 1; }
command_name=$1
shift
case $command_name in
  -h|--help|help) usage ;;
  context)
    script_directory=.
    [[ ${BASH_SOURCE[0]} != */* ]] || script_directory=${BASH_SOURCE[0]%/*}
    source -- "$script_directory/work-context.sh"
    context_main "$@"
    ;;
  slug)
    [[ $# -eq 1 ]] || fail 'slug requires one quoted title'
    slug=$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9][^a-z0-9]*/-/g; s/^-//; s/-$//')
    slug=$(printf '%s' "$slug" | tr '\n' '-' | sed 's/--*/-/g; s/^-//; s/-$//')
    [[ -n $slug ]] || fail 'Title must contain an ASCII letter or digit'
    printf '%s\n' "$slug"
    ;;
  history-path)
    [[ $# -le 1 ]] || fail 'history-path accepts at most one date'
    history_path "$@"
    ;;
  init-history)
    [[ $# -ge 1 && $# -le 2 ]] || fail 'init-history requires a project root and optional date'
    relative=$(history_path "${@:2}")
    root=$(project_root "$1")
    period=${relative##*/}
    template=$(read_template history)
    initialize "$root/$relative" "${template//\{\{period\}\}/${period%.md}}"
    ;;
  init-notes)
    [[ $# -eq 2 ]] || fail 'init-notes requires a project root and existing item slug'
    [[ $2 =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]] || fail 'Slug must contain lowercase ASCII letters/digits separated by single hyphens'
    root=$(project_root "$1")
    template=$(read_template notes)
    initialize "$root/docs/lusona/notes/$2.md" "${template//\{\{slug\}\}/$2}"
    ;;
  init-queue)
    [[ $# -eq 1 ]] || fail 'init-queue requires a project root'
    root=$(project_root "$1")
    template=$(read_template work)
    initialize "$root/docs/lusona/work.md" "$template"
    ;;
  init-change|init-adr)
    record_json=1
    [[ $# -ge 2 && $# -le 3 ]] || fail "$command_name requires a project root, functional slug, and optional date"
    create_record "${command_name#init-}" "$@"
    ;;
  next-adr|next-change)
    [[ $# -eq 1 ]] || fail "$command_name requires one project root"
    next_sequence "${command_name#next-}" "$1"
    ;;
  revision-inventory)
    [[ $# -ge 1 ]] || fail 'revision-inventory requires a project root and optional contract file paths'
    revision_inventory "$@"
    ;;
  revision-check)
    [[ $# -eq 2 ]] || fail 'revision-check requires a project root and review file'
    revision_check "$@"
    ;;
  stamp-header)
    [[ $# -ge 1 && $# -le 2 ]] || fail 'stamp-header requires a file and optional date'
    stamp_header "$@"
    ;;
  *) usage >&2; fail "Unknown command: $command_name" ;;
esac
