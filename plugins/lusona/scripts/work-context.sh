# Native reader for work-record.sh context. LC_ALL=C makes string offsets bytes.
# The command has exclusive use of this shell. Predicates return nonzero normally,
# and Bash 3.2 treats empty arrays as unbound under nounset.
set +eu
set -f
shopt -u nocasematch
# Older compatibility modes can consume a backslash in JSON replacements.
# Bash versions without this option already use literal replacements.
shopt -u patsub_replacement 2>/dev/null || :
IFS=$'\n'

# Unicode whitespace used by Markdown trimming and selector validation.
space=$'([ \t\n\v\f\r]|\xc2\xa0|\xe1\x9a\x80|\xe2\x80[\x80-\x8a\xa8\xa9\xaf]|\xe2\x81\x9f|\xe3\x80\x80|\xef\xbb\xbf)'
ascii_control=$'[\x01-\x1f\x7f\xff]'
cell_control=$'[\x01-\x1f\xff]'
high_byte=$'[\x80-\xff]'
line_break=$'(\r|\xe2\x80[\xa8\xa9])'
continuation=$'[\x80-\xbf]'
two_bytes=$'[\xc2-\xdf]'
three_bytes=$'(\xe0[\xa0-\xbf]|[\xe1-\xec\xee-\xef][\x80-\xbf]|\xed[\x80-\x9f])'
four_bytes=$'(\xf0[\x90-\xbf]|[\xf1-\xf3][\x80-\xbf]|\xf4[\x80-\x8f])'
utf8='^('$'[\x01-\x7f]'"|$two_bytes$continuation|$three_bytes$continuation|$four_bytes$continuation$continuation)*$"

