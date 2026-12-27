using namespace System.Collections.Generic

# Private implementation for work-record.ps1. Use ordinal identity for project
# names, including characters that compare as equivalent under a locale.
$contextSpace = [char[]]@(9,10,11,12,13,32,160,5760,8192,8193,8194,8195,8196,8197,8198,8199,8200,8201,8202,8232,8233,8239,8287,12288,65279)
$contextSpacePattern = '[\s-[\u0085]]|\uFEFF'
$contextColumns = @{
    'item / change' = 'title'; 'work' = 'title'; 'state' = 'state'; 'state when parked' = 'state'
    'completion condition' = 'completion'; 'current blocker or next action' = 'action'
    'next action' = 'action'; 'parking reason / revisit condition' = 'action'
    'epic' = 'epic'; 'decision' = 'decision'; 'goal' = 'goal'
}

# Load the same Unicode categories as the Bash reader. Installed .NET versions
# can provide different Unicode data, including for newly assigned letters.
$contextCategories = @{}
function Test-ContextCategory([int]$codePoint, [string]$category) {
    if (!$contextCategories.Count) {
        try {
            $boundary = @{ word = 128; mark = 128; format = 128 }
            foreach ($kind in $boundary.Keys) { $contextCategories[$kind] = [List[int]]::new() }
            $table = [IO.Path]::Combine($PSScriptRoot, 'work-context-unicode.txt')
            foreach ($line in [IO.File]::ReadLines($table)) {
                if ($line.StartsWith('#')) { continue }
                $fields = $line.Split(' ')
                $kind = $fields[0]
                if (!$boundary.ContainsKey($kind) -or $fields.Length -lt 2) { throw 'Invalid category.' }
                for ($i = 1; $i -lt $fields.Length; $i++) {
                    $delta = [int]::Parse($fields[$i], [Globalization.CultureInfo]::InvariantCulture)
                    if ($delta -le 0) { throw 'Invalid category range.' }
                    $boundary[$kind] += $delta
                    $contextCategories[$kind].Add($boundary[$kind])
                }
            }
            foreach ($ranges in $contextCategories.Values) {
                if (!$ranges.Count -or $ranges.Count % 2) { throw 'Incomplete category ranges.' }
            }
        } catch {
            [Console]::Error.Write("Could not read the bundled Unicode character data.`n")
            exit 1
        }
    }
    $index = $contextCategories[$category].BinarySearch($codePoint)
    # At a boundary, even positions open a range. Otherwise the insertion
    # position is odd when the preceding boundary opened a range.
    if ($index -ge 0) { return $index % 2 -eq 0 }
    return (-bnot $index) % 2 -eq 1
}

function Get-ContextCodePoint([string]$value, [int]$index) {
    if ([char]::IsSurrogatePair($value, $index)) { return [char]::ConvertToUtf32($value, $index) }
    return [int]$value[$index]
}

function Test-ContextName($value) {
    if ($value -isnot [string] -or !$value.Length -or $value.Trim($contextSpace).Length -ne $value.Length -or
            $value -cmatch '[\x00-\x1f\x7f-\x9f]') { return $false }
    for ($i = 0; $i -lt $value.Length; $i++) {
        if ([int]$value[$i] -lt 128) { continue }
        $codePoint = Get-ContextCodePoint $value $i
        if (Test-ContextCategory $codePoint 'format') { return $false }
        if ($codePoint -gt 65535) { $i++ }
    }
    return $true
}

function Test-ContextIdentifier($value) {
    if ($value -isnot [string] -or !$value.Length -or $value -cmatch '[^A-Za-z0-9_.\-\u0080-\uffff]') { return $false }
    for ($i = 0; $i -lt $value.Length; $i++) {
        if ([int]$value[$i] -lt 128) { continue }
        $codePoint = Get-ContextCodePoint $value $i
        if (!(Test-ContextCategory $codePoint 'word')) { return $false }
        if ($codePoint -gt 65535) { $i++ }
    }
    return $true
}

