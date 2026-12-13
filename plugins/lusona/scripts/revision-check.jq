# jq accepts some non-JSON numeric spellings. Check lexical tokens before
# fromjson parses the single document's structure. Require paired surrogates.
def json_string_token:
  "\"(?:[^\"\\\\\\x00-\\x1f]|\\\\[\"\\\\/bfnrt]|\\\\u(?:"
  + "[0-9a-cA-Ce-fE-F][0-9a-fA-F]{3}|[dD][0-7][0-9a-fA-F]{2}|"
  + "[dD][89aAbB][0-9a-fA-F]{2}\\\\u[dD][c-fC-F][0-9a-fA-F]{2}))*\"";

def strict_tokens:
  reduce scan(json_string_token + "|[{}\\[\\]]|[^ \\t\\r\\n{}\\[\\],:\"]+|\"") as $token
    (0;
      if $token == "}" or $token == "]" then . - 1
      elif . > 100 then error("Review exceeds nesting limit")
      elif $token == "{" or $token == "[" then . + 1
      elif ($token | startswith("\"") and length > 1) then .
      elif ($token | test("\\A(?:true|false|null|-?(?:0|[1-9][0-9]*)(?:\\.[0-9]+)?(?:[eE][+-]?[0-9]+)?)\\z")) then .
      else error("Invalid JSON token")
      end)
  | . == 0;

def text_field:
  type == "string" and index("\u0000") == null and test("[^ \\t\\r\\n]");

def normalized_path:
  type == "string" and length > 0 and index("\u0000") == null
  and (contains("\\") | not)
  and (test("\\A[A-Za-z]:") | not)
  and (split("/") | all(. != "" and . != "." and . != ".."))
  and (ascii_downcase | test("\\Adocs/(lusona|agent)/archive(/|\\z)") | not);

def hash_field:
  type == "string" and test("\\A[0-9a-f]{64}\\z");

def distinct:
  length == (unique | length);

def valid_review:
  type == "object"
  and (.path | normalized_path) and .path != $value
  and (.ruling_sha256 | hash_field) and (.sha256 | hash_field)
  and (.disposition as $disposition
       | ($disposition | type == "string")
       and (["reconciled", "unaffected", "historical", "unresolved"] | index($disposition) != null))
  and (.reason | text_field)
  and (if .disposition == "unresolved" then (.owner | text_field) and (.blocks | text_field) else true end);

def valid_ledger:
  type == "object" and .version == "1"
  and ([.id, .previous, .direction, .authority] | all(text_field))
  and (.contracts | type == "array" and distinct and all(normalized_path and . != $value))
  and (.reviews | type == "array" and all(valid_review) and (map(.path) | distinct));

def issue($path; $reason; $digest):
  {path: $path, reason: $reason, sha256: $digest};

def compare:
  (.[0].reviews | INDEX(.[]; .path)) as $reviews
  | (.[1] | INDEX(.[]; .path)) as $inventory
  | (($reviews | keys) + ($inventory | keys) | unique) as $paths
  | {
      ruling_sha256: $value,
      outstanding: [
        $paths[] as $path
        | $reviews[$path] as $review
        | $inventory[$path].sha256 as $digest
        | if $digest == null then issue($path; "removed"; null)
          elif $review == null then issue($path; "missing-review"; $digest)
          elif $review.ruling_sha256 != $value then issue($path; "changed-ruling"; $digest)
          elif $review.sha256 != $digest then issue($path; "changed-content"; $digest)
          elif $review.disposition == "unresolved" then
            issue($path; "unresolved"; $digest) + {owner: $review.owner, blocks: $review.blocks, detail: $review.reason}
          else empty
          end
      ]
    };

if $mode == "validate" then
  if strict_tokens then fromjson else error("Invalid JSON token") end
  | if valid_ledger then . else error("Invalid revision review fields") end
elif $mode == "compare" then compare
else error("Unknown revision check mode")
end
