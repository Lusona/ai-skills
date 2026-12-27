# Behavioral checks; generated projects stay in repository-local tmp/.
$ErrorActionPreference = 'Stop'
$repository = Split-Path -Parent $PSScriptRoot
$helper = Join-Path $repository 'plugins/lusona/scripts/work-record.ps1'
$hostExecutable = (Get-Process -Id $PID).Path
$originalPath = $env:PATH
$scratch = Join-Path $repository ('tmp/work-record-powershell-test.' + [Guid]::NewGuid().ToString('N'))
[IO.Directory]::CreateDirectory($scratch) | Out-Null
$utf8 = New-Object Text.UTF8Encoding($false)
[Console]::OutputEncoding = $utf8
$script:checks = 0

function Equal($actual, $expected) {
    $script:checks++
    if ($actual -cne $expected) { throw "Expected <$expected>, got <$actual>" }
}
function Write-Text($path, $value) { [IO.File]::WriteAllText($path, $value, $utf8) }
function Get-EncodedInvocation([string[]]$arguments, [string]$entry = $helper, [string]$setup = '') {
    # EncodedCommand preserves empty, quoted and multiline arguments on Windows PowerShell 5.1.
    $literals = @($arguments | ForEach-Object { "'" + $_.Replace("'", "''") + "'" })
    $source = $setup + "`n" + '$invocationArguments = @(' + ($literals -join ',') + "); & '" + $entry.Replace("'", "''") + "' @invocationArguments; exit " + '$LASTEXITCODE'
    return [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($source))
}
function Invoke-Helper([string[]]$arguments, [int]$code = 0, [string]$entry = $helper, [string]$setup = '') {
    $encoded = Get-EncodedInvocation $arguments $entry $setup
    $priorPreference = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    $output = & $hostExecutable -NoProfile -NonInteractive -EncodedCommand $encoded 2> (Join-Path $scratch 'stderr.txt')
    $actualCode = $LASTEXITCODE
    $ErrorActionPreference = $priorPreference
    if ($actualCode -ne $code) {
        throw "Command [$($arguments -join ', ')] expected exit $code, got $actualCode. Output: $output. Error: $([IO.File]::ReadAllText((Join-Path $scratch 'stderr.txt')))"
    }
    Equal $actualCode $code
    return ($output -join "`n")
}
function Reject([string[]]$arguments) { Invoke-Helper $arguments 1 | Out-Null }
function Reject-Inventory([string[]]$arguments, [string]$setup = '') {
    Equal (Invoke-Helper $arguments 1 $helper $setup) ''
    Equal ([IO.File]::ReadAllText((Join-Path $scratch 'stderr.txt')).Length -gt 0) $true
}
function Expect-Inventory([string[]]$arguments, [string[]]$expected) {
    $output = Invoke-Helper $arguments
    Equal ($output.StartsWith('[') -and $output.EndsWith(']')) $true
    $actual = @($output | ConvertFrom-Json)
    Equal $actual.Count $expected.Count
    for ($i = 0; $i -lt $expected.Count; $i++) {
        Equal ($actual[$i] -is [string]) $true
        Equal $actual[$i] $expected[$i]
    }
}
function Expect-RevisionCheck([string[]]$arguments, [int]$code, [string]$ruling, [object[]]$issues) {
    $result = Invoke-Helper $arguments $code | ConvertFrom-Json
    Equal $result.ruling_sha256 $ruling
    Equal ($result.outstanding -is [array]) $true
    Equal $result.outstanding.Count $issues.Count
    for ($i = 0; $i -lt $issues.Count; $i++) {
        foreach ($field in $issues[$i].Keys) {
            Equal ([string]::Equals($result.outstanding[$i].$field, $issues[$i][$field], [StringComparison]::Ordinal)) $true
            if ($null -eq $issues[$i][$field]) { Equal ($null -eq $result.outstanding[$i].$field) $true }
        }
    }
}
function Revision-Case([string]$description, [scriptblock]$check) {
    try { & $check }
    catch { $revisionFailures.Add("$description - $($_.Exception.Message)") }
}
function Start-Helper([string[]]$arguments) {
    $configuration = New-Object Diagnostics.ProcessStartInfo
    $configuration.FileName = $hostExecutable
    $configuration.Arguments = '-NoProfile -NonInteractive -EncodedCommand ' + (Get-EncodedInvocation $arguments)
    $configuration.UseShellExecute = $false
    $configuration.CreateNoWindow = $true
    $configuration.RedirectStandardOutput = $true
    $configuration.RedirectStandardError = $true
    $configuration.StandardOutputEncoding = $utf8
    $process = New-Object Diagnostics.Process
    $process.StartInfo = $configuration
    $null = $process.Start()
    return $process
}