function Test-ContextRecordPath($value) {
    if (!(Test-ContextName $value)) { return $false }
    $pathMatch = [regex]::Match($value, '\A(specs|notes|plans|batches|adr)/([^/]+)\.md\z')
    if (!$pathMatch.Success -or $value -imatch '/(con|prn|aux|nul|com[1-9\u00b9\u00b2\u00b3]|lpt[1-9\u00b9\u00b2\u00b3])\s*\.') {
        return $false
    }
    $stem = $pathMatch.Groups[2].Value
    $first = Get-ContextCodePoint $stem 0
    if ($stem[0] -eq '.' -or $stem[0] -eq ' ' -or ($first -ge 128 -and (Test-ContextCategory $first 'mark'))) { return $false }
    return (Test-ContextIdentifier ($stem.Replace(' ', '_')))
}

function Test-ContextList($values, [string]$kind) {
    if ($values -isnot [array] -or ($kind -eq 'services' -and !$values.Length)) { return $false }
    $seen = [HashSet[string]]::new([StringComparer]::Ordinal)
    foreach ($value in $values) {
        switch ($kind) {
            'services' { if (!(Test-ContextName $value)) { return $false } }
            'paths' { if (!(Test-ContextRecordPath $value)) { return $false } }
            'ids' { if (!(Test-ContextIdentifier $value)) { return $false } }
        }
        if (!$seen.Add($value)) { return $false }
    }
    return $true
}

function Read-ContextMetadata([string]$json) {
    # Use the revision reader's strict JSON value decoder. Count every key,
    # including nested or escaped keys, before trusting this flat object.
    $pattern = '\G[ \t\r\n]*("(?:[^"\\\x00-\x1f]|\\(?:["\\/bfnrt]|u[0-9A-Fa-f]{4}))*"|-?(?:0|[1-9][0-9]*)(?:\.[0-9]+)?(?:[eE][+-]?[0-9]+)?|true|false|null|[{}\[\],:])'
    $tokens = [List[string]]::new()
    $arrays = [Stack[int]]::new()
    $end = 0
    $keyCount = 0
    foreach ($token in [regex]::Matches($json, $pattern)) {
        $text = $token.Groups[1].Value
        if ($text -ceq ':') { $keyCount++ }
        if ($text -ceq '[') { $arrays.Push($tokens.Count) }
        $tokens.Add($text)
        if ($text -ceq ']') {
            if (!$arrays.Count) { return }
            $start = $arrays.Pop()
            if ($arrays.Count) {
                # Validate nested arrays inside out. They cannot be list elements,
                # but their depth must not hide another field such as a duplicate ID.
                $inner = @{ Tokens = $tokens; Index = $start; Encoding = $script:utf8 }
                try { $null = Read-RevisionJsonValue $inner 0 } catch { return }
                if ($inner.Index -ne $tokens.Count) { return }
                $tokens.RemoveRange($start, $tokens.Count - $start)
                $tokens.Add('null')
            }
        }
        $end = $token.Index + $token.Length
    }
    if (!$tokens.Count -or $tokens[0] -cne '{' -or $json.Substring($end) -cmatch '[^ \t\r\n]') { return }
    try {
        $state = @{ Tokens = $tokens.ToArray(); Index = 0; Encoding = $script:utf8 }
        $value = Read-RevisionJsonValue $state 0
        if ($state.Index -eq $tokens.Count -and $keyCount -eq $value.psbase.Count) { return ,$value }
    } catch { return }
}

function Get-ContextLines([string]$source) {
    $fence = ''
    foreach ($line in [regex]::Split($source, '\r?\n')) {
        $marker = [regex]::Match($line, '\A {0,3}(`{3,}|~{3,})([^\r\n\u2028\u2029]*)\z')
        $literal = $fence.Length -gt 0 -or $marker.Success -or $line -cmatch '\A(?: {4}| {0,3}\t)'
        if ($marker.Success) {
            $delimiter = $marker.Groups[1].Value
            if (!$fence) { $fence = $delimiter }
            elseif ($delimiter.StartsWith($fence, [StringComparison]::Ordinal) -and !$marker.Groups[2].Value.Trim($contextSpace)) {
                $fence = ''
            }
        }
        @{ Text = $line; Literal = $literal }
    }
}