trim() {
  result=$1
  [[ $result =~ ^$space+ ]] && result=${result:"${#BASH_REMATCH[0]}"}
  [[ $result =~ $space+$ ]] && result=${result:0:${#result}-${#BASH_REMATCH[0]}}
  return 0
}

# Load Unicode categories only when a selector or classified field uses non-ASCII.
# The bundled table contains pairs of range boundaries as decimal differences.
load_categories() {
  local category previous='' values delta boundary=128
  local IFS=' '
  local data_file=${script_directory?}/work-context-unicode.txt
  local numbers='^[0-9]+( [0-9]+)*$'
  while read -r category values; do
    case $category in
      word|mark|format) ;;
      '#') continue ;;
      *) return 1 ;;
    esac
    [[ $values =~ $numbers ]] || return 1
    if [[ $category != "$previous" ]]; then previous=$category; boundary=128; fi
    for delta in $values; do
      boundary=$((boundary + 10#$delta))
      case $category in
        word) word_bounds+=("$boundary") ;;
        mark) mark_bounds+=("$boundary") ;;
        format) format_bounds+=("$boundary") ;;
      esac
    done
  done < "$data_file"
  (( ${#word_bounds[@]} && ${#mark_bounds[@]} && ${#format_bounds[@]} ))
}

# Look up a numeric code point in sorted Unicode category boundaries. The table
# name is a constant from the caller. Odd insertion positions are inside a range.
in_category() {
  local cp=$1 table=$2 lo=0 hi mid entry
  if (( ! ${#word_bounds[@]} )); then
    if ! load_categories; then printf '%s\n' 'Could not read the bundled Unicode character data.' >&2; exit 1; fi
  fi
  case $table in
    word_bounds) hi=${#word_bounds[@]} ;;
    mark_bounds) hi=${#mark_bounds[@]} ;;
    format_bounds) hi=${#format_bounds[@]} ;;
  esac
  while (( lo < hi )); do
    mid=$(( (lo + hi) / 2 ))
    entry="${table}[$mid]"
    if (( cp < ${!entry} )); then hi=$mid; else lo=$((mid + 1)); fi
  done
  (( lo % 2 ))
}

# Decode one already validated UTF-8 character (including escaped JSON surrogates).
codepoint() {
  local input=$1 b i
  printf -v cp '%d' "'${input:0:1}"
  if (( cp < 128 )); then width=1; return; fi
  if (( cp < 224 )); then width=2; cp=$((cp & 31))
  elif (( cp < 240 )); then width=3; cp=$((cp & 15))
  else width=4; cp=$((cp & 7)); fi
  for ((i=1; i<width; i++)); do
    printf -v b '%d' "'${input:i:1}"
    cp=$(( (cp << 6) | (b & 63) ))
  done
}

valid_name() {
  local value=$1 cp width
  [[ -n $value && ! $value =~ $ascii_control ]] || return 1
  [[ ! $value =~ ^$space && ! $value =~ $space$ ]] || return 1
  while [[ $value =~ $high_byte ]]; do
    value=${value#*"${BASH_REMATCH[0]}"}
    value=${BASH_REMATCH[0]}$value
    codepoint "$value"
    (( cp < 128 || cp > 159 )) && ! in_category "$cp" format_bounds || return 1
    value=${value:width}
  done
  return 0
}

# ID characters are Unicode letters, marks or numbers, plus ASCII period, underscore and hyphen. Record
# basenames also allow an interior space and require a letter, number, _ or - first.
valid_word() {
  local value=$1 path_mode=$2 index=0 cp width first=true ascii_run='^[A-Za-z0-9_.-]+'
  [[ -n $value ]] || return 1
  if [[ $path_mode == path ]]; then
    [[ $value != [' .']* ]] || return 1
    ascii_run='^[A-Za-z0-9_. -]+'
  fi
  while (( index < ${#value} )); do
    if [[ ${value:index} =~ $ascii_run ]]; then
      index=$((index + ${#BASH_REMATCH[0]}))
    else
      codepoint "${value:index}"
      (( cp >= 128 )) && in_category "$cp" word_bounds || return 1
      if [[ $path_mode == path && $first == true ]] && in_category "$cp" mark_bounds; then return 1; fi
      index=$((index + width))
    fi
    first=false
  done
}

record_path() {
  local directory=${1%%/*} base=${1#*/} device='^(con|prn|aux|nul|com[1-9]|lpt[1-9]|(com|lpt)(¹|²|³))'
  case $directory in specs|notes|plans|batches|adr) ;; *) return 1 ;; esac
  [[ $base == *.md && $base != */* ]] && valid_word "${base%.md}" path || return 1
  shopt -s nocasematch
  [[ $base =~ $device$space*\. ]]
  local reserved=$?
  shopt -u nocasematch
  (( reserved != 0 ))
}

# Data files are UTF-8. Bash strings cannot contain NUL. Keep it as byte FF,
# which can never occur in valid input and is escaped again when emitting JSON.
read_source_fd() {
  local chunk terminated
  source_text=''
  while :; do
    IFS= read -r -d '' chunk <&8
    terminated=$?
    if [[ $chunk =~ $high_byte && ! $chunk =~ $utf8 ]]; then return 1; fi
    source_text+=$chunk
    (( terminated == 0 )) || break
    source_text+=$'\xff'
  done
  source_text=${source_text#$'\xef\xbb\xbf'}
  source_text=${source_text//$'\r\n'/$'\n'}
}

# Check each component and the open file. All supported Bash hosts have /dev/fd.
# Return 2 only for a missing path (the product brief is optional).
check_path() {
  local rest=${1#/} current='' part
  while [[ $rest == */* ]]; do
    part=${rest%%/*}; rest=${rest#*/}
    [[ -n $part && $part != . ]] || continue
    current+=/$part
    [[ ! -L $current ]] || return 1
    [[ -e $current ]] || return 2
    [[ -d $current && -x $current ]] || return 1
  done
  [[ ! -L $1 ]] || return 1
  [[ -e $1 ]] || return 2
  [[ -f $1 ]]
}

read_source() {
  local file="$root/docs/lusona/$1" status
  check_path "$file" || return $?
  { exec 8< "$file"; } 2>/dev/null || return 1
  if check_path "$file" && [[ -f /dev/fd/8 && $file -ef /dev/fd/8 ]]; then
    read_source_fd
    status=$?
  else
    status=1
  fi
  exec 8<&-
  return "$status"
}

# Validated names exclude line breaks. A trailing LF delimits each set member.
# IFS is LF and globbing is disabled when iterating these lists.
contains() {
  [[ $'\n'$1 == *$'\n'"$2"$'\n'* ]]
}

add_unique() {
  local target=$1 existing=${!1}
  contains "$existing" "$2" || printf -v "$target" '%s%s\n' "$existing" "$2"
}

overlap() {
  local member
  for member in $1; do contains "$2" "$member" && return 0; done
  return 1
}

intersection() {
  local member
  result=''
  for member in $1; do contains "$2" "$member" && result+=$member$'\n'; done
}

# Build JSON strings without passing project data to a shell parser or printf
# format. Escape the short forms and controls in the same order as JSON.stringify.
quote() {
  local value=$1 ch escaped cp width surrogate=$'\xed[\xa0-\xbf][\x80-\xbf]'
  value=${value//\\/\\\\}
  value=${value//\"/\\\"}
  value=${value//$'\b'/\\b}
  value=${value//$'\f'/\\f}
  value=${value//$'\n'/\\n}
  value=${value//$'\r'/\\r}
  value=${value//$'\t'/\\t}
  while [[ $value =~ $cell_control ]]; do
    ch=${BASH_REMATCH[0]}
    if [[ $ch == $'\xff' ]]; then escaped='\u0000'; else printf -v escaped '\\u%04x' "'$ch"; fi
    value=${value//"$ch"/"$escaped"}
  done
  # A lone JSON UTF-16 surrogate is quoted as an escape, never as invalid UTF-8.
  while [[ $value =~ $surrogate ]]; do
    ch=${BASH_REMATCH[0]}; codepoint "$ch"; printf -v escaped '\\u%04x' "$cp"
    value=${value//"$ch"/"$escaped"}
  done
  result="\"$value\""
}

json_list() {
  local member out=''
  for member in $1; do quote "$member"; out+=${out:+,}$result; done
  result="[$out]"
}

# Metadata is a JSON object with flat fields. Decode keys before checking
# duplicates. A nested object with any keys invalidates the entire marker.
json_ws() {
  rest=${rest#"${rest%%[!$' \t\r\n']*}"}
}

utf8_character() {
  local n=$1 fmt
  if (( n == 0 )); then result=$'\xff'; return; fi
  if (( n < 128 )); then printf -v fmt '\\x%02x' "$n"
  elif (( n < 2048 )); then printf -v fmt '\\x%02x\\x%02x' "$((192 | n >> 6))" "$((128 | n & 63))"
  elif (( n < 65536 )); then
    printf -v fmt '\\x%02x\\x%02x\\x%02x' "$((224 | n >> 12))" "$((128 | n >> 6 & 63))" "$((128 | n & 63))"
  else
    printf -v fmt '\\x%02x\\x%02x\\x%02x\\x%02x' "$((240 | n >> 18))" "$((128 | n >> 12 & 63))" "$((128 | n >> 6 & 63))" "$((128 | n & 63))"
  fi
  printf -v result '%b' "$fmt"
}

json_string_value() {
  local out='' run='^[^"\\]+' escape n low
  [[ $rest == \"* ]] || return 1
  rest=${rest:1}
  while [[ -n $rest ]]; do
    if [[ $rest =~ $run ]]; then
      escape=${BASH_REMATCH[0]}
      [[ ! $escape =~ $cell_control ]] || return 1
      out+=$escape; rest=${rest:${#escape}}
      continue
    fi
    if [[ $rest == \"* ]]; then rest=${rest:1}; token=$out; return 0; fi
    escape=${rest:1:1}; rest=${rest:2}
    case $escape in
      '"'|'/'|\\) out+=$escape ;;
      b) out+=$'\b' ;; f) out+=$'\f' ;; n) out+=$'\n' ;; r) out+=$'\r' ;; t) out+=$'\t' ;;
      u)
        [[ $rest =~ ^[0-9a-fA-F]{4} ]] || return 1
        n=$((16#${rest:0:4})); rest=${rest:4}
        if (( n >= 55296 && n < 56320 )) && [[ $rest =~ ^\\u([dD][c-fC-F][0-9a-fA-F]{2}) ]]; then
          low=$((16#${BASH_REMATCH[1]})); rest=${rest:6}
          n=$((65536 + (n - 55296) * 1024 + low - 56320))
        fi
        utf8_character "$n"; out+=$result ;;
      *) return 1 ;;
    esac
  done
  return 1
}

json_atom() {
  local number='^-?(0|[1-9][0-9]*)(\.[0-9]+)?([eE][+-]?[0-9]+)?'
  type=other; token=''
  case $rest in
    \"*) type=string; json_string_value ;;
    true*) type=true; rest=${rest:4} ;;
    null*) rest=${rest:4} ;;
    false*) rest=${rest:5} ;;
    '{'*) rest=${rest:1}; json_ws; [[ $rest == '}'* ]] || return 1; rest=${rest:1} ;;
    *) [[ $rest =~ $number ]] || return 1; rest=${rest:${#BASH_REMATCH[0]}} ;;
  esac
}

json_value() {
  local depth=0 values='' flat=true
  if [[ $rest != '['* ]]; then json_atom; return; fi
  # Validate nested arrays iteratively. Only a flat list of unique names can
  # classify work, but a syntactically valid value still preserves the other keys.
  while :; do
    if [[ $rest == '['* ]]; then
      (( depth++ )); rest=${rest:1}; json_ws
      (( depth == 1 )) || flat=false
      if [[ $rest != ']'* ]]; then continue; fi
    else
      json_atom || return 1
      if [[ $type == string ]] && valid_name "$token" && ! contains "$values" "$token"; then
        values+=$token$'\n'
      else
        flat=false
      fi
      json_ws
    fi
    while [[ $rest == ']'* ]]; do
      (( depth-- )); rest=${rest:1}; json_ws
      if (( depth == 0 )); then
        if $flat; then type=list; token=$values; else type=other; token=''; fi
        return 0
      fi
    done
    [[ $rest == ','* ]] || return 1
    rest=${rest:1}; json_ws
  done
}

clear_metadata() {
  m_id='' m_services='' m_record='' m_records='' m_needs='' m_epics='' m_items='' m_all=''
  m_fields='' m_count=0
}

metadata() {
  local rest=$1 key prior type token target
  local -a seen=()
  clear_metadata
  json_ws; [[ $rest == '{'* ]] || return 1; rest=${rest:1}; json_ws
  if [[ $rest != '}'* ]]; then
    while :; do
      json_string_value || return 1
      key=$token
      for prior in "${seen[@]}"; do [[ $prior != "$key" ]] || return 1; done
      seen+=("$key")
      json_ws; [[ $rest == ':'* ]] || return 1
      rest=${rest:1}; json_ws
      json_value || return 1
      case $key in
        id|record) [[ $type == string ]] || token=$invalid ;;
        services|items|epics|needs|records) [[ $type == list ]] || token=$invalid ;;
        all) token=$type ;;
        *) key=unknown ;;
      esac
      if [[ $key != unknown ]]; then
        target=m_$key; printf -v "$target" '%s' "$token"
      fi
      m_fields+=$key$'\n'; (( m_count++ ))
      json_ws
      [[ $rest == ','* ]] || break
      rest=${rest:1}; json_ws
    done
  fi
  [[ $rest == '}'* ]] || return 1
  rest=${rest:1}; json_ws; [[ -z $rest ]]
}

# Bash 3.2 has indexed arrays. Keep a bucket index for IDs and cached files so
# resolving each dependency does not repeatedly scan the whole queue. Only
# internally computed integers enter array subscripts.
map_find() {
  local key=$1 index byte
  bucket=0
  for ((index=0; index<${#key}; index++)); do
    printf -v byte '%d' "'${key:index:1}"
    bucket=$(( (bucket * 33 + byte) % 8191 ))
  done
  slot=${map_heads[bucket]}
  while [[ -n $slot && ${map_keys[slot]} != "$key" ]]; do slot=${map_next[slot]}; done
}

map_save() {
  if [[ -z $slot ]]; then
    slot=$((++map_size))
    map_keys[slot]=$1; map_next[slot]=${map_heads[bucket]}; map_heads[bucket]=$slot
  fi
  map_values[slot]=$2
}

# Markdown examples are literal. Preserve their original lines inside a selected
# excerpt, while ignoring every apparent row or marker inside the example.
markdown_line() {
  local fence_re='^ {0,3}(`{3,}|~{3,})(.*)$' delimiter tail
  literal=false
  if [[ -n $fence || $1 =~ ^('    '|' '{0,3}$'\t') ]]; then literal=true; fi
  if [[ ! $1 =~ $line_break && $1 =~ $fence_re ]]; then
    delimiter=${BASH_REMATCH[1]}; tail=${BASH_REMATCH[2]}
    literal=true
    if [[ -z $fence ]]; then fence=$delimiter
    elif [[ $delimiter == "$fence"* ]]; then trim "$tail"; [[ -n $result ]] || fence=''; fi
  fi
}

table_cells() {
  local rest=$1 field='' run='^[^|\\]+'
  cells=()
  [[ $rest == '|'* && $rest == *'|' ]] || return
  rest=${rest:1}
  while [[ -n $rest ]]; do
    if [[ $rest =~ $run ]]; then
      field+=${BASH_REMATCH[0]}; rest=${rest:${#BASH_REMATCH[0]}}
    else
      case ${rest:0:1} in
        '|') trim "$field"; cells+=("$result"); field=''; rest=${rest:1} ;;
        *) if [[ ${rest:1:1} == '|' || ${rest:1:1} == \\ ]]; then rest=${rest:1}; fi
           field+=${rest:0:1}; rest=${rest:1} ;;
      esac
    fi
  done
}

header_row() {
  local field names='' name
  local -a possible=()
  shopt -s nocasematch
  for field in "${cells[@]}"; do
    case $field in
      'item / change'|work) name=title ;;
      'state when parked'|state) name=state ;;
      'completion condition') name=completion ;;
      'current blocker or next action'|'next action'|'parking reason / revisit condition') name=action ;;
      epic|decision|goal)
        case $field in epic) name=epic ;; decision) name=decision ;; goal) name=goal ;; esac ;;
      *) name='' ;;
    esac
    possible+=("$name"); names+=" $name "
  done
  shopt -u nocasematch
  local required='title state completion action' expected=4
  if [[ $section == epic ]]; then required='epic decision goal'; expected=3; fi
  (( ${#cells[@]} == expected )) || return 1
  local IFS=' '
  for name in $required; do [[ $names == *" $name "* ]] || return 1; done
  header=("${possible[@]}")
}

valid_values() {
  local value
  [[ $1 != "$invalid" ]] || return 1
  for value in $1; do
    if [[ $2 == path ]]; then record_path "$value" || return 1
    else valid_word "$value" id || return 1; fi
  done
  return 0
}

parse_row() {
  local line=$1 mark='' marked=false field divider=true valid=true
  local mark_re="<!-- lusona:work (.+) -->$space*\\|$"
  if [[ $line =~ $mark_re ]]; then
    mark=${BASH_REMATCH[1]}
    local whole=${BASH_REMATCH[0]}
    if [[ ! $mark =~ $line_break ]]; then
      line=${line:0:${#line}-${#whole}}'|'
      marked=true
    else
      mark=''
    fi
  fi
  table_cells "$line"
  if ! $marked; then
    for field in "${cells[@]}"; do [[ $field =~ ^:?-+:?$ ]] || divider=false; done
    if (( ${#cells[@]} )) && $divider; then return; fi
    if header_row; then return; fi
  fi
  metadata "$mark" || clear_metadata
  local classified=true index title='' link_title='' link_path='' linked=false
  local title_re='^\[([^]]+)\]\(([^()]+)\)$'
  valid_word "$m_id" id || classified=false
  if ! $classified || [[ -z $m_services || $m_services == "$invalid" ]]; then
    (( unclassified++ )); valid=false
  fi
  if (( ! ${#header[@]} || ${#cells[@]} != ${#header[@]} )); then valid=false; fi
  local state='' completion='' action='' epic='' decision='' goal=''
  if (( ! ${#header[@]} )); then title=${cells[0]}; fi
  for ((index=0; index<${#cells[@]}; index++)); do
    field=${cells[index]}
    [[ -n $field && ! $field =~ $cell_control && $field != *'<!--'* ]] || valid=false
    if [[ -n ${header[index]} ]]; then printf -v "${header[index]}" '%s' "$field"; fi
  done
  if [[ $title =~ $title_re ]]; then
    linked=true; link_title=${BASH_REMATCH[1]}; link_path=${BASH_REMATCH[2]}
  fi
  for field in $m_fields; do
    case $field in
      id|services) ;;
      needs|epics|record|records) [[ $section != epic ]] || valid=false ;;
      *) valid=false ;;
    esac
  done
  local row=${#ids[@]} record='' records='' needs_known=false
  if $valid; then
    if [[ $section == epic ]]; then
      record="notes/$m_id.md"
      [[ $m_id =~ ^epic-[a-z0-9]+(-[a-z0-9]+)*$ && $epic == "[$m_id]($record)" &&
         $decision =~ ^(Proposed|Accepted|Declined|Complete)$ ]] || valid=false
    else
      record=$m_record
      if contains "$m_fields" record; then
        record_path "$record" || valid=false
      elif $linked; then
        record=$link_path; record_path "$record" || valid=false
      fi
      if $linked; then
        [[ $record == "$link_path" ]] || valid=false
        title=$link_title
      fi
      [[ $state =~ ^(Ideas|Ready|Doing|Review|Done)$ ]] &&
        valid_values "$m_records" path && valid_values "$m_epics" id && valid_values "$m_needs" id || valid=false
      [[ -z $record ]] || records=$record$'\n'
      for field in $m_records; do add_unique records "$field"; done
      contains "$m_fields" needs && needs_known=true
      titles[row]=$title
    fi
    owning[row]=$record
  fi
  if ! $valid && [[ $section != epic && -n $query ]]; then
    if [[ ${link_title:-$title} == "$query" ]]; then ambiguous=true; fi
    for field in "$link_path" "$m_record"; do
      if [[ $query == "$field" || $query == "docs/lusona/$field" ]] && record_path "$field"; then ambiguous=true; fi
    done
  fi
  $classified || return
  ids[row]=$m_id; memberships[row]=$m_services; kinds[row]=story; parked[row]=false
  [[ $section != icebox ]] || parked[row]=true
  [[ $section != epic ]] || kinds[row]=epic
  usable[row]=$valid; states[row]=$state; completions[row]=$completion; actions[row]=$action
  goals[row]=$goal; decisions[row]=$decision; record_lists[row]=$records
  needs_lists[row]=$m_needs; known[row]=$needs_known; epic_lists[row]=$m_epics
  map_find "id/$m_id"
  if [[ -n $slot ]]; then map_save "id/$m_id" conflict; else map_save "id/$m_id" "$row"; fi
}

parse_queue() {
  local fence='' literal section=active line unclassified=0 word
  local -a header=() cells=()
  while IFS= read -r line; do
    markdown_line "$line"; $literal && continue
    trim "$line"; line=$result
    if [[ $line == '## '* ]]; then
      trim "${line:3}"; header=()
      shopt -s nocasematch
      case $result in
        'active queue') section=active ;; icebox) section=icebox ;;
        'epic overview') section=epic ;; *) section=other ;;
      esac
      shopt -u nocasematch
    elif [[ $section != other && $line == '|'* ]]; then
      parse_row "$line"
    fi
  done <<< "$source_text"
  if (( unclassified )); then
    word=rows; (( unclassified != 1 )) || word=row
    issue "$unclassified unclassified queue $word. Confirm service membership before relying on scope coverage."
  fi
}

issue() {
  add_unique issues "$1"
}

resolve() {
  local id=$1 kind=$2
  map_find "id/$id"
  if [[ -n $slot && ${map_values[slot]} != conflict ]]; then
    resolved=${map_values[slot]}
    [[ ${kinds[resolved]} == "$kind" && ${usable[resolved]} == true ]] && return 0
  fi
  issue "Resolve missing, conflicting or invalid $kind $id before relying on it."
  return 1
}

select_rows() {
  local row by_id=false match count=0 candidate service matched
  if [[ $mode == story ]]; then
    map_find "id/$query"; [[ -z $slot ]] || by_id=true
    for ((row=0; row<${#ids[@]}; row++)); do
      if $by_id; then
        [[ ${ids[row]} == "$query" ]] || continue
      else
        $ambiguous && continue
        [[ ${kinds[row]} == story ]] || continue
        [[ ${titles[row]} == "$query" || ( -n ${owning[row]} &&
          ( ${owning[row]} == "$query" || docs/lusona/${owning[row]} == "$query" ) ) ]] || continue
      fi
      match=true
      for service in $selected; do contains "${memberships[row]}" "$service" || match=false; done
      if $match; then candidate=$row; (( count++ )); fi
    done
    if (( count == 1 )) && resolve "${ids[candidate]}" story; then
      selected_rows=("$candidate"); scope_services=${selected:-${memberships[candidate]}}
    else
      issue 'Select one classified story by its ID, title or owning record and confirm any service names.'
    fi
  else
    local -a icebox_rows=()
    for ((row=0; row<${#ids[@]}; row++)); do
      overlap "${memberships[row]}" "$selected" || continue
      resolve "${ids[row]}" "${kinds[row]}" || continue
      intersection "${memberships[row]}" "$selected"; matched=$result
      for service in $matched; do add_unique scope_services "$service"; done
      if [[ ${kinds[row]} == epic ]]; then add_unique epic_ids "${ids[row]}"
      elif [[ ${parked[row]} == true ]]; then icebox_rows+=("$row")
      else selected_rows+=("$row"); fi
    done
    selected_rows+=("${icebox_rows[@]}")
    for service in $selected; do
      if ! contains "$scope_services" "$service"; then
        issue 'Confirm the service selection and its classified queue membership before relying on coverage.'
        break
      fi
    done
  fi
}

source_for() {
  local file=$1
  map_find "file/$file"
  if [[ -z $slot ]]; then
    map_save "file/$file" ''
    read_source "$file"
    cached_status[slot]=$?
    if (( cached_status[slot] == 0 )); then cached_text[slot]=$source_text; fi
  fi
  source_text=${cached_text[slot]}
  return "${cached_status[slot]}"
}

load_blocks() {
  local file=$1 applicable=$2 relevant=$3 label=$4 optional=$5 status
  local blocks='' marked=false depth=0 collecting=false body='' body_lines=0 nonempty=false
  local line marker fence='' literal trimmed valid
  local marker_re="<!--${space}*[lL][uU][sS][oO][nN][aA]${space}*:${space}*([sS][cC][oO][pP][eE]|[eE][nN][dD])([^a-zA-Z0-9_]|$)"
  local start_re='^<!-- lusona:scope (\{.*\}) -->$'
  local warning="Verify the scoped $label before relying on its coverage."
  source_for "$file"; status=$?
  if (( status != 0 )); then
    [[ $optional == true && $status == 2 ]] || issue "$warning"
    result='[]'; return
  fi
  while IFS= read -r line; do
    markdown_line "$line"; marker=''
    if ! $literal && [[ $line == *'<!--'* ]]; then
      trim "$line"; trimmed=$result
      if [[ $trimmed =~ $marker_re ]]; then marker=${BASH_REMATCH[4]}; fi
    fi
    case $marker in
      [sS]*)
        marked=true; (( depth++ )); collecting=false; body=''; body_lines=0; valid=false
        if (( depth == 1 )) && [[ ! $trimmed =~ $line_break && $trimmed =~ $start_re ]] && metadata "${BASH_REMATCH[1]}" && (( m_count == 1 )); then
          case $m_fields in
            all$'\n') [[ $m_all == true ]] && { valid=true; collecting=true; } ;;
            items$'\n') if [[ -n $m_items ]] && valid_values "$m_items" id; then
                valid=true; overlap "$m_items" "$applicable" && collecting=true; fi ;;
            services$'\n') if [[ -n $m_services && $m_services != "$invalid" ]]; then
                valid=true; overlap "$m_services" "$relevant" && collecting=true; fi ;;
          esac
        fi
        $valid || issue "$warning"
        ;;
      [eE]*)
        if [[ $trimmed != '<!-- lusona:end -->' ]] || (( ! depth )); then
          issue "$warning"
        else
          (( depth-- ))
          if (( depth == 0 )) && $collecting; then
            trim "$body"; [[ -z $result ]] || nonempty=true
            quote "$body"; blocks+=${blocks:+,}$result
          fi
        fi
        collecting=false ;;
      *) if $collecting; then
           (( body_lines == 0 )) || body+=$'\n'
           body+=$line; (( body_lines++ ))
         fi ;;
    esac
  done <<< "$source_text"
  if (( depth )) || ! $marked || { [[ $optional == false ]] && ! $nonempty; }; then issue "$warning"; fi
  result="[$blocks]"
}

needs_json() {
  if [[ ${known[$1]} == true ]]; then json_list "${needs_lists[$1]}"; else result=null; fi
}

render_items() {
  local row id epic file obj record entries relevant
  for row in "${selected_rows[@]}"; do
    selected_by_row[row]=true
    id=${ids[row]}; item_ids+=$id$'\n'
    for epic in ${epic_lists[row]}; do add_unique epic_ids "$epic"; done
    quote "$id"; obj="{\"id\":$result"
    quote "${titles[row]}"; obj+=",\"title\":$result"
    quote "${states[row]}"; obj+=",\"state\":$result"
    json_list "${memberships[row]}"; obj+=",\"services\":$result"
    needs_json "$row"; obj+=",\"needs\":$result"
    quote "${completions[row]}"; obj+=",\"completion\":$result"
    quote "${actions[row]}"; obj+=",\"action\":$result,\"parked\":${parked[row]}"
    if [[ -n ${epic_lists[row]} ]]; then
      json_list "${epic_lists[row]}"; obj+=",\"epics\":$result"
    fi
    if [[ -n ${record_lists[row]} ]]; then
      entries=''
      intersection "${memberships[row]}" "$scope_services"; relevant=$result
      for file in ${record_lists[row]}; do
        quote "$file"; record="{\"path\":$result"
        load_blocks "$file" "$id"$'\n' "$relevant" "record for $id" false
        entries+=${entries:+,}"$record,\"excerpts\":$result}"
      done
      obj+=",\"records\":[$entries]"
    fi
    items+=${items:+,}"$obj}"
  done
}

render_epics() {
  local id row item applicable relevant conflict obj
  for id in $epic_ids; do
    resolve "$id" epic || continue
    row=$resolved; applicable=''; conflict=false
    for item in "${selected_rows[@]}"; do
      contains "${epic_lists[item]}" "$id" || continue
      applicable+=${ids[item]}$'\n'
      overlap "${memberships[item]}" "${memberships[row]}" || conflict=true
    done
    if $conflict; then
      issue "Resolve conflicting service membership for epic $id before relying on it."
      continue
    fi
    quote "$id"; obj="{\"id\":$result"
    quote "${decisions[row]}"; obj+=",\"decision\":$result"
    quote "${goals[row]}"; obj+=",\"goal\":$result"
    quote "${owning[row]}"; obj+=",\"record\":$result"
    intersection "${memberships[row]}" "$scope_services"; relevant=$result
    load_blocks "${owning[row]}" "$applicable" "$relevant" "epic $id" false
    epics+=${epics:+,}"$obj,\"excerpts\":$result}"
  done
}

render_blocker() {
  local row=$1 id=${ids[$1]} file obj
  for file in ${record_lists[row]}; do
    if source_for "$file"; then trim "$source_text"; [[ -n $result ]] && continue; fi
    issue "Verify the missing, empty or unreadable record for prerequisite $id before relying on readiness."
    break
  done
  quote "$id"; obj="{\"id\":$result"
  quote "${memberships[row]%%$'\n'*}"; obj+=",\"owner\":$result"
  quote "${states[row]}"; obj+=",\"state\":$result"
  quote "${actions[row]}"; obj+=",\"effect\":$result"
  needs_json "$row"; obj+=",\"needs\":$result"
  [[ ${parked[row]} != true ]] || obj+=',"parked":true'
  blockers+=${blockers:+,}"$obj}"
}

render_dependencies() {
  local index top=0 id row
  local -a stack=() exiting=() visits=() children=()
  for ((index=${#selected_rows[@]}-1; index>=0; index--)); do
    stack[top]=${ids[${selected_rows[index]}]}; exiting[top]=false; (( top++ ))
  done
  while (( top > 0 )); do
    (( top-- )); id=${stack[top]}
    if [[ ${exiting[top]} == true ]]; then row=${stack[top]}; visits[row]=visited; continue; fi
    resolve "$id" story || continue
    row=$resolved
    case ${visits[row]} in
      visited) continue ;;
      visiting) issue "Resolve the dependency cycle at $id before relying on readiness."; continue ;;
    esac
    [[ ${selected_by_row[row]} == true ]] || render_blocker "$row"
    if [[ ${known[row]} != true ]]; then
      issue "Dependencies are unknown for $id. Confirm prerequisites before relying on readiness."
    fi
    visits[row]=visiting; stack[top]=$row; exiting[top]=true; (( top++ ))
    # Each validated ID is one LF-delimited field; pathname expansion is off.
    # shellcheck disable=SC2206
    children=(${needs_lists[row]})
    for ((index=${#children[@]}-1; index>=0; index--)); do
      stack[top]=${children[index]}; exiting[top]=false; (( top++ ))
    done
  done
}

context_main() {
  local -a word_bounds=() mark_bounds=() format_bounds=()
  local root=$1 mode=$2 selected='' query='' arg usage_error=false
  local syntax='Use context with an absolute project root and story ID [service NAME ...] or service NAME [NAME ...].'
  if (( $# < 3 )); then printf '%s\n' "$syntax" >&2; return 1; fi
  shift 2
  local parent_re='(^|[/\\])\.\.([/\\]|$)'
  [[ $root == /* && ! $root =~ $parent_re ]] || usage_error=true
  for arg in "$@"; do valid_name "$arg" || usage_error=true; done
  case $mode in
    story)
      query=$1; shift
      if (( $# )); then [[ $1 == service && $# -ge 2 ]] || usage_error=true; shift; fi ;;
    service) ;;
    *) usage_error=true ;;
  esac
  if $usage_error; then printf '%s\n' "$syntax" >&2; return 1; fi
  for arg in "$@"; do add_unique selected "$arg"; done
  local result source_text issues='' invalid=$'\x01' scope_services='' item_ids='' epic_ids=''
  local product='[]' items='' blockers='' epics='' resolved ambiguous=false map_size=0 bucket slot
  local -a map_heads=() map_keys=() map_next=() map_values=() cached_text=() cached_status=()
  local -a selected_by_row=()
  local -a ids=() kinds=() usable=() memberships=() parked=() titles=() states=() goals=() decisions=()
  local -a completions=() actions=() owning=() record_lists=() needs_lists=() known=() epic_lists=() selected_rows=()
  if ! read_source work.md; then
    printf '%s\n' 'Could not read the local work queue as a regular UTF-8 file.' >&2
    return 1
  fi
  parse_queue; select_rows; render_items
  if [[ -n $scope_services ]]; then
    load_blocks product.md "$item_ids" "$scope_services" 'product context' true; product=$result
  fi
  render_epics; render_dependencies; json_list "$issues"
  printf '{"items":[%s],"blockers":[%s],"epics":[%s],"product":%s,"issues":%s}\n' "$items" "$blockers" "$epics" "$product" "$result"
  [[ -z $issues ]] || return 2
}