try {
    # Revision coverage: independent known digests and all targeted red/green cases.
    $revisionProject = Join-Path $scratch 'revision project'
    [IO.Directory]::CreateDirectory((Join-Path $revisionProject 'docs/lusona/notes')) | Out-Null
    [IO.Directory]::CreateDirectory((Join-Path $revisionProject 'docs/agent')) | Out-Null
    $reviewRelative = 'docs/lusona/notes/revision ledger.json'
    $reviewFile = Join-Path $revisionProject $reviewRelative
    $revisionArgs = @('revision-check', $revisionProject, $reviewRelative)
    $ruling = '76ecfc41b36405b9e55d6dcee9159e7841498d6acb4652ecbaa81ea19d2607a4'
    $changedRuling = 'f16fb337a90466eccdd63c89ccc8409057b22f11a27890bfac286ff267b3ee2f'
    $oldDigest = '117c5d6a0f57e8e25b4b29cfd7db1d73c3c5e5dbf67fbcb33d218bc295c32d25'
    $newDigest = '7aa7a5359173d05b63cfd682e3c38487f3cb4f7f1d60659fe59fab1505977d4c'
    $binaryDigest = '47ffa3ea45a70b8a41c2c0825df323c00a8b7a01c1ea06083cc41dddcc001123'
    $emptyDigest = 'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855'
    $workPath = 'docs/lusona/work.md'
    $workFile = Join-Path $revisionProject $workPath
    $contractFile = Join-Path $revisionProject 'AGENTS.md'
    $newPath = 'docs/agent/unlinked old.md'
    $newFile = Join-Path $revisionProject $newPath
    $renamedPath = 'docs/lusona/renamed.md'
    $renamedFile = Join-Path $revisionProject $renamedPath
    $revisionLedger = [ordered]@{
        version = '1'; id = 'delivery'; previous = 'Mail a PDF.'; direction = 'Use the billing page.'
        authority = 'Founder, Dec 11.'; contracts = @('AGENTS.md'); reviews = @()
    }
    $contractReview = [ordered]@{ path = 'AGENTS.md'; ruling_sha256 = $ruling; sha256 = $binaryDigest; disposition = 'unaffected'; reason = 'No impact.' }
    $workReview = [ordered]@{ path = $workPath; ruling_sha256 = $ruling; sha256 = $oldDigest; disposition = 'reconciled'; reason = 'Updated.' }
    function Save-RevisionFixture { Write-Text $reviewFile ($revisionLedger | ConvertTo-Json -Depth 10 -Compress) }
    $revisionFailures = [System.Collections.Generic.List[string]]::new()
    [IO.File]::WriteAllBytes($contractFile, [byte[]]@(0, 255, 1))
    Write-Text $workFile "old`r`n"
    Save-RevisionFixture
    Revision-Case 'missing reviews' {
        Expect-RevisionCheck $revisionArgs 2 $ruling @(
            @{ path = 'AGENTS.md'; reason = 'missing-review'; sha256 = $binaryDigest },
            @{ path = $workPath; reason = 'missing-review'; sha256 = $oldDigest }
        )
    }
    $revisionLedger.reviews = @($workReview, $contractReview)
    Save-RevisionFixture
    Revision-Case 'complete, read-only, ledger not inventoried' {
        $ledgerBefore = [IO.File]::ReadAllText($reviewFile)
        Expect-RevisionCheck $revisionArgs 0 $ruling @()
        Equal ([IO.File]::ReadAllText($reviewFile)) $ledgerBefore
        Equal ([IO.File]::ReadAllText($workFile)) "old`r`n"
    }
    $revisionLedger.direction = 'Use the billing portal.'
    Save-RevisionFixture
    Revision-Case 'changed ruling' {
        Expect-RevisionCheck $revisionArgs 2 $changedRuling @(
            @{ path = 'AGENTS.md'; reason = 'changed-ruling'; sha256 = $binaryDigest },
            @{ path = $workPath; reason = 'changed-ruling'; sha256 = $oldDigest }
        )
    }
    $revisionLedger.direction = 'Use the billing page.'
    Save-RevisionFixture
    Write-Text $newFile ''
    Revision-Case 'new unlinked record' {
        Expect-RevisionCheck $revisionArgs 2 $ruling @(@{ path = $newPath; reason = 'missing-review'; sha256 = $emptyDigest })
    }
    [IO.File]::Delete($newFile)
    Write-Text $workFile "new`n"
    Revision-Case 'changed content' {
        Expect-RevisionCheck $revisionArgs 2 $ruling @(@{ path = $workPath; reason = 'changed-content'; sha256 = $newDigest })
    }
    Write-Text $workFile "old`r`n"
    [IO.File]::Move($workFile, $renamedFile)
    Revision-Case 'rename' {
        Expect-RevisionCheck $revisionArgs 2 $ruling @(
            @{ path = $renamedPath; reason = 'missing-review'; sha256 = $oldDigest },
            @{ path = $workPath; reason = 'removed'; sha256 = $null }
        )
    }
    [IO.File]::Delete($renamedFile)
    $workReview.disposition = 'historical'
    Save-RevisionFixture
    Revision-Case 'removed historical review' {
        Expect-RevisionCheck $revisionArgs 2 $ruling @(@{ path = $workPath; reason = 'removed'; sha256 = $null })
    }
    $revisionLedger.reviews = @($contractReview)
    Save-RevisionFixture
    Revision-Case 'acknowledged deletion' { Expect-RevisionCheck $revisionArgs 0 $ruling @() }
    Write-Text $workFile "old`r`n"
    $workReview.disposition = 'unresolved'
    $workReview.reason = 'Requires billing team decision.'
    $workReview.owner = 'Billing team'
    $workReview.blocks = 'Delivery implementation'
    $revisionLedger.reviews = @($workReview, $contractReview)
    Save-RevisionFixture
    Revision-Case 'unresolved despite current hashes' {
        Expect-RevisionCheck $revisionArgs 2 $ruling @(
            @{ path = $workPath; reason = 'unresolved'; sha256 = $oldDigest; owner = 'Billing team'; blocks = 'Delivery implementation'; detail = 'Requires billing team decision.' }
        )
    }
    $workReview.disposition = 'reconciled'
    Save-RevisionFixture
    Revision-Case 'complete after resolution' { Expect-RevisionCheck $revisionArgs 0 $ruling @() }
    if ($revisionFailures.Count -gt 0) { throw ($revisionFailures -join "`n") }
    # Invalid ledgers must have no stdout or successful inventory, even if all current hashes match.
    $revisionLedger.contracts = @('missing.txt')
    Save-RevisionFixture
    Reject-Inventory $revisionArgs
    Equal ([IO.File]::ReadAllText((Join-Path $scratch 'stderr.txt')).Contains('missing.txt')) $true
    $revisionLedger.contracts = @('AGENTS.md', 'AGENTS.md')
    Save-RevisionFixture
    Reject-Inventory $revisionArgs
    $revisionLedger.contracts = @($reviewRelative)
    Save-RevisionFixture
    Reject-Inventory $revisionArgs
    $revisionLedger.contracts = @('AGENTS.md')
    $revisionLedger.reviews = @($workReview, $workReview, $contractReview)
    Save-RevisionFixture
    Reject-Inventory $revisionArgs
    $revisionLedger.reviews = @($workReview, $contractReview)
    $workReview.path = $reviewRelative
    Save-RevisionFixture
    Reject-Inventory $revisionArgs
    $workReview.path = '../untrusted.md'
    Save-RevisionFixture
    Reject-Inventory $revisionArgs
    $workReview.path = $workPath
    $workReview.disposition = 'unresolved'
    $workReview.owner = ' '
    Save-RevisionFixture
    Reject-Inventory $revisionArgs
    $workReview.disposition = 'reconciled'
    $workReview.owner = 'Billing team'
    Save-RevisionFixture
    $validLedger = [IO.File]::ReadAllText($reviewFile)
    foreach ($invalid in @(
        '', '[]', ('[' + $validLedger + ']'), ($validLedger + '{}'),
        ($validLedger.Substring(0, $validLedger.Length - 1) + ',}'),
        $validLedger.Replace('"version":"1"', '"version":01'),
        $validLedger.Replace('"version":"1"', '"version":1'),
        $validLedger.Replace('"version":"1"', '"version":1.0'),
        $validLedger.Replace('"version":"1"', '"version":"1.0"'),
        $validLedger.Replace('"version":"1"', '"version":"1\u00ad"'),
        $validLedger.Replace('"version":"1"', '"Version":"1"'),
        $validLedger.Replace('"id":"delivery"', '"id":"\u0000"'),
        $validLedger.Replace('"id":"delivery"', '"id":"\uD800"'),
        $validLedger.Replace('"id":"delivery"', '"id":" "'),
        $validLedger.Replace('"id":"delivery"', '"id":null'),
        $validLedger.Replace('"contracts":["AGENTS.md"]', '"contracts":"AGENTS.md"'),
        $validLedger.Replace('"contracts":["AGENTS.md"]', '"contracts":["AGENTS.md",]'),
        $validLedger.Replace('"version":"1"', '"version":1 0'),
        $validLedger.Replace('"version":"1"', '"version":NaN'),
        $validLedger.Replace('"sha256":"' + $oldDigest, '"sha256":"' + $oldDigest.ToUpperInvariant()),
        $validLedger.Replace('"reason":"Requires billing team decision."', '"reason":"\t"'),
        ([string][char]0xfeff + $validLedger)
    )) {
        Write-Text $reviewFile $invalid
        Reject-Inventory $revisionArgs
    }
    Write-Text $reviewFile $validLedger
    Expect-RevisionCheck $revisionArgs 0 $ruling @()
    Write-Text $reviewFile $validLedger.Replace('"version":"1"', '"version":"\u0031"')
    Expect-RevisionCheck $revisionArgs 0 $ruling @()
    Reject-Inventory @('revision-check', $revisionProject, './' + $reviewRelative)
    Reject-Inventory @('revision-check', $revisionProject, $workPath)
    Reject-Inventory @('revision-check', $revisionProject)
    Reject-Inventory ($revisionArgs + 'extra')
    $revisionLedger.contracts = @()
    $revisionLedger.reviews = @()
    [IO.File]::Delete($workFile)
    Save-RevisionFixture
    Expect-RevisionCheck $revisionArgs 0 $ruling @()
    # Native JSON string decoding must preserve ISO-date text, escapes and Unicode exactly.
    $escapedLedger = '{"version":"1","ID":"ignored","id":"wrong","id":"2026-12-11T00:00:00Z","previous":"\/Date(1)\/","direction":"A\r\n\uD83D\uDE00\t\\\"\/","authority":"Founder\u00ad","contracts":[],"reviews":[],"__type":1,"unknown":{"nested":[true,false,null,{},[]]}}'
    Write-Text $reviewFile $escapedLedger
    Expect-RevisionCheck $revisionArgs 0 'd778436e8e4aaf306e67ff7c1222a96c24efbc140d8932f561873ddadc0046e2' @()
    $deepPrefix = $escapedLedger.Substring(0, $escapedLedger.Length - 1) + ',"deep":'
    Write-Text $reviewFile ($deepPrefix + ('[' * 99) + '0' + (']' * 99) + '}')
    Expect-RevisionCheck $revisionArgs 0 'd778436e8e4aaf306e67ff7c1222a96c24efbc140d8932f561873ddadc0046e2' @()
    Write-Text $reviewFile ($deepPrefix + ('[' * 100) + '0' + (']' * 100) + '}')
    Reject-Inventory $revisionArgs
    if ([IO.Path]::DirectorySeparatorChar -eq '/') {
        # A literal whitespace-only filename is a valid explicit W1 contract.
        $whitespaceFile = [IO.Path]::Combine($revisionProject, ' ')
        Write-Text $whitespaceFile ''
        try {
            $revisionLedger.contracts = @(' ')
            $revisionLedger.reviews = @(@{path = ' '; ruling_sha256 = $ruling; sha256 = $emptyDigest; disposition = 'unaffected'; reason = 'Reviewed.'})
            Save-RevisionFixture
            Expect-RevisionCheck $revisionArgs 0 $ruling @()
        } finally { [IO.File]::Delete($whitespaceFile) }
    }
    $revisionLedger.contracts = @()
    $revisionLedger.reviews = @()
    Save-RevisionFixture
    $upperCasePath = 'docs/agent/Case.md'
    $lowerCasePath = 'docs/agent/case.md'
    $upperCaseFile = Join-Path $revisionProject $upperCasePath
    $lowerCaseFile = Join-Path $revisionProject $lowerCasePath
    Write-Text $upperCaseFile ''
    if (-not [IO.File]::Exists($lowerCaseFile)) {
        Write-Text $lowerCaseFile ''
        try {
            Expect-RevisionCheck $revisionArgs 2 $ruling @(
                @{ path = $upperCasePath; reason = 'missing-review'; sha256 = $emptyDigest },
                @{ path = $lowerCasePath; reason = 'missing-review'; sha256 = $emptyDigest }
            )
            $revisionLedger.reviews = @(
                @{ path = $upperCasePath; ruling_sha256 = $ruling; sha256 = $emptyDigest; disposition = 'historical'; reason = 'Old text.' },
                @{ path = $lowerCasePath; ruling_sha256 = $ruling; sha256 = $emptyDigest; disposition = 'unaffected'; reason = 'No impact.' }
            )
            Save-RevisionFixture
            Expect-RevisionCheck $revisionArgs 0 $ruling @()
        } finally { [IO.File]::Delete($lowerCaseFile) }
    }
    [IO.File]::Delete($upperCaseFile)
    $revisionLedger.reviews = @()
    Save-RevisionFixture

    # Inventory includes old, unlinked, hidden and untracked files without changing the project.
    $inventoryProject = Join-Path $scratch 'inventory project'
    [IO.Directory]::CreateDirectory($inventoryProject) | Out-Null
    $inventory = @('revision-inventory', $inventoryProject)
    Equal (Invoke-Helper $inventory) '[]'
    Equal (Test-Path -LiteralPath (Join-Path $inventoryProject 'docs')) $false
    $privateUse = [string][char]0xe000
    $supplementary = [char]::ConvertFromUtf32(0x10000)
    $similarArchive = 'docs/lusona/arch' + [char]0x00ad + 'ive/review.md'
    $inventoryExpected = @(
        'docs/agent/legacy/hidden/.note.md',
        'docs/agent/old plans/review.md',
        'docs/lusona/.hidden.md',
        $similarArchive,
        'docs/lusona/history/2020-01-week-01.md',
        'docs/lusona/notes/deep/archive/previous.md',
        'docs/lusona/specs/[unlinked].md',
        'docs/lusona/work.md',
        "docs/lusona/$privateUse.md",
        "docs/lusona/$supplementary.md"
    )
    $extras = @('docs/agent/visuals/reference.html', 'docs/lusona/evidence/accepted.json', 'other/[contract].txt')
    $excluded = @(
        'docs/lusona/archive/secret.md', 'docs/agent/Archive/secret.md',
        'docs/lusona/evidence/report.md', 'docs/agent/evidence/report.md',
        'docs/lusona/visuals/page.md', 'docs/agent/visuals/page.md',
        'docs/lusona/notes/upper.MD', 'docs/lusona/notes/backup.md.bak', 'other/ignored.md'
    )
    foreach ($name in ($inventoryExpected + $extras + $excluded)) {
        $file = Join-Path $inventoryProject $name
        [IO.Directory]::CreateDirectory((Split-Path -Parent $file)) | Out-Null
        Write-Text $file 'unchanged inventory content'
    }
    [IO.Directory]::CreateDirectory((Join-Path $inventoryProject 'docs/lusona/folder.md')) | Out-Null
    Expect-Inventory $inventory $inventoryExpected
    $all = @(
        'docs/agent/legacy/hidden/.note.md',
        'docs/agent/old plans/review.md',
        'docs/agent/visuals/reference.html',
        'docs/lusona/.hidden.md',
        $similarArchive,
        'docs/lusona/evidence/accepted.json',
        'docs/lusona/history/2020-01-week-01.md',
        'docs/lusona/notes/deep/archive/previous.md',
        'docs/lusona/specs/[unlinked].md',
        'docs/lusona/work.md',
        "docs/lusona/$privateUse.md",
        "docs/lusona/$supplementary.md",
        'other/[contract].txt'
    )
    Expect-Inventory ($inventory + $extras + @('docs/lusona/work.md', $extras[0], $similarArchive)) $all
    foreach ($name in ($inventoryExpected + $extras + $excluded)) {
        Equal ([IO.File]::ReadAllText((Join-Path $inventoryProject $name))) 'unchanged inventory content'
    }
    foreach ($bad in @(
        '', '/docs/lusona/work.md', 'C:work.md', 'C:/docs/lusona/work.md', 'docs\lusona\work.md',
        './docs/lusona/work.md', 'docs/./lusona/work.md', 'docs/lusona/notes/../work.md',
        'docs//lusona/work.md', 'docs/lusona/work.md/', 'docs/lusona/missing.md',
        'docs/lusona/folder.md', 'docs/lusona/archive/secret.md', 'docs/agent/Archive/secret.md',
        'docs/agent/archive/secret.md', 'docs/lusona/WORK.md'
    )) {
        Reject-Inventory ($inventory + @($bad))
    }
    Reject-Inventory @('revision-inventory')
    Reject-Inventory @('revision-inventory', (Join-Path $scratch 'missing-root'))
    # Test pruning and error propagation without relying on local permission policy.
    $deniedListing = @'
function Get-ChildItem {
    param([string]$LiteralPath, [switch]$Force)
    if ($LiteralPath -match '[/\\]docs[/\\](agent|lusona)[/\\](archive|evidence|visuals)$') { throw "Pruned directory was traversed: $LiteralPath" }
    Microsoft.PowerShell.Management\Get-ChildItem -LiteralPath $LiteralPath -Force:$Force
}
'@
    Equal ((Invoke-Helper $inventory 0 $helper $deniedListing | ConvertFrom-Json) -join '|') ($inventoryExpected -join '|')
    $failedListing = @'
function Get-ChildItem {
    param([string]$LiteralPath, [switch]$Force)
    if ($LiteralPath -match '[/\\]notes$') { throw "Simulated directory listing failure." }
    Microsoft.PowerShell.Management\Get-ChildItem -LiteralPath $LiteralPath -Force:$Force
}
'@
    Reject-Inventory $inventory $failedListing
    $singletonProject = Join-Path $scratch 'singleton project'
    [IO.Directory]::CreateDirectory($singletonProject) | Out-Null
    Write-Text (Join-Path $singletonProject 'contract') 'one'
    Expect-Inventory @('revision-inventory', $singletonProject, 'contract') @('contract')
    Write-Text (Join-Path $singletonProject 'docs') 'not a directory'
    Reject-Inventory @('revision-inventory', $singletonProject, 'contract')
    [IO.File]::Delete((Join-Path $singletonProject 'docs'))
    if ([IO.Path]::DirectorySeparatorChar -eq '/') {
        $badRoot = [IO.Path]::Combine($scratch, 'literal\root')
        [IO.Directory]::CreateDirectory($badRoot) | Out-Null
        try {
            Reject-Inventory @('revision-inventory', $badRoot)
            $badLocation = "[IO.Directory]::SetCurrentDirectory('" + $badRoot.Replace("'", "''") + "')"
            Reject-Inventory @('revision-inventory', '.') $badLocation
        } finally {
            [IO.Directory]::Delete($badRoot)
        }
        # POSIX special files are neither records nor valid explicit contract sources.
        if (Get-Command mkfifo -ErrorAction SilentlyContinue) {
            $fifo = Join-Path $inventoryProject 'docs/lusona/pipe.md'
            & mkfifo $fifo
            Equal $LASTEXITCODE 0
            Expect-Inventory $inventory $inventoryExpected
            Reject-Inventory ($inventory + 'docs/lusona/pipe.md')
            [IO.File]::Delete($fifo)
        }
        $unportable = [IO.Path]::Combine($inventoryProject, 'docs/lusona/back\slash.md')
        Write-Text $unportable 'nonportable record'
        Reject-Inventory $inventory
        [IO.File]::Delete($unportable)
        $quoted = "docs/lusona/quoted`"-tab`t-line`n.md"
        Write-Text (Join-Path $inventoryProject $quoted) 'quoted record'
        $quotedExpected = @($inventoryExpected[0..5]) + $quoted + @($inventoryExpected[6..9])
        Expect-Inventory $inventory $quotedExpected
        [IO.File]::Delete((Join-Path $inventoryProject $quoted))
        if (Get-Command bash -ErrorAction SilentlyContinue) {
            $sourceDirectory = Join-Path $inventoryProject 'docs/lusona'
            # Create a filename that cannot round-trip through a UTF-8 JSON string.
            & bash -c 'touch "$1/invalid-$(printf "\377").md"' -- $sourceDirectory
            try {
                Equal $LASTEXITCODE 0
                Reject-Inventory $inventory
            } finally {
                & bash -c 'rm -- "$1/invalid-$(printf "\377").md"' -- $sourceDirectory
            }
        }
    }

    Equal (Invoke-Helper @('slug', '  JS/TS path aliases!  ')) 'js-ts-path-aliases'
    Equal (Invoke-Helper @('slug', "Rust`n`nbackend")) 'rust-backend'
    Equal (Invoke-Helper @('slug', ([char]0x130 + ' ABC ' + [char]0x00e9))) 'abc'
    Reject @('slug', '!!!')
    Reject @('unknown')
    Reject @('slug')
    foreach ($pair in @('01:01', '07:01', '08:02', '14:02', '15:03', '21:03', '22:04', '28:04', '29:05', '30:05')) {
        $parts = $pair.Split(':')
        Equal (Invoke-Helper @('history-path', "2026-09-$($parts[0])")) "docs/lusona/history/2026-09-week-$($parts[1]).md"
    }
    Equal (Invoke-Helper @('history-path', '0001-01-01')) 'docs/lusona/history/0001-01-week-01.md'
    Equal (Invoke-Helper @('history-path', '2000-02-29')) 'docs/lusona/history/2000-02-week-05.md'
    foreach ($date in @('', '0000-01-01', '1900-02-29', '2026-02-29', '2026-04-31', '2026-13-01', '26-01-01')) { Reject @('history-path', $date) }
    $project = Join-Path $scratch 'project with spaces'
    [IO.Directory]::CreateDirectory($project) | Out-Null
    $history = Invoke-Helper @('init-history', $project, '2026-09-10')
    Equal $history (Join-Path $project 'docs/lusona/history/2026-09-week-02.md')
    $notes = Invoke-Helper @('init-notes', $project, 'rust-backend')
    foreach ($item in @(@('init-history', '2026-09-14', $history), @('init-notes', 'rust-backend', $notes))) {
        $before = [IO.File]::ReadAllText($item[2]) + "`nKeep this evidence.`n"
        Write-Text $item[2] $before
        Equal (Invoke-Helper @($item[0], $project, $item[1])) $item[2]
        Equal ([IO.File]::ReadAllText($item[2])) $before
    }
    foreach ($slug in @('../escape', 'MixedCase', 'a--b', ('caf' + [char]0xe9))) { Reject @('init-notes', $project, $slug) }
    Reject @('init-history', (Join-Path $scratch 'missing'), '2026-09-10')
    $bundle = Join-Path $scratch 'relocated plugin'
    [IO.Directory]::CreateDirectory((Join-Path $bundle 'scripts')) | Out-Null
    [IO.Directory]::CreateDirectory((Join-Path $bundle 'templates')) | Out-Null
    Copy-Item -LiteralPath $helper -Destination (Join-Path $bundle 'scripts/work-record.ps1')
    foreach ($name in @('history', 'notes', 'spec', 'adr')) {
        $original = [IO.File]::ReadAllText((Join-Path $repository "plugins/lusona/templates/$name.md.template"))
        Write-Text (Join-Path $bundle "templates/$name.md.template") ($original + "`nBundle-specific $name content.`n")
    }
    $relocated = Join-Path $bundle 'scripts/work-record.ps1'
    $relocatedHistory = Invoke-Helper @('init-history', $project, '2026-09-15') 0 $relocated
    Equal ([IO.File]::ReadAllText($relocatedHistory).Contains('Bundle-specific history content.')) $true
    $relocatedNotes = Invoke-Helper @('init-notes', $project, 'probe') 0 $relocated
    Equal ([IO.File]::ReadAllText($relocatedNotes).Contains('Bundle-specific notes content.')) $true
    # init-queue creates only the bundled work queue and preserves an existing one.
    $queueProject = Join-Path $scratch 'queue project'
    [IO.Directory]::CreateDirectory($queueProject) | Out-Null
    $queueTemplate = Join-Path $repository 'plugins/lusona/templates/work.md.template'
    $queue = Invoke-Helper @('init-queue', $queueProject)
    Equal $queue (Join-Path $queueProject 'docs/lusona/work.md')
    Equal ([Convert]::ToBase64String([IO.File]::ReadAllBytes($queue))) ([Convert]::ToBase64String([IO.File]::ReadAllBytes($queueTemplate)))
    Equal ((@(Get-ChildItem -LiteralPath (Join-Path $queueProject 'docs') -Recurse -Force | ForEach-Object { $_.FullName }) | Sort-Object) -join '|') ((Join-Path $queueProject 'docs/lusona'), $queue -join '|')
    Write-Text $queue "Existing queue content`n"
    Equal (Invoke-Helper @('init-queue', $queueProject)) $queue
    Equal ([IO.File]::ReadAllText($queue)) "Existing queue content`n"
    Equal @(Get-ChildItem -LiteralPath (Join-Path $queueProject 'docs/lusona') -Force).Count 1
    Reject @('init-queue')
    Reject @('init-queue', $queueProject, 'extra')
    Reject @('init-queue', (Join-Path $scratch 'missing'))
    Reject @('init-queue', $queue)
    [IO.File]::Delete($queue)
    [IO.Directory]::CreateDirectory($queue) | Out-Null
    Reject @('init-queue', $queueProject)
    [IO.Directory]::Delete($queue)
    Write-Text (Join-Path $bundle 'templates/work.md.template') ([IO.File]::ReadAllText($queueTemplate) + "`nBundle-specific queue content.`n")
    $relocatedQueue = Invoke-Helper @('init-queue', $queueProject) 0 $relocated
    Equal ([IO.File]::ReadAllText($relocatedQueue).Contains('Bundle-specific queue content.')) $true
    [IO.File]::Delete($queue)
    foreach ($kind in @('change', 'adr')) {
        $response = (Invoke-Helper @("init-$kind", $project, 'add-python-support', '2026-09-26')) | ConvertFrom-Json
        $directory = if ($kind -eq 'change') { 'specs' } else { 'adr' }
        Equal $response.status 'created'
        Equal $response.path (Join-Path $project "docs/lusona/$directory/20260926-add-python-support.md")
        $before = [IO.File]::ReadAllText($response.path)
        Equal $before.Contains('Created: 2026-09-26') $true
        Equal $before.Contains('Updated: 2026-09-26') $true
        $conflict = (Invoke-Helper @("init-$kind", $project, 'add-python-support', '2026-09-26') 3) | ConvertFrom-Json
        Equal $conflict.status 'conflict'
        Equal $conflict.path $response.path
        Equal ([IO.File]::ReadAllText($response.path)) $before
        foreach ($slug in @('../escape', 'MixedCase', 'a--b')) {
            Equal ((Invoke-Helper @("init-$kind", $project, $slug, '2026-09-26') 1 | ConvertFrom-Json).status) 'error'
        }
        Equal ((Invoke-Helper @("init-$kind", $project, 'invalid-date', '2026-02-29') 1 | ConvertFrom-Json).status) 'error'
        Equal ((Invoke-Helper @("init-$kind") 1 | ConvertFrom-Json).status) 'error'
        $directoryConflict = Join-Path $project "docs/lusona/$directory/20260926-directory.md"
        [IO.Directory]::CreateDirectory($directoryConflict) | Out-Null
        Equal ((Invoke-Helper @("init-$kind", $project, 'directory', '2026-09-26') 3 | ConvertFrom-Json).status) 'conflict'
        $relocatedRecord = Invoke-Helper @("init-$kind", $project, 'relocated', '0001-01-01') 0 $relocated | ConvertFrom-Json
        $templateName = if ($kind -eq 'change') { 'spec' } else { 'adr' }
        Equal ([IO.File]::ReadAllText($relocatedRecord.path).Contains("Bundle-specific $templateName content.")) $true
        $today = [datetime]::Now.ToString('yyyyMMdd', [Globalization.CultureInfo]::InvariantCulture)
        $defaultRecord = Invoke-Helper @("init-$kind", $project, 'default-date') | ConvertFrom-Json
        Equal $defaultRecord.path (Join-Path $project "docs/lusona/$directory/$today-default-date.md")
        $raceArguments = @("init-$kind", $project, 'same-function', '2026-09-26')
        $first = Start-Helper $raceArguments
        $second = Start-Helper $raceArguments
        try {
            $firstOutput = $first.StandardOutput.ReadToEnd()
            $secondOutput = $second.StandardOutput.ReadToEnd()
            $first.WaitForExit()
            $second.WaitForExit()
            Equal ((@($first.ExitCode, $second.ExitCode) | Sort-Object) -join ',') '0,3'
            Equal ((@(($firstOutput | ConvertFrom-Json).status, ($secondOutput | ConvertFrom-Json).status) | Sort-Object) -join ',') 'conflict,created'
            $racePath = Join-Path $project "docs/lusona/$directory/20260926-same-function.md"
            Equal ([IO.File]::ReadAllText($racePath)) ($before.Replace('20260926-add-python-support', '20260926-same-function'))
        } finally { $first.Dispose(); $second.Dispose() }
    }
    # Quotes, backslashes and newlines are legal path characters on Unix; Windows excludes them.
    $unicodeName = 'unicode-' + [char]0x65e5 + [char]0x672c + [char]::ConvertFromUtf32(0x1f680)
    $unusualName = if ([IO.Path]::DirectorySeparatorChar -eq '/') { "quoted`"-backslash\-newline`nproject-$unicodeName" } else { "apostrophe'-$unicodeName" }
    $unusual = Join-Path $scratch $unusualName
    [IO.Directory]::CreateDirectory($unusual) | Out-Null
    $unusualResponse = Invoke-Helper @('init-change', $unusual, 'json-path', '2026-09-26') | ConvertFrom-Json
    Equal $unusualResponse.path (Join-Path $unusual 'docs/lusona/specs/20260926-json-path.md')
    Equal ((Invoke-Helper @('init-change', (Join-Path $scratch 'missing'), 'valid-slug') 1 | ConvertFrom-Json).status) 'error'
    $blocked = Join-Path $scratch 'blocked'
    [IO.Directory]::CreateDirectory($blocked) | Out-Null
    Write-Text (Join-Path $blocked 'docs') 'preserve'
    Equal ((Invoke-Helper @('init-change', $blocked, 'write-failure') 1 | ConvertFrom-Json).status) 'error'
    Equal ([IO.File]::ReadAllText((Join-Path $blocked 'docs'))) 'preserve'
    # Inject an exclusive-open race with Windows' exception type, through the real CLI.
    $directoryRace = @'
function New-Object {
    param([string]$TypeName, [object[]]$ArgumentList)
    if ($TypeName -eq 'IO.FileStream') {
        [IO.Directory]::CreateDirectory($ArgumentList[0]) | Out-Null
        throw (New-Object UnauthorizedAccessException 'Simulated directory race at exclusive open.')
    }
    Microsoft.PowerShell.Utility\New-Object -TypeName $TypeName -ArgumentList $ArgumentList
}
'@
    $raceResponse = Invoke-Helper @('init-change', $project, 'directory-race', '2026-09-26') 3 $helper $directoryRace | ConvertFrom-Json
    Equal $raceResponse.status 'conflict'
    Equal ([IO.Directory]::Exists($raceResponse.path)) $true
    # A failure after ownership is acquired must stay error1 and remove partial output.
    $writeFailure = @'
function New-Object {
    param([string]$TypeName, [object[]]$ArgumentList)
    if ($TypeName -eq 'IO.FileStream') {
        [IO.File]::WriteAllText($ArgumentList[0], 'partial')
        $stream = [pscustomobject]@{}
        $stream | Add-Member ScriptMethod Write { throw (New-Object IO.IOException 'Simulated write failure.') }
        $stream | Add-Member ScriptMethod Flush { }
        $stream | Add-Member ScriptMethod Dispose { }
        return $stream
    }
    Microsoft.PowerShell.Utility\New-Object -TypeName $TypeName -ArgumentList $ArgumentList
}
'@
    $failedWrite = Invoke-Helper @('init-change', $project, 'failed-write', '2026-09-26') 1 $helper $writeFailure | ConvertFrom-Json
    Equal $failedWrite.status 'error'
    Equal (Test-Path -LiteralPath $failedWrite.path) $false
    $numbered = Join-Path $scratch 'numbered'
    [IO.Directory]::CreateDirectory($numbered) | Out-Null
    Equal (Invoke-Helper @('next-change', $numbered)) '0001'
    Equal (Invoke-Helper @('next-adr', $numbered)) '0001'
    $locationSetup = "Set-Location -LiteralPath '" + $scratch.Replace("'", "''") + "'"
    Equal (Invoke-Helper @('next-change', 'numbered') 0 $helper $locationSetup) '0001'
    Equal (Test-Path -LiteralPath (Join-Path $numbered 'docs')) $false
    foreach ($dir in @('specs', 'plans', 'adr')) { [IO.Directory]::CreateDirectory((Join-Path $numbered "docs/lusona/$dir")) | Out-Null }
    foreach ($name in @('specs/0042-shared.md', 'plans/0042-shared.md', 'plans/0048-standalone.md', 'specs/legacy.md', 'adr/README.md', 'adr/0009-later.md', 'specs/20260926-dated.md')) { Write-Text (Join-Path $numbered "docs/lusona/$name") '' }
    Equal (Invoke-Helper @('next-change', $numbered)) '0049'
    Equal (Invoke-Helper @('next-adr', $numbered)) '0010'
    foreach ($name in @('specs/0048-conflict.md', 'specs/49-malformed.md', 'specs/0000-zero.md', 'specs/2026-09-26-date.md', 'specs/20260229-invalid-date.md', 'specs/0049-Mixed.md', 'adr/README-copy.md', 'adr/0009-conflict.md', 'adr/9999-last.md')) {
        $path = Join-Path $numbered "docs/lusona/$name"
        Write-Text $path ''
        $command = if ($name.StartsWith('adr/')) { 'next-adr' } else { 'next-change' }
        Reject @($command, $numbered)
        [IO.File]::Delete($path)
    }
    # Header replacement preserves exact bytes outside the two fields, including CRLF and final newline choice.
    foreach ($newline in @("`n", "`r`n")) {
        foreach ($ending in @('', $newline)) {
            $path = Join-Path $scratch 'header.md'
            $before = (@('# Example', 'Created: <YYYY-MM-DD>', 'Updated: <YYYY-MM-DD>', '', 'Literal $HOME and `code`.') -join $newline) + $ending
            Write-Text $path $before
            Invoke-Helper @('stamp-header', $path, '2026-09-10') | Out-Null
            $expected = $before.Replace('<YYYY-MM-DD>', '2026-09-10')
            Equal ([IO.File]::ReadAllText($path)) $expected
            Invoke-Helper @('stamp-header', $path, '2026-09-12') | Out-Null
            $expected = $expected.Replace('Updated: 2026-09-10', 'Updated: 2026-09-12')
            Equal ([IO.File]::ReadAllText($path)) $expected
            Reject @('stamp-header', $path, '2026-09-11')
            Equal ([IO.File]::ReadAllText($path)) $expected
        }
    }
    foreach ($content in @("Created: 2026-09-10`nUpdated: 2026-09-09`n", "Created: <YYYY-MM-DD>`nUpdated: <YYYY-MM-DD>`nUpdated: <YYYY-MM-DD>`n", "Created:2026-09-10`nUpdated: 2026-09-10`n", "Created: 2026-02-29`nUpdated: 2026-09-10`n")) {
        $path = Join-Path $scratch 'invalid-header.md'
        Write-Text $path $content
        Reject @('stamp-header', $path, '2026-09-12')
        Equal ([IO.File]::ReadAllText($path)) $content
    }
    Reject @('stamp-header', (Join-Path $scratch 'missing.md'), '2026-09-12')
    # Symlinks can require privileges on Windows; exercise them whenever creation is available.
    $target = Join-Path $scratch 'target.md'
    Write-Text $target "Created: 2026-09-10`nUpdated: 2026-09-10`n"
    $link = Join-Path $scratch 'linked.md'
    try { New-Item -ItemType SymbolicLink -Path $link -Target $target -ErrorAction Stop | Out-Null } catch { Write-Warning 'Symlink checks skipped: symlink creation unavailable.' }
    if (Test-Path -LiteralPath $link) {
        $outside = Join-Path $scratch 'outside inventory'
        [IO.Directory]::CreateDirectory($outside) | Out-Null
        Write-Text (Join-Path $outside 'outside.md') 'outside record'
        New-Item -ItemType SymbolicLink -Path (Join-Path $inventoryProject 'docs/lusona/linked.md') -Target $target | Out-Null
        New-Item -ItemType SymbolicLink -Path (Join-Path $inventoryProject 'docs/lusona/linked-dir') -Target $outside | Out-Null
        Expect-Inventory $inventory $inventoryExpected
        Reject-Inventory ($inventory + 'docs/lusona/linked.md')
        Reject-Inventory ($inventory + 'docs/lusona/linked-dir/outside.md')
        New-Item -ItemType SymbolicLink -Path (Join-Path $singletonProject 'docs') -Target $outside | Out-Null
        Reject-Inventory @('revision-inventory', $singletonProject)
        [IO.Directory]::Delete((Join-Path $singletonProject 'docs'))
        [IO.Directory]::CreateDirectory((Join-Path $singletonProject 'docs')) | Out-Null
        New-Item -ItemType SymbolicLink -Path (Join-Path $singletonProject 'docs/agent') -Target $outside | Out-Null
        Reject-Inventory @('revision-inventory', $singletonProject)
        Reject @('stamp-header', $link, '2026-09-12')
        $recordLink = Join-Path $project 'docs/lusona/specs/20260926-linked.md'
        New-Item -ItemType SymbolicLink -Path $recordLink -Target $target | Out-Null
        Equal ((Invoke-Helper @('init-change', $project, 'linked', '2026-09-26') 3 | ConvertFrom-Json).status) 'conflict'
        $notesLink = Join-Path $project 'docs/lusona/notes/linked.md'
        New-Item -ItemType SymbolicLink -Path $notesLink -Target $target | Out-Null
        Reject @('init-notes', $project, 'linked')
        New-Item -ItemType SymbolicLink -Path $queue -Target $target | Out-Null
        Reject @('init-queue', $queueProject)
        [IO.File]::Delete($queue)
        $legacyLink = Join-Path $numbered 'docs/lusona/adr/0010-linked.md'
        New-Item -ItemType SymbolicLink -Path $legacyLink -Target $target | Out-Null
        Reject @('next-adr', $numbered)
        [IO.File]::Delete($target)
        Expect-Inventory $inventory $inventoryExpected
        Equal ((Invoke-Helper @('init-change', $project, 'linked', '2026-09-26') 3 | ConvertFrom-Json).status) 'conflict'
    }
    # Context selects queue items by story or services without writing project files.
    $env:PATH = ''
    $contextProject = Join-Path $scratch 'context project'
    $contextQueue = Join-Path $contextProject 'docs/lusona/work.md'
    [IO.Directory]::CreateDirectory((Split-Path -Parent $contextQueue)) | Out-Null
    $ordersService = [string][char]0x8a02 + [char]0x55ae
    $classified = @'
## Active queue

| Work | State | Next action | Completion condition |
| --- | --- | --- | --- |
| Orders | Ready | Visible | Check <!-- lusona:work {"id":"A","services":["ORDERS_SERVICE"],"needs":[]} --> |
| Shared | Doing | Visible | Check <!-- lusona:work {"id":"B","services":["ORDERS_SERVICE","Shipping"],"needs":[]} --> |
| Shipping | Review | Visible | Check <!-- lusona:work {"id":"C","services":["Shipping"],"needs":[]} --> |
| Outside | Ready | OUTSIDE_CONTEXT_MARKER | Check <!-- lusona:work {"id":"D","services":["Billing"],"needs":[]} --> |
'@
    $classified = $classified.Replace('ORDERS_SERVICE', $ordersService) + "`n"
    Write-Text $contextQueue $classified
    $contextCases = @(
        @{ selection = @('story', 'A'); expected = 'A:Ready' },
        @{ selection = @('story', 'B', 'service', 'Shipping'); expected = 'B:Doing' },
        @{ selection = @('service', $ordersService); expected = 'A:Ready,B:Doing' },
        @{ selection = @('service', $ordersService, 'Shipping'); expected = 'A:Ready,B:Doing,C:Review' }
    )
    foreach ($case in $contextCases) {
        $output = Invoke-Helper (@('context', $contextProject) + $case.selection)
        Equal ($output.Contains('OUTSIDE_CONTEXT_MARKER')) $false
        $result = $output | ConvertFrom-Json
        Equal ($result.items -is [array]) $true
        Equal ($result.issues -is [array]) $true
        Equal $result.issues.Count 0
        Equal (($result.items | ForEach-Object { "$($_.id):$($_.state)" }) -join ',') $case.expected
    }
    Equal ([Convert]::ToBase64String([IO.File]::ReadAllBytes($contextQueue))) ([Convert]::ToBase64String($utf8.GetBytes($classified)))
    Equal @(Get-ChildItem -LiteralPath $contextProject -Recurse -Force).Count 3
    $incomplete = $classified + '| Unknown | Ideas | UNCLASSIFIED_CONTEXT_MARKER | Check |' + "`n"
    Write-Text $contextQueue $incomplete
    $output = Invoke-Helper @('context', $contextProject, 'service', $ordersService) 2
    Equal ($output.Contains('OUTSIDE_CONTEXT_MARKER')) $false
    Equal ($output.Contains('UNCLASSIFIED_CONTEXT_MARKER')) $false
    $result = $output | ConvertFrom-Json
    Equal ($result.items -is [array]) $true
    Equal ($result.issues -is [array]) $true
    Equal ($result.issues.Count -gt 0) $true
    Equal ($result.items.id -ccontains 'D') $false
    Invoke-Helper @('context', $contextProject, 'service') 1 | Out-Null
    Equal ([Convert]::ToBase64String([IO.File]::ReadAllBytes($contextQueue))) ([Convert]::ToBase64String($utf8.GetBytes($incomplete)))
    Equal @(Get-ChildItem -LiteralPath $contextProject -Recurse -Force).Count 3
    # Exact service names must survive legacy native argument handling.
    Write-Text $contextQueue ($classified.Replace($ordersService, 'Orders \"West\"'))
    $quoted = @('context', $contextProject, 'service', 'Orders "West"')
    $standard = Invoke-Helper $quoted
    Equal ((($standard | ConvertFrom-Json).items.id) -join ',') 'A,B'
    Equal (Invoke-Helper $quoted 0 $helper '$PSNativeCommandArgumentPassing = "Legacy"') $standard
    # Pass the shell's PathInfo and integer directly, without the string-array test wrapper.
    Write-Text $contextQueue ($classified.Replace('"id":"A"', '"id":"7"'))
    Push-Location -LiteralPath $contextProject
    try {
        $typed = & $helper context $PWD story 7
        Equal $LASTEXITCODE 0
        Equal (($typed | ConvertFrom-Json).items.id -join ',') '7'
    } finally {
        Pop-Location
    }

    # A different open file can have the same length and contents. Test both
    # handles directly so the mismatch does not depend on a race between processes.
    . (Join-Path $repository 'plugins/lusona/scripts/work-context.ps1')
    $contextFileApi = Get-ContextFileApi
    $copy = Join-Path $scratch 'other queue.md'
    [IO.File]::Copy($contextQueue, $copy)
    $expected = Get-ContextFileInfo $contextQueue
    foreach ($file in @($contextQueue, $copy)) {
        $stream = [IO.File]::OpenRead($file)
        try {
            $actual = Get-ContextFileInfo $contextQueue
            Equal (Test-ContextFileHandle $stream $contextQueue $expected $actual) ($file -eq $contextQueue)
        } finally { $stream.Dispose() }
    }

    Write-Output "PowerShell work-record behavioral checks passed ($script:checks assertions)."
} finally {
    $env:PATH = $originalPath
    Remove-Item -LiteralPath $scratch -Recurse -Force
}