function Get-ContextCells([string]$line) {
    if (!$line.StartsWith('|', [StringComparison]::Ordinal) -or !$line.EndsWith('|', [StringComparison]::Ordinal)) { return }
    # An escaped pipe or backslash belongs to its current table cell.
    foreach ($match in [regex]::Matches($line.Substring(1), '\G((?:\\[|\\]|[^|\\]|\\(?![|\\]))*)\|')) {
        ($match.Groups[1].Value -creplace '\\([|\\])', '$1').Trim($contextSpace)
    }
}

function Add-ContextIssue([string]$message) {
    if (!$issues.Contains($message)) { $issues.Add($message) }
}

function Read-ContextQueue([string]$source) {
    $section = 'active queue'
    $header = $null
    $unclassified = 0
    foreach ($entry in (Get-ContextLines $source)) {
        if ($entry.Literal) { continue }
        $line = $entry.Text.Trim($contextSpace)
        if ($line.StartsWith('## ', [StringComparison]::Ordinal)) {
            $section = $line.Substring(3).Trim($contextSpace).ToLowerInvariant()
            $header = $null
            continue
        }
        if (!(@('active queue', 'icebox', 'epic overview').Contains($section)) -or !$line.StartsWith('|', [StringComparison]::Ordinal)) { continue }
        $isEpic = $section -ceq 'epic overview'
        $mark = [regex]::Match($line, "<!-- lusona:work ([^`r`n\u2028\u2029]+?) -->(?:$contextSpacePattern)*\|\z")
        $content = $line
        if ($mark.Success) { $content = $line.Substring(0, $mark.Index) + '|' }
        $cells = @(Get-ContextCells $content)
        if (!$mark.Success -and $cells.Length) {
            if (!($cells -cnotmatch '\A:?-+:?\z').Count) { continue }
            $fields = @(foreach ($cell in $cells) { $contextColumns[$cell.ToLowerInvariant()] })
            $expected = if ($isEpic) { 'epic','decision','goal' } else { 'title','state','completion','action' }
            if ($cells.Length -eq $expected.Length -and !@($expected | Where-Object { !$fields.Contains($_) }).Length) {
                $header = $fields
                continue
            }
        }
        $data = Read-ContextMetadata $mark.Groups[1].Value
        if ($null -eq $data) { $data = @{} }
        $id = $data['id']
        $memberServices = $data['services']
        $knownId = Test-ContextIdentifier $id
        $knownServices = Test-ContextList $memberServices 'services'
        if (!$knownId -or !$knownServices) { $unclassified++ }

        $titleIndex = if ($null -eq $header) { 0 } else { [array]::IndexOf($header, 'title') }
        $title = if ($titleIndex -ge 0 -and $titleIndex -lt $cells.Length) { $cells[$titleIndex] } else { '' }
        $link = [regex]::Match([string]$title, '\A\[([^\]]+)\]\(([^()]+)\)\z')
        $row = @{ id = $id; services = $memberServices; parked = $section -ceq 'icebox'; data = $data }
        $allowed = if ($isEpic) { 'id','services' } else { 'id','services','needs','record','records','epics' }
        $row.valid = $knownId -and $knownServices -and $null -ne $header -and $header.Length -eq $cells.Length -and
            !@($cells -cmatch '\A\z|[\x00-\x1f]|<!--').Length -and
            !@($data.psbase.Keys | Where-Object { !$allowed.Contains($_) }).Length
        if ($row.valid) {
            for ($i = 0; $i -lt $header.Length; $i++) { $row[$header[$i]] = $cells[$i] }
            if ($isEpic) {
                $row.record = "notes/$id.md"
                $row.valid = $id -cmatch '\Aepic-[a-z0-9]+(?:-[a-z0-9]+)*\z' -and
                    $row.epic.Equals("[$id]($($row.record))") -and @('Proposed','Accepted','Declined','Complete').Contains($row.decision)
            } else {
                $file = $data['record']
                if (!$data.ContainsKey('record') -and $link.Success) { $file = $link.Groups[2].Value }
                $row.valid = @('Ideas','Ready','Doing','Review','Done').Contains($row.state) -and
                    ((!$data.ContainsKey('record') -and !$link.Success) -or (Test-ContextRecordPath $file)) -and
                    (!$link.Success -or $link.Groups[2].Value.Equals($file)) -and
                    (!$data.ContainsKey('records') -or (Test-ContextList $data['records'] 'paths')) -and
                    (!$data.ContainsKey('needs') -or (Test-ContextList $data['needs'] 'ids')) -and
                    (!$data.ContainsKey('epics') -or (Test-ContextList $data['epics'] 'ids'))
                if ($link.Success) { $row.title = $link.Groups[1].Value }
                $row.record = $file
                $row.records = [List[string]]::new()
                if ($row.valid) {
                    if ($file) { $row.records.Add($file) }
                    foreach ($other in $data['records']) {
                        if (!$row.records.Contains($other)) { $row.records.Add($other) }
                    }
                }
            }
        }
        if (!$isEpic -and !$row.valid) {
            if ($link.Success) { $title = $link.Groups[1].Value }
            $null = $ambiguous.Add($title)
            foreach ($file in @($link.Groups[2].Value, $data['record'])) {
                if (Test-ContextRecordPath $file) {
                    $null = $ambiguous.Add($file)
                    $null = $ambiguous.Add("docs/lusona/$file")
                }
            }
        }
        if (!$knownId) { continue }
        $row.kind = if ($isEpic) { 'epic' } else { 'story' }
        if (!$byId.ContainsKey($id)) { $byId[$id] = [List[object]]::new() }
        $byId[$id].Add($row)
        $rows.Add($row)
    }
    if ($unclassified) {
        $noun = if ($unclassified -eq 1) { 'row' } else { 'rows' }
        Add-ContextIssue "$unclassified unclassified queue $noun. Confirm service membership before relying on scope coverage."
    }
}

