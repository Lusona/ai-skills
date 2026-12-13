# Private implementation for work-record.ps1; compatible with Windows PowerShell 5.1.
# Decode JSON without the cmdlet's date conversion or case-insensitive member lookup.
function Read-RevisionJsonValue($state, [int]$depth) {
    if ($depth -gt 100 -or $state.Index -ge $state.Tokens.Count) { throw 'Invalid or excessively nested review JSON.' }
    $token = $state.Tokens[$state.Index]
    $state.Index++
    if ($token -ceq '{' -or $token -ceq '[') {
        $object = $token -ceq '{'
        $closing = if ($object) { '}' } else { ']' }
        $members = [System.Collections.Generic.Dictionary[string,object]]::new([StringComparer]::Ordinal)
        $items = [System.Collections.Generic.List[object]]::new()
        if ($state.Tokens[$state.Index] -cne $closing) {
            while ($true) {
                if ($object) {
                    if ($state.Index -ge $state.Tokens.Count -or -not $state.Tokens[$state.Index].StartsWith('"')) {
                        throw 'Expected a JSON object member name.'
                    }
                    $key = Read-RevisionJsonValue $state ($depth + 1)
                    if ($state.Tokens[$state.Index] -cne ':') { throw 'Expected a JSON object member separator.' }
                    $state.Index++
                    $members[$key] = Read-RevisionJsonValue $state ($depth + 1)
                } else {
                    $items.Add((Read-RevisionJsonValue $state ($depth + 1)))
                }
                if ($state.Tokens[$state.Index] -ceq $closing) { break }
                if ($state.Tokens[$state.Index] -cne ',') { throw 'Expected a JSON comma or closing delimiter.' }
                $state.Index++
            }
        }
        $state.Index++
        if ($object) { return ,$members }
        return ,($items.ToArray())
    }
    if ($token.StartsWith('"')) {
        # The tokenizer already restricts escapes to JSON; .NET decodes them literally.
        $value = [regex]::Unescape($token.Substring(1, $token.Length - 2))
        $null = $state.Encoding.GetByteCount($value) # Reject unpaired escaped surrogates.
        return $value
    }
    if ($token -ceq 'true') { return $true }
    if ($token -ceq 'false') { return $false }
    if ($token -ceq 'null') { return $null }
    if ($token -cmatch '\A-?[0-9]') {
        $number = 0.0
        if ([double]::TryParse($token, [Globalization.NumberStyles]::Float,
                [Globalization.CultureInfo]::InvariantCulture, [ref]$number)) { return $number }
        return [double]::NaN # Unknown numeric fields need no representation beyond their type.
    }
    throw 'Expected a JSON value.'
}
function Read-ReviewJson([string]$file) {
    $encoding = [Text.UTF8Encoding]::new($false, $true)
    $content = $encoding.GetString([IO.File]::ReadAllBytes($file))
    $pattern = '\G[ \t\r\n]*("(?:[^"\\\x00-\x1f]|\\(?:["\\/bfnrt]|u[0-9A-Fa-f]{4}))*"|-?(?:0|[1-9][0-9]*)(?:\.[0-9]+)?(?:[eE][+-]?[0-9]+)?|true|false|null|[{}\[\],:])'
    $tokens = [System.Collections.Generic.List[string]]::new()
    $end = 0
    foreach ($match in [regex]::Matches($content, $pattern)) {
        $tokens.Add($match.Groups[1].Value)
        $end = $match.Index + $match.Length
    }
    if ($content.Substring($end) -cnotmatch '\A[ \t\r\n]*\z' -or $tokens.Count -eq 0 -or $tokens[0] -cne '{') {
        throw 'Review file must contain one UTF-8 JSON object.'
    }
    $state = @{ Tokens = $tokens.ToArray(); Index = 0; Encoding = $encoding }
    $value = Read-RevisionJsonValue $state 0
    if ($state.Index -ne $tokens.Count) { throw 'Review file must contain exactly one JSON object.' }
    return ,$value
}
function Get-ReviewField($object, [string]$name, [type]$requiredType) {
    if ($object -isnot [System.Collections.Generic.Dictionary[string,object]] -or -not $object.ContainsKey($name) -or
            -not $requiredType.IsInstanceOfType($object[$name])) {
        throw "Missing or invalid review field: $name"
    }
    return ,($object[$name])
}
function Get-ReviewString($object, [string]$name) {
    $value = Get-ReviewField $object $name ([string])
    if ($value -cmatch '\A[ \t\r\n]*\z' -or $value.Contains([char]0)) {
        throw "Blank or NUL-containing review field: $name"
    }
    return $value
}
function Get-ReviewDigest($object, [string]$name) {
    $value = Get-ReviewString $object $name
    if ($value -cnotmatch '\A[0-9a-f]{64}\z') { throw "Invalid SHA-256 field: $name" }
    return $value
}
function ConvertTo-DigestHex([byte[]]$digest) {
    return [BitConverter]::ToString($digest).Replace('-', '').ToLowerInvariant()
}
function Get-RevisionSourceDigest($hasher, [string]$root, [string]$path) {
    # Only hash the fresh inventory, not arbitrary paths from the saved reviews.
    $file = Resolve-InventoryFile $root $path
    $stream = [IO.File]::OpenRead($file)
    try { return (ConvertTo-DigestHex ($hasher.ComputeHash($stream))) }
    finally { $stream.Dispose() }
}
function Invoke-RevisionCheck([string]$rootArgument, [string]$ledgerPath) {
    $root = Get-InventoryRoot $rootArgument
    if (-not $ledgerPath.EndsWith('.json', [StringComparison]::Ordinal)) { throw 'Review file must end in .json.' }
    $ledgerFile = Resolve-InventoryFile $root $ledgerPath
    $ledger = Read-ReviewJson $ledgerFile
    $version = Get-ReviewField $ledger 'version' ([string])
    if (-not [string]::Equals($version, '1', [StringComparison]::Ordinal)) { throw 'Unsupported review version.' }
    $rulingParts = foreach ($name in @('id', 'previous', 'direction', 'authority')) { Get-ReviewString $ledger $name }
    $contracts = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    foreach ($path in (Get-ReviewField $ledger 'contracts' ([object[]]))) {
        if ($path -isnot [string]) { throw 'Contract entries must be path strings.' }
        Assert-InventoryRelative $path
        if ([string]::Equals($path, $ledgerPath, [StringComparison]::Ordinal) -or -not $contracts.Add($path)) {
            throw "Duplicate or self-referencing contract path: $path"
        }
    }
    $reviews = [System.Collections.Generic.Dictionary[string,object]]::new([StringComparer]::Ordinal)
    foreach ($entry in (Get-ReviewField $ledger 'reviews' ([object[]]))) {
        $path = Get-ReviewField $entry 'path' ([string])
        Assert-InventoryRelative $path
        if ([string]::Equals($path, $ledgerPath, [StringComparison]::Ordinal) -or $reviews.ContainsKey($path)) {
            throw "Duplicate or self-referencing review path: $path"
        }
        $saved = @{
            ruling_sha256 = Get-ReviewDigest $entry 'ruling_sha256'
            sha256 = Get-ReviewDigest $entry 'sha256'
            disposition = Get-ReviewString $entry 'disposition'
            reason = Get-ReviewString $entry 'reason'
        }
        if ($saved.disposition -cnotmatch '\A(?:reconciled|unaffected|historical|unresolved)\z') {
            throw "Unknown review disposition: $path"
        }
        if ($saved.disposition -ceq 'unresolved') {
            $saved.owner = Get-ReviewString $entry 'owner'
            $saved.blocks = Get-ReviewString $entry 'blocks'
        }
        $reviews.Add($path, $saved)
    }
    $currentPaths = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    $allPaths = [System.Collections.Generic.SortedDictionary[string,string]]::new([StringComparer]::Ordinal)
    foreach ($path in (Get-InventoryPaths $root @($contracts))) {
        $null = $currentPaths.Add($path)
        Add-InventoryPath $allPaths $path
    }
    foreach ($pair in $reviews.GetEnumerator()) { Add-InventoryPath $allPaths $pair.Key }
    $hasher = [Security.Cryptography.SHA256]::Create()
    $outstanding = [System.Collections.Generic.List[object]]::new()
    try {
        $ruling = ConvertTo-DigestHex ($hasher.ComputeHash($script:utf8.GetBytes(($rulingParts -join [char]0))))
        foreach ($path in $allPaths.Values) {
            $item = [ordered]@{ path = $path; reason = ''; sha256 = $null }
            if (-not $currentPaths.Contains($path)) { $item.reason = 'removed' }
            else {
                $item.sha256 = Get-RevisionSourceDigest $hasher $root $path
                if (-not $reviews.ContainsKey($path)) { $item.reason = 'missing-review' }
                else {
                    $saved = $reviews[$path]
                    if ($saved.ruling_sha256 -cne $ruling) { $item.reason = 'changed-ruling' }
                    elseif ($saved.sha256 -cne $item.sha256) { $item.reason = 'changed-content' }
                    elseif ($saved.disposition -ceq 'unresolved') {
                        $item.reason = 'unresolved'
                        $item.owner = $saved.owner
                        $item.blocks = $saved.blocks
                        $item.detail = $saved.reason
                    }
                }
            }
            if ($item.reason.Length -gt 0) { $outstanding.Add($item) }
        }
    } finally { $hasher.Dispose() }
    Write-Output (ConvertTo-Json -InputObject ([ordered]@{ ruling_sha256 = $ruling; outstanding = $outstanding.ToArray() }) -Depth 5 -Compress)
    if ($outstanding.Count -gt 0) { exit 2 }
}