function Get-ContextFileApi {
    if ([IO.Path]::DirectorySeparatorChar -eq '/') {
        # The filesystem provider treats literal backslashes as separators.
        # Its UnixStat methods allow an exact pathname and an open descriptor.
        return (Get-Item -LiteralPath '/' -Force).UnixStat.GetType().DeclaringType
    }
    # Bind the Windows file API in memory. Windows PowerShell 5.1 would invoke
    # a separate compiler for an Add-Type source definition.
    $name = [Reflection.AssemblyName]::new('Lusona.WorkContext')
    $assembly = if ($PSVersionTable.PSEdition -eq 'Desktop') {
        # Reuse the assembly in long-lived .NET Framework processes.
        $existing = 'Lusona.WorkContextFiles' -as [type]
        if ($existing) { return $existing }
        [AppDomain]::CurrentDomain.DefineDynamicAssembly($name, [Reflection.Emit.AssemblyBuilderAccess]::Run)
    } else {
        [Reflection.Emit.AssemblyBuilder]::DefineDynamicAssembly($name, [Reflection.Emit.AssemblyBuilderAccess]::RunAndCollect)
    }
    $module = $assembly.DefineDynamicModule($name.Name)
    $type = $module.DefineType('Lusona.WorkContextFiles', 'Public, Abstract, Sealed')
    $parameters = [type[]]@([Microsoft.Win32.SafeHandles.SafeFileHandle], [Text.StringBuilder], [uint32], [uint32])
    $method = $type.DefinePInvokeMethod('GetFinalPathNameByHandleW', 'kernel32.dll', 'Public, Static, PinvokeImpl',
        'Standard', [uint32], $parameters, 'Winapi', 'Unicode')
    $method.SetImplementationFlags([Reflection.MethodImplAttributes]::PreserveSig)
    return $type.CreateType()
}

function Get-ContextWindowsPath($stream) {
    $path = [Text.StringBuilder]::new(32768)
    $count = $contextFileApi::GetFinalPathNameByHandleW($stream.SafeFileHandle, $path, $path.Capacity, 0)
    if (!$count -or $count -ge $path.Capacity) { throw 'Cannot verify the open record.' }
    return $path.ToString()
}

function Test-ContextFileHandle($stream, [string]$filename, $before, $after) {
    if (!$stream.CanSeek) { return $false }
    if ([IO.Path]::DirectorySeparatorChar -eq '/') {
        $fd = $stream.SafeFileHandle.DangerousGetHandle().ToInt64()
        $opened = $contextFileApi::GetStat("/dev/fd/$fd")
        return $opened.ItemType -eq 'File' -and $opened.DeviceId -eq $before.DeviceId -and $opened.Inode -eq $before.Inode -and
            $opened.DeviceId -eq $after.DeviceId -and $opened.Inode -eq $after.Inode
    }
    if ($stream.Length -ne $before.Length -or $stream.Length -ne $after.Length -or
            $before.CreationTimeUtc -ne $after.CreationTimeUtc -or $before.LastWriteTimeUtc -ne $after.LastWriteTimeUtc) {
        return $false
    }
    # Compare normalized handle paths exactly. The filesystem resolves case
    # aliases on ordinary Windows directories and preserves distinct names on
    # case-sensitive ones. Keep the first handle open while checking the second.
    $confirmed = [IO.File]::OpenRead($filename)
    try {
        return [string]::Equals((Get-ContextWindowsPath $stream), (Get-ContextWindowsPath $confirmed), [StringComparison]::Ordinal)
    } finally { $confirmed.Dispose() }
}

function Get-ContextFileInfo([string]$filename) {
    $parent = [IO.Path]::GetPathRoot($filename)
    $parts = $filename.Substring($parent.Length).Split([IO.Path]::DirectorySeparatorChar)
    for ($i = 0; $i -lt $parts.Length - 1; $i++) {
        $parent = [IO.Path]::Combine($parent, $parts[$i])
        $attributes = [IO.File]::GetAttributes($parent)
        if (($attributes -band [IO.FileAttributes]::ReparsePoint) -or !($attributes -band [IO.FileAttributes]::Directory)) {
            throw 'Invalid record directory.'
        }
    }
    $attributes = [IO.File]::GetAttributes($filename)
    $forbidden = [IO.FileAttributes]::ReparsePoint -bor [IO.FileAttributes]::Directory -bor [IO.FileAttributes]::Device
    if ($attributes -band $forbidden) { throw 'Invalid record file.' }
    if ([IO.Path]::DirectorySeparatorChar -eq '/') {
        $stat = $contextFileApi::GetLStat($filename)
        if ($stat.ItemType -ne 'File') { throw 'Invalid record file.' }
        return $stat
    }
    $item = [IO.FileInfo]::new($filename)
    $item.Refresh()
    return $item
}

function Read-ContextFile([string]$root, [string]$relative) {
    $filename = [IO.Path]::GetFullPath([IO.Path]::Combine($root, 'docs', 'lusona', $relative))
    $before = Get-ContextFileInfo $filename
    # On Windows, sharing only for reads prevents writing or replacing the open file.
    $stream = [IO.File]::Open($filename, 'Open', 'Read', 'Read')
    try {
        $after = Get-ContextFileInfo $filename
        if (!(Test-ContextFileHandle $stream $filename $before $after)) { throw 'The record changed during open.' }
        # Reject invalid UTF-8, including a UTF-16 BOM. Remove one UTF-8 BOM.
        $reader = [IO.StreamReader]::new($stream, [Text.UTF8Encoding]::new($false, $true), $false)
        try { $source = $reader.ReadToEnd() } finally { $reader.Dispose() }
        if ($source.Length -and $source[0] -eq [char]0xfeff) { return $source.Substring(1) }
        return $source
    } finally { $stream.Dispose() }
}

function Get-ContextSource([string]$file, [bool]$optional = $false) {
    if (!$sources.ContainsKey($file)) {
        try { $sources[$file] = Read-ContextFile $root $file }
        catch {
            $cause = $_.Exception.GetBaseException()
            $sources[$file] = $null
            if ($optional -and ($cause -is [IO.FileNotFoundException] -or $cause -is [IO.DirectoryNotFoundException])) {
                $sources[$file] = [DBNull]::Value
            }
        }
    }
    return $sources[$file]
}

function Get-ContextBlocks([string]$file, $items, $services, [string]$label, [bool]$optional = $false) {
    $source = Get-ContextSource $file $optional
    if ($source -is [DBNull]) { return }
    $warning = "Verify the scoped $label before relying on its coverage."
    if ($null -eq $source) { Add-ContextIssue $warning; return }
    $marked = $false
    $depth = 0
    $body = $null
    $nonempty = $false
    foreach ($entry in (Get-ContextLines $source)) {
        $line = $entry.Text.Trim($contextSpace)
        $marker = if (!$entry.Literal) {
            [regex]::Match($line, "(?i)<!--(?:$contextSpacePattern)*lusona(?:$contextSpacePattern)*:(?:$contextSpacePattern)*(scope|end)(?![a-zA-Z_0-9])")
        }
        if ($null -eq $marker -or !$marker.Success) {
            if ($null -ne $body) { $body.Add($entry.Text) }
            continue
        }
        if ($marker.Groups[1].Value -ieq 'scope') {
            $marked = $true
            $depth++
            $body = $null
            $start = [regex]::Match($line, '\A<!-- lusona:scope (\{[^\r\n\u2028\u2029]*\}) -->\z')
            $selector = Read-ContextMetadata $start.Groups[1].Value
            $key = if ($null -ne $selector -and $selector.psbase.Count -eq 1) { @($selector.psbase.Keys)[0] }
            $applicable = $false
            $valid = $false
            if ($depth -eq 1) {
                switch -CaseSensitive ($key) {
                    'all' { $valid = $selector['all'] -is [bool] -and $selector['all']; $applicable = $valid }
                    'items' {
                        $valid = (Test-ContextList $selector['items'] 'ids') -and $selector['items'].Length -gt 0
                        if ($valid) { $applicable = $items.Overlaps([string[]]$selector['items']) }
                    }
                    'services' {
                        $valid = Test-ContextList $selector['services'] 'services'
                        if ($valid) { $applicable = $services.Overlaps([string[]]$selector['services']) }
                    }
                }
            }
            if (!$valid) { Add-ContextIssue $warning }
            elseif ($applicable) { $body = [List[string]]::new() }
        } else {
            if (!$line.Equals('<!-- lusona:end -->') -or !$depth) { Add-ContextIssue $warning }
            else {
                $depth--
                if (!$depth -and $null -ne $body) {
                    $block = $body -join "`n"
                    if ($block.Trim($contextSpace).Length) { $nonempty = $true }
                    $block
                }
            }
            $body = $null
        }
    }
    if ($depth -or !$marked -or (!$optional -and !$nonempty)) { Add-ContextIssue $warning }
}

function Resolve-ContextRow([string]$id, [string]$kind) {
    $group = $byId[$id]
    if ($null -ne $group -and $group.Count -eq 1 -and $group[0].kind -ceq $kind -and $group[0].valid) {
        return $group[0]
    }
    Add-ContextIssue "Resolve missing, conflicting or invalid $kind $id before relying on it."
}

function Select-ContextRows([string]$mode, [string[]]$names) {
    $selected = [HashSet[string]]::new([StringComparer]::Ordinal)
    if ($mode -ceq 'story') {
        $query = $names[0]
        for ($i = 2; $i -lt $names.Length; $i++) { $null = $selected.Add($names[$i]) }
        $candidates = $byId[$query]
        if ($null -eq $candidates -and !$ambiguous.Contains($query)) {
            $candidates = @($rows | Where-Object { $_.kind -ceq 'story' -and
                ($query.Equals($_.title) -or ($_.record -and ($query.Equals($_.record) -or $query.Equals("docs/lusona/$($_.record)")))) })
        }
        $found = @(foreach ($row in $candidates) {
            if (!$selected.Count -or ((Test-ContextList $row.services 'services') -and $selected.IsSubsetOf([string[]]$row.services))) { $row }
        })
        if ($found.Length -eq 1 -and (Resolve-ContextRow $found[0].id 'story')) {
            if ($selected.Count) { $scopeServices.UnionWith($selected) }
            else { $scopeServices.UnionWith([string[]]$found[0].services) }
            return $found[0]
        }
        Add-ContextIssue 'Select one classified story by its ID, title or owning record and confirm any service names.'
    } else {
        $selected.UnionWith($names)
        foreach ($row in $rows) {
            if (!(Test-ContextList $row.services 'services') -or !$selected.Overlaps([string[]]$row.services)) { continue }
            if (!(Resolve-ContextRow $row.id $row.kind)) { continue }
            foreach ($service in $row.services) {
                if ($selected.Contains($service)) { $null = $scopeServices.Add($service) }
            }
            if ($row.kind -ceq 'epic') { if (!$epicIds.Contains($row.id)) { $epicIds.Add($row.id) } }
            else { $row }
        }
        if ($scopeServices.Count -ne $selected.Count) {
            Add-ContextIssue 'Confirm the service selection and its classified queue membership before relying on coverage.'
        }
    }
}

function Get-ContextBlockers($selectedRows) {
    $visited = [HashSet[string]]::new([StringComparer]::Ordinal)
    $visiting = [HashSet[string]]::new([StringComparer]::Ordinal)
    $stack = [Stack[object]]::new()
    for ($i = $selectedRows.Length - 1; $i -ge 0; $i--) { $stack.Push(@{ id = $selectedRows[$i].id }) }
    while ($stack.Count) {
        $frame = $stack.Pop()
        $id = $frame.id
        if ($frame.exit) {
            $null = $visiting.Remove($id)
            $null = $visited.Add($id)
            continue
        }
        if ($visited.Contains($id)) { continue }
        if ($visiting.Contains($id)) {
            Add-ContextIssue "Resolve the dependency cycle at $id before relying on readiness."
            continue
        }
        $row = Resolve-ContextRow $id 'story'
        if ($null -eq $row) { continue }
        $needs = $row.data['needs']
        if (!$itemIds.Contains($id)) {
            foreach ($file in $row.records) {
                if (!([string](Get-ContextSource $file)).Trim($contextSpace).Length) {
                    Add-ContextIssue "Verify the missing, empty or unreadable record for prerequisite $id before relying on readiness."
                    break
                }
            }
            $blocker = [ordered]@{ id = $id; owner = $row.services[0]; state = $row.state; effect = $row.action; needs = $needs }
            if ($row.parked) { $blocker.parked = $true }
            $blocker
        }
        if ($null -eq $needs) { Add-ContextIssue "Dependencies are unknown for $id. Confirm prerequisites before relying on readiness." }
        $null = $visiting.Add($id)
        $stack.Push(@{ id = $id; exit = $true })
        for ($i = $needs.Length - 1; $i -ge 0; $i--) { $stack.Push(@{ id = $needs[$i] }) }
    }
}

function Get-WorkContext([string]$root, [string]$mode, [string[]]$names) {
    $contextFileApi = Get-ContextFileApi
    $issues = [List[string]]::new()
    $rows = [List[object]]::new()
    $byId = [Dictionary[string,object]]::new([StringComparer]::Ordinal)
    $ambiguous = [HashSet[string]]::new([StringComparer]::Ordinal)
    Read-ContextQueue (Read-ContextFile $root 'work.md')

    $scopeServices = [HashSet[string]]::new([StringComparer]::Ordinal)
    $itemIds = [HashSet[string]]::new([StringComparer]::Ordinal)
    $epicIds = [List[string]]::new()
    $sources = [Dictionary[string,object]]::new([StringComparer]::Ordinal)
    $selection = @(Select-ContextRows $mode $names)
    # Order active work before parked work while preserving the queue order in each group.
    $selectedRows = @($selection | Where-Object { !$_.parked }) + @($selection | Where-Object { $_.parked })
    $result = [ordered]@{ items = @(); blockers = @(); epics = @(); product = @(); issues = $issues }
    $result.items = @(foreach ($row in $selectedRows) {
        $null = $itemIds.Add($row.id)
        $epics = $row.data['epics']
        foreach ($id in $epics) { if (!$epicIds.Contains($id)) { $epicIds.Add($id) } }
        $item = [ordered]@{
            id = $row.id; title = $row.title; state = $row.state; services = $row.services
            needs = $row.data['needs']; completion = $row.completion; action = $row.action; parked = $row.parked
        }
        if ($epics.Length) { $item.epics = $epics }
        if ($row.records.Count) {
            $ids = [HashSet[string]]::new([StringComparer]::Ordinal)
            $null = $ids.Add($row.id)
            $relevant = [HashSet[string]]::new($scopeServices, [StringComparer]::Ordinal)
            $relevant.IntersectWith([string[]]$row.services)
            $item.records = @(foreach ($file in $row.records) {
                [ordered]@{ path = $file; excerpts = @(Get-ContextBlocks $file $ids $relevant "record for $($row.id)") }
            })
        }
        $item
    })
    if ($scopeServices.Count) {
        $result.product = @(Get-ContextBlocks 'product.md' $itemIds $scopeServices 'product context' $true)
    }
    $result.epics = @(foreach ($id in $epicIds) {
        $row = Resolve-ContextRow $id 'epic'
        if ($null -eq $row) { continue }
        $epicServices = [HashSet[string]]::new([string[]]$row.services, [StringComparer]::Ordinal)
        $applicable = [HashSet[string]]::new([StringComparer]::Ordinal)
        $conflict = $false
        foreach ($linked in $selectedRows) {
            if ($null -eq $linked.data['epics'] -or !$linked.data['epics'].Contains($id)) { continue }
            if (!$epicServices.Overlaps([string[]]$linked.services)) { $conflict = $true; break }
            $null = $applicable.Add($linked.id)
        }
        if ($conflict) {
            Add-ContextIssue "Resolve conflicting service membership for epic $id before relying on it."
            continue
        }
        $epicServices.IntersectWith($scopeServices)
        [ordered]@{
            id = $id; decision = $row.decision; goal = $row.goal; record = $row.record
            excerpts = @(Get-ContextBlocks $row.record $applicable $epicServices "epic $id")
        }
    })
    $result.blockers = @(Get-ContextBlockers $selectedRows)
    return $result
}

function ConvertTo-ContextJson($value) {
    # Keep compact UTF-8 and literal Unicode identical across PowerShell versions.
    if ($null -eq $value) { return 'null' }
    if ($value -is [bool]) { return $value.ToString().ToLowerInvariant() }
    if ($value -is [string]) {
        $escape = [Text.RegularExpressions.MatchEvaluator]{
            param($match)
            switch ([int][char]$match.Value) {
                8  { return '\b' }
                9  { return '\t' }
                10 { return '\n' }
                12 { return '\f' }
                13 { return '\r' }
                34 { return '\"' }
                92 { return '\\' }
                default { return '\u{0:x4}' -f [int][char]$match.Value }
            }
        }
        $special = '["\\\x00-\x1f]|[\ud800-\udbff](?![\udc00-\udfff])|(?<![\ud800-\udbff])[\udc00-\udfff]'
        return '"' + [regex]::Replace($value, $special, $escape) + '"'
    }
    if ($value -is [Collections.IDictionary]) {
        $members = foreach ($key in $value.Keys) { '"' + $key + '":' + (ConvertTo-ContextJson $value[$key]) }
        return '{' + ($members -join ',') + '}'
    }
    $elements = foreach ($element in $value) { ConvertTo-ContextJson $element }
    return '[' + ($elements -join ',') + ']'
}

function Invoke-WorkContext([string[]]$arguments) {
    # Missing optional queue fields evaluate to null, including in strict-mode callers.
    Set-StrictMode -Off
    $root = $arguments[0]
    $mode = $arguments[1]
    $names = @($arguments | Select-Object -Skip 2)
    $absolute = if ([IO.Path]::DirectorySeparatorChar -eq '/') { $root -cmatch '\A/' } else { $root -cmatch '\A(?:[/\\]|[a-zA-Z]:[/\\])' }
    $validMode = [string]::Equals($mode, 'service') -or ([string]::Equals($mode, 'story') -and
        ($names.Length -eq 1 -or ($names.Length -ge 3 -and $names[1].Equals('service'))))
    if (!$absolute -or $root -cmatch '(?:\A|[/\\])\.\.(?:[/\\]|\z)' -or
            !$names.Length -or !$validMode -or @($names | Where-Object { !(Test-ContextName $_) }).Length) {
        [Console]::Error.Write("Use context with an absolute project root and story ID [service NAME ...] or service NAME [NAME ...].`n")
        exit 1
    }
    try {
        $result = Get-WorkContext $root $mode $names
        Write-Output (ConvertTo-ContextJson $result)
        if ($result.issues.Count) { exit 2 }
    } catch {
        [Console]::Error.Write("Could not read the local work queue as a regular UTF-8 file.`n")
        exit 1
    }
}
