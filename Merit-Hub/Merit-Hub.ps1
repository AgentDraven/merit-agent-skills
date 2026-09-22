#Requires -Version 5.1
<#
.SYNOPSIS
  Merit-Hub - laptop cleanup (Pristine v2), jumpstart OSS/vault, shared tools (MYMERITTOOLS).

.DESCRIPTION
  Standalone script. Suggested download folder: C:\Tools (any folder is fine - MYMERITTOOLS need not exist yet).
  After download, from that folder (do not double-click; use Bypass -File):
    cd C:\Tools
    pwsh -NoProfile -ExecutionPolicy Bypass -File .\Merit-Hub.ps1
  Or full path: pwsh -NoProfile -ExecutionPolicy Bypass -File C:\Tools\Merit-Hub.ps1
  Menu 1 persists MYMERITTOOLS / MYMERITAPP (you choose paths; C:\Tools is only a suggestion).
  Pins are embedded; no .json or extra launcher required. Run with no args for interactive menu.

  Cleanup:
    -Pristine     pre-pristine archive + full cold-start wipe (~/dev, OSS benches, tools artifacts, env)
    -Soft         archive + wipe bench/status; keep ~/dev clones
    -BackupOnly / -PrePristine   archive only (env, Hub copy, oss-bench.json, sprawl scan, wipe warning)
    -SprawlScan / -VestigialScan  report leftover MERIT folders outside canonical MYMERIT* (no archive)

    Jumpstart:
    -Jumpstart Oss|Vault   clone pinned release; OSS = skills pin only (step 2)
    -OssPhase / -InstallOss  same as Hub 2 (skills pin; demo is -TryIt / 3)
    -TryIt                 clone public merit-demo + open play
    -Oc                    OSS in the Cloud (publish + required activate)
    -NewOc                 with -Oc: mint a new oc-* id (do not reuse oss-bench.json)
    -Vc                    Venture Capable (operator grade after local V; not hosted vault)
    -R                     Catalog repo clone (local). Role = consumer|provider
    -Rc                    That catalog repo's production host (usually Vercel; not OC)
    -Role consumer|provider  with -R / -Rc
    -CatalogProject <id>   catalog id (e.g. m4fi). Default consumer pick: m4fi
    -JoinMerit             portal / partners / register links (Hub 6)
    -InstallSkills <host>  copy skills/ to Cursor, Codex, Hermes, ... (needs OSS clone; menu I)
    -Prereqs                 install/check git, gh, pwsh, MYMERITTOOLS Python venv

  Recommended runner: PowerShell 7+ (pwsh). If Windows PowerShell 5.1 starts this file, it prints the pwsh command and re-launches when pwsh is found (menu 1 can install pwsh).

  Env (mirrors BootStrap):
    MYMERITAPP    OSS bench (default C:\MyMeritApp)
    MYMERITTOOLS  laptop tools root (default C:\Tools) - merit-venv, shims
    MERIT_HUB_NO_PERSIST_ENV=1  Process-only MYMERIT* (multi-creator benches; do not SET User)

.EXAMPLE
  pwsh -NoProfile -ExecutionPolicy Bypass -File C:\Tools\Merit-Hub.ps1
  pwsh -NoProfile -ExecutionPolicy Bypass -File .\Merit-Hub.ps1 -PrePristine
  pwsh -NoProfile -ExecutionPolicy Bypass -File .\Merit-Hub.ps1 -Pristine -Force
  pwsh -NoProfile -ExecutionPolicy Bypass -File .\Merit-Hub.ps1 -Jumpstart Oss
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [switch]$Pristine,
    [switch]$Soft,
    [switch]$BackupOnly,
    [Alias('Archive')]
    [switch]$PrePristine,
    [ValidateSet('Oss', 'Vault')]
    [string]$Jumpstart,
    [ValidateSet('Cursor', 'ClaudeCode', 'Claude', 'Codex', 'VSCode', 'Agents', 'Hermes', 'OpenClaw', 'GrokBot', 'Grok', 'Devin', 'Project')]
    [string]$InstallSkills,
    [string]$InstallSkillsPath = '',
    [switch]$Prereqs,
    [switch]$OssPhase,
    [switch]$InstallOss,
    [switch]$TryIt,
    [switch]$Oc,
    [switch]$NewOc,
    [switch]$Vc,
    [switch]$R,
    [switch]$Rc,
    [ValidateSet('consumer', 'provider')]
    [string]$Role = '',
    [string]$CatalogProject = '',
    [switch]$JoinMerit,
    [switch]$Surface,
    [Alias('SprawlScan')]
    [switch]$VestigialScan,
    [switch]$Force,
    # Internal flag used when an interactive cleanup action must relaunch elevated.
    # The elevated child performs the action, then re-enters the menu instead of exiting.
    [switch]$ReturnToMenu,
    # Default is a concise beginner view. -Verbose is the PowerShell common
    # parameter; -v is the short Hub alias for the same diagnostic view.
    [Alias('v', 'Details')]
    [switch]$Detailed,
    [Alias('?')]
    [switch]$Help
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
# pwsh 7+ would otherwise treat native git/winget stderr+nonzero as terminating and kill the menu.
if ($null -ne (Get-Variable -Name PSNativeCommandUseErrorActionPreference -ErrorAction SilentlyContinue)) {
    $PSNativeCommandUseErrorActionPreference = $false
}

$Script:HubScriptPath = $PSCommandPath
if (-not $Script:HubScriptPath) { $Script:HubScriptPath = $MyInvocation.MyCommand.Path }
$Script:HubRoot = Split-Path -Parent $Script:HubScriptPath
$Script:HubBoundParameters = [hashtable]$PSBoundParameters
$Script:HubVerbose = [bool]($Detailed -or $PSBoundParameters.ContainsKey('Verbose'))
# Persistent user-owned Hub home. It survives tool/app path changes and Pristine.
$Script:MeritHome = $null
$Script:BackupRoot = $null
$Script:HistoryLog = $null
$Script:ReceiptRoot = $null
$Script:StateRoot = $null
$Script:TranscriptStarted = $false
$Script:HubStepFailed = $false
$Script:HubInteractiveAction = $false
$Script:HubLastCatalogRow = $null
$Script:MeritResolveRepoRoot = $null
$Script:MeritResolveHubScript = $null
$Script:MeritResolveHubPin = $null
$Script:HubOnWindows = (
    ($PSVersionTable.ContainsKey('PSPlatform') -and $PSVersionTable.PSPlatform -eq 'Win32NT') -or
    ($env:OS -match 'Windows')
)
# After a Bypass -File start, drop Mark of the Web so later local edits are not treated as remote.
if ($Script:HubOnWindows -and $Script:HubScriptPath) {
    try { Unblock-File -LiteralPath $Script:HubScriptPath -ErrorAction SilentlyContinue } catch { }
}

# Embedded release pins (no separate Merit-Hub.json required).
$Script:EmbeddedHubConfigJson = @'
{
  "schemaVersion": 1,
  "release": "0.5.207",
  "skillsPin": "skills-v0.5.207",
  "vaultPin": "vault-v0.5.56",
  "agentCloseoutRequired": true,
  "agentCloseout": "MERIT closeout (binding): merit.ps1 law closeout -> closeout (validate + commit + push + applicable OSS skills-v* tag) + chat 3-3. Operator when vault on disk: vault scripts\\merit.ps1 mXin + git verify. closeout --validate-only = validation only. Exception: WIP / no commit / local-only.",
  "skillsUrl": "https://github.com/AgentDraven/merit-agent-skills.git",
  "vaultUrl": "https://github.com/AgentDraven/merit-private-vault.git",
  "vaultOwner": "AgentDraven",
  "vaultRepo": "merit-private-vault",
  "showcaseUrl": "https://github.com/Mr-PI-Bala/merit-demo.git",
  "defaultMyMeritAppWindows": "C:\\MyMeritApp",
  "defaultMyMeritAppUnix": "~/MyMeritApp",
  "defaultMyMeritToolsWindows": "C:\\Tools",
  "defaultMyMeritToolsUnix": "~/Tools",
  "devSubdir": "dev",
  "pwshPortableVersion": "7.5.2",
  "rogueProfileNames": ["HumanBala", "DravenCode.OLD", "Code", "AgentDraven", "Mr-PI-Bala"],
  "rogueProfileGlobs": ["*Merit*", "DravenCode*"],
  "rogueDriveRootNames": ["HumanBala", "MyMeritApp", "AgentDraven", "DravenCode.OLD"]
}
'@

function Get-HubRunHint {
    return "pwsh -NoProfile -ExecutionPolicy Bypass -File `"$($Script:HubScriptPath)`""
}

function Get-MeritHomeRoot {
    return Expand-HomePath (Join-Path $HOME '.MERIT')
}

function Set-MeritHomeHidden {
    param([string]$Path)
    if (-not $Script:HubOnWindows -or -not (Test-Path -LiteralPath $Path)) { return }
    try {
        $item = Get-Item -LiteralPath $Path -Force
        $item.Attributes = $item.Attributes -bor [IO.FileAttributes]::Hidden
    }
    catch { }
}

function Write-MeritLegacyStorageNote {
    param([string]$StateRoot)
    $candidates = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
    $tools = $null
    try { $tools = Get-MyMeritToolsRoot } catch { }
    foreach ($root in @($tools, (Split-Path -Parent $Script:HubRoot), $Script:HubRoot, (Join-Path $HOME 'MeritHub-backups'))) {
        if ([string]::IsNullOrWhiteSpace($root)) { continue }
        try {
            $full = Expand-HomePath $root
            foreach ($leaf in @('backups', 'Merit-Hub-backups')) {
                $candidate = if ((Split-Path -Leaf $full) -eq $leaf) { $full } else { Join-Path $full $leaf }
                if (Test-Path -LiteralPath $candidate -PathType Container) { [void]$candidates.Add($candidate) }
            }
        }
        catch { }
    }
    $legacy = @($candidates | Where-Object { $_ -ne $Script:BackupRoot })
    if ($legacy.Count -eq 0) { return }
    $note = Join-Path $StateRoot 'legacy-storage-locations.txt'
    $body = @(
        'MERIT legacy storage locations',
        'New Hub backups, history, receipts, and state live under: ' + $Script:MeritHome,
        'The folders below were found from older Hub layouts. They were left untouched so no history is silently moved or deleted.',
        '',
        $legacy
    ) -join [Environment]::NewLine
    Set-Content -LiteralPath $note -Value $body -Encoding UTF8
}

function Initialize-HubBackupRoot {
    $Script:MeritHome = Get-MeritHomeRoot
    $Script:BackupRoot = Join-Path $Script:MeritHome 'backups'
    $historyRoot = Join-Path $Script:MeritHome 'history'
    $Script:ReceiptRoot = Join-Path $Script:MeritHome 'receipts'
    $Script:StateRoot = Join-Path $Script:MeritHome 'state'
    foreach ($dir in @($Script:MeritHome, $Script:BackupRoot, $historyRoot, $Script:ReceiptRoot, $Script:StateRoot)) {
        New-Item -ItemType Directory -Force -Path $dir | Out-Null
    }
    Set-MeritHomeHidden -Path $Script:MeritHome
    $Script:HistoryLog = Join-Path $historyRoot 'Merit-Hub-history.log'
    Write-MeritLegacyStorageNote -StateRoot $Script:StateRoot
    return $Script:BackupRoot
}

function Install-HubToToolsRoot {
    $tools = Get-MyMeritToolsRoot
    if ([string]::IsNullOrWhiteSpace($tools)) { return $null }
    New-Item -ItemType Directory -Force -Path $tools | Out-Null
    $dest = Join-Path $tools 'Merit-Hub.ps1'
    $src = $Script:HubScriptPath
    if (-not $src -or -not (Test-Path -LiteralPath $src)) { return $null }
    try {
        $srcFull = Expand-HomePath $src
        $destFull = Expand-HomePath $dest
        if ($srcFull -ne $destFull) {
            Copy-Item -LiteralPath $src -Destination $dest -Force
            Write-Ok "Hub installed to tools root: $dest"
        }
        else {
            Write-Ok "Hub already at tools root: $dest"
        }
        if ($Script:HubOnWindows) {
            try { Unblock-File -LiteralPath $dest -ErrorAction SilentlyContinue } catch { }
        }
        return $dest
    }
    catch {
        Write-Warn "Could not install Hub to $dest : $($_.Exception.Message)"
        return $null
    }
}

function Write-HubFoolproofGate {
    param([switch]$BeforeWipe)
    $cfg = Get-HubConfig
    $tools = Get-MyMeritToolsRoot
    $oss = Get-MyMeritAppRoot
    $toolsHub = Join-Path $tools 'Merit-Hub.ps1'
    Write-Header 'Foolproof gate'
    Write-Info ("MERIT Skills release = {0}" -f $cfg.release)
    Write-Info ("This script = {0}" -f $Script:HubScriptPath)
    Write-Info ("MYMERITTOOLS = {0}" -f $tools)
    Write-Info ("MYMERITAPP   = {0}" -f $oss)
    Write-Info ("Tools Hub    = {0}  exists={1}" -f $toolsHub, (Test-Path -LiteralPath $toolsHub))
    Write-Info ("Archive root = {0}" -f $(if ($Script:BackupRoot) { $Script:BackupRoot } else { '(init on first archive)' }))
    Write-Host ''
    Write-Note 'Always start Hub with the full -File line (never double-click). Prefer the Tools Hub path after Pre-Pristine.'
    Write-Host ("  pwsh -NoProfile -ExecutionPolicy Bypass -File `"$toolsHub`"") -ForegroundColor Cyan
    if ($BeforeWipe) {
        Write-Host ''
        Write-Warn 'PRISTINE will WIPE every known MYMERITAPP bench (git clones under that tree go away).'
        Write-Warn 'GitHub remotes stay; Hub menu 2 / 4 re-clone from pins.'
        $skillsUnderApp = Join-Path $oss 'merit-agent-skills'
        if (Test-Path -LiteralPath (Join-Path $skillsUnderApp '.git')) {
            Write-Fail "Working clone will be wiped: $skillsUnderApp"
            Write-Info 'Confirm skills-v* is already pushed before typing PRISTINE.'
        }
    }
}

function Test-HubProtectedVestigialLeaf {
    param([string]$Name)
    if ([string]::IsNullOrWhiteSpace($Name)) { return $false }
    if ($Name -like 'Setup_LocalModels*') { return $true }
    if ($Name -eq 'Setup_LocalModels_Log.txt') { return $true }
    if ($Name -like 'Wiring OpenModel*') { return $true }
    if ($Name -in @('backups', '.archive', 'node_modules')) { return $true }
    return $false
}

function Get-HubCanonicalMeritPaths {
    $tools = Expand-HomePath (Get-MyMeritToolsRoot)
    $app = Expand-HomePath (Get-MyMeritAppRoot)
    $keep = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
    foreach ($p in @($tools, $app, $Script:HubScriptPath, $Script:BackupRoot, $Script:HubRoot)) {
        if ([string]::IsNullOrWhiteSpace($p)) { continue }
        try { [void]$keep.Add((Expand-HomePath $p)) } catch { }
    }
    $toolsHub = Join-Path $tools 'Merit-Hub.ps1'
    if (Test-Path -LiteralPath $toolsHub) {
        try { [void]$keep.Add((Expand-HomePath $toolsHub)) } catch { }
    }
    $skills = Join-Path $app 'merit-agent-skills'
    if (Test-Path -LiteralPath (Join-Path $skills 'merit.ps1')) {
        try { [void]$keep.Add((Expand-HomePath $skills)) } catch { }
    }
    if ($Script:BackupRoot) {
        try { [void]$keep.Add((Expand-HomePath $Script:BackupRoot)) } catch { }
    }
    return [pscustomobject]@{
        ToolsRoot  = $tools
        AppRoot    = $app
        ToolsHub   = $toolsHub
        SkillsRoot = if (Test-Path -LiteralPath (Join-Path $skills 'merit.ps1')) { (Expand-HomePath $skills) } else { $null }
        Keep       = $keep
    }
}

function Test-HubPathIsKept {
    param(
        [string]$Path,
        $KeepSet
    )
    if ([string]::IsNullOrWhiteSpace($Path)) { return $true }
    try {
        $full = Expand-HomePath $Path
        foreach ($k in $KeepSet) {
            if ($full -eq $k) { return $true }
            if ($full.StartsWith(($k.TrimEnd('\', '/') + '\'), [StringComparison]::OrdinalIgnoreCase)) { return $true }
        }
    }
    catch { }
    return $false
}

function Get-HubSkillsCloneDetail {
    param([string]$Path)
    $cli = Join-Path $Path 'merit.ps1'
    $git = Join-Path $Path '.git'
    $ver = ''
    $verFile = Join-Path $Path 'VERSION'
    if (Test-Path -LiteralPath $verFile) {
        $ver = ((Get-Content -LiteralPath $verFile -Raw) -split '\r?\n')[0].Trim()
    }
    return [pscustomobject]@{
        Path      = $Path
        HasCli    = (Test-Path -LiteralPath $cli)
        HasGit    = (Test-Path -LiteralPath $git)
        Version   = $ver
        IsStub    = -not (Test-Path -LiteralPath $cli)
    }
}

function Get-HubVestigialCandidates {
    $canonical = Get-HubCanonicalMeritPaths
    $keep = $canonical.Keep
    $rows = [System.Collections.Generic.List[object]]::new()
    $seenPath = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)

    function Add-VestigialRow {
        param([string]$Path, [string]$Kind, [string]$Detail, [string]$Severity = 'warn')
        if ([string]::IsNullOrWhiteSpace($Path)) { return }
        try { $full = Expand-HomePath $Path } catch { return }
        if (-not (Test-Path -LiteralPath $full)) { return }
        if (Test-HubPathIsKept -Path $full -KeepSet $keep) { return }
        if ($seenPath.Contains($full)) { return }
        [void]$seenPath.Add($full)
        [void]$rows.Add([pscustomobject]@{
                Path     = $full
                Kind     = $Kind
                Detail   = $Detail
                Severity = $Severity
            })
    }

    function Add-VestigialDirectoryOrChildren {
        param([string]$Path, [string]$Kind, [string]$Detail)
        if ([string]::IsNullOrWhiteSpace($Path)) { return }
        try { $full = Expand-HomePath $Path } catch { return }
        if (-not (Test-Path -LiteralPath $full)) { return }
        if (Test-HubPathIsKept -Path $full -KeepSet $keep) { return }
        if (-not (Test-Path -LiteralPath $full -PathType Container)) {
            Add-VestigialRow -Path $full -Kind $Kind -Detail $Detail
            return
        }
        $kids = @(Get-ChildItem -LiteralPath $full -Force -ErrorAction SilentlyContinue)
        $protected = @($kids | Where-Object { Test-HubProtectedVestigialLeaf $_.Name })
        $actionable = @($kids | Where-Object { -not (Test-HubProtectedVestigialLeaf $_.Name) })
        if ($protected.Count -gt 0) {
            if ($actionable.Count -eq 0) { return }
            foreach ($child in $actionable) {
                $childDetail = if ($protected.Count -gt 0) { "$Detail; protected sibling(s) kept in parent" } else { $Detail }
                Add-VestigialRow -Path $child.FullName -Kind $Kind -Detail $childDetail
            }
            return
        }
        Add-VestigialRow -Path $full -Kind $Kind -Detail $Detail
    }

    foreach ($name in @('MYMERITAPP', 'MYMERITTOOLS')) {
        $user = [Environment]::GetEnvironmentVariable($name, 'User')
        $proc = [Environment]::GetEnvironmentVariable($name, 'Process')
        if ($user -and $proc -and ($user -ne $proc)) {
            [void]$rows.Add([pscustomobject]@{
                    Path     = "env:$name"
                    Kind     = 'env-mismatch'
                    Detail   = "User=$user  Process=$proc (Hub syncs User->Process on start)"
                    Severity = 'info'
                })
        }
    }

    # Known historical MYMERIT* roots from env + defaults + backup snapshots
    foreach ($bench in @(Get-AllKnownMeritEnvPaths -Name 'MYMERITAPP')) {
        if ($bench -ne $canonical.AppRoot) {
            Add-VestigialDirectoryOrChildren -Path $bench -Kind 'extra-app-bench' -Detail 'MYMERITAPP candidate not current bench'
        }
        if (Test-Path -LiteralPath $bench) {
            Get-ChildItem -LiteralPath $bench -Directory -ErrorAction SilentlyContinue |
                Where-Object { $_.Name -like 'merit-agent-skills*' } |
                ForEach-Object {
                    $d = Get-HubSkillsCloneDetail $_.FullName
                    if ($d.IsStub) {
                        Add-VestigialRow -Path $_.FullName -Kind 'stub-skills-clone' -Detail 'merit-agent-skills folder without merit.ps1'
                    }
                    elseif ($canonical.SkillsRoot -and ($_.FullName -ne $canonical.SkillsRoot)) {
                        $ver = if ($d.Version) { "VERSION $($d.Version)" } else { 'no VERSION' }
                        Add-VestigialRow -Path $_.FullName -Kind 'duplicate-skills-clone' -Detail "extra git/skills tree; $ver"
                    }
                }
        }
    }
    foreach ($toolsRoot in @(Get-AllKnownMeritEnvPaths -Name 'MYMERITTOOLS')) {
        if ($toolsRoot -ne $canonical.ToolsRoot) {
            $detail = 'alternate MYMERITTOOLS root'
            if (Test-Path -LiteralPath (Join-Path $toolsRoot 'merit-venv')) { $detail += '; has merit-venv' }
            if (Test-Path -LiteralPath (Join-Path $toolsRoot 'Merit-Hub.ps1')) { $detail += '; has Merit-Hub.ps1' }
            Add-VestigialDirectoryOrChildren -Path $toolsRoot -Kind 'extra-tools-root' -Detail $detail
        }
    }

    # Drive-root MERIT folder names (Windows cold-start sprawl)
    if ($Script:HubOnWindows -and $env:SystemDrive) {
        $cfg = Get-HubConfig
        $rootNames = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
        foreach ($n in @($cfg.rogueDriveRootNames) + @('DApps', 'DevApps', 'DTools', 'DevTools', 'MyMeritApp', 'MyMeritTools')) {
            if ($n) { [void]$rootNames.Add([string]$n) }
        }
        $driveRoot = $env:SystemDrive + '\'
        foreach ($n in $rootNames) {
            Add-VestigialDirectoryOrChildren -Path (Join-Path $driveRoot $n) -Kind 'drive-merit-root' -Detail 'legacy / test MERIT root at drive letter'
        }
    }

    # Stale Merit-Hub copies outside canonical tools Hub
    $hubScanRoots = [System.Collections.Generic.List[string]]::new()
    foreach ($t in @(Get-AllKnownMeritEnvPaths -Name 'MYMERITTOOLS')) { [void]$hubScanRoots.Add($t) }
    if ($Script:HubOnWindows -and $env:SystemDrive) {
        [void]$hubScanRoots.Add($env:SystemDrive + '\Tools')
    }
    foreach ($root in $hubScanRoots) {
        if (-not (Test-Path -LiteralPath $root)) { continue }
        Get-ChildItem -LiteralPath $root -File -ErrorAction SilentlyContinue |
            Where-Object { $_.Name -like 'Merit-Hub*.ps1' } |
            ForEach-Object {
                if (Test-HubPathIsKept -Path $_.FullName -KeepSet $keep) { return }
                Add-VestigialRow -Path $_.FullName -Kind 'stale-hub-script' -Detail 'Merit-Hub.ps1 outside canonical MYMERITTOOLS copy'
            }
        Get-ChildItem -LiteralPath $root -File -ErrorAction SilentlyContinue |
            Where-Object { -not (Test-HubProtectedVestigialLeaf $_.Name) } |
            Where-Object { $_.Name -like 'Merit-Hub*.ps1' -or $_.Name -like 'Merit-Hub*.old' } |
            ForEach-Object {
                if (Test-HubPathIsKept -Path $_.FullName -KeepSet $keep) { return }
                Add-VestigialRow -Path $_.FullName -Kind 'stale-hub-artifact' -Detail 'old Hub backup file in tools folder'
            }
    }

    return @($rows | Sort-Object Kind, Path)
}

function Write-HubVestigialReport {
    param(
        $Candidates,
        [switch]$AsJson
    )
    if ($AsJson) {
        $Candidates | ConvertTo-Json -Depth 4
        return
    }
    $actionable = @($Candidates | Where-Object { $_.Kind -ne 'env-mismatch' })
    Write-Header 'MERIT sprawl scan'
    if ($actionable.Count -eq 0) {
        Write-Ok 'No vestigial folders/files detected outside canonical MYMERIT* roots.'
    }
    else {
        Write-Warn ("Found $($actionable.Count) vestigial path(s) - review before Pristine:")
        $i = 1
        foreach ($row in $actionable) {
            Write-Host ("  {0,2}) [{1}] {2}" -f $i, $row.Kind, $row.Path) -ForegroundColor Yellow
            Write-Host ("      {0}" -f $row.Detail) -ForegroundColor DarkGray
            $i++
        }
    }
    $envRows = @($Candidates | Where-Object { $_.Kind -eq 'env-mismatch' })
    foreach ($row in $envRows) {
        Write-Note "$($row.Path): $($row.Detail)"
    }
    Write-Host ''
}

function Invoke-HubVestigialReview {
    param(
        [string]$ArchiveParent = '',
        [switch]$ScanOnly
    )
    [void](Initialize-HubBackupRoot)
    $candidates = @(Get-HubVestigialCandidates)
    Write-HubVestigialReport -Candidates $candidates
    if ($ScanOnly) {
        return [pscustomobject]@{ Archived = @(); Kept = @(); Candidates = $candidates }
    }
    $actionable = @($candidates | Where-Object { $_.Kind -ne 'env-mismatch' })
    if ($actionable.Count -eq 0) {
        return [pscustomobject]@{ Archived = @(); Kept = @(); Candidates = $candidates }
    }
    if ($ArchiveParent) {
        $archive = $ArchiveParent
    }
    else {
        $stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
        $archive = Join-Path $Script:BackupRoot "merit-vestigial-$stamp"
    }
    New-Item -ItemType Directory -Force -Path $archive | Out-Null
    $manifest = [System.Collections.Generic.List[string]]::new()
    $archived = [System.Collections.Generic.List[string]]::new()
    $kept = [System.Collections.Generic.List[string]]::new()

    Write-Host ''
    if ($Force) {
        $bulk = 'y'
        Write-Note '-Force: archive all vestigial paths to backup (no per-item prompts).'
    }
    else {
        Write-Note "Archive vestigial items to: $archive"
        $bulk = Read-HubYesNo -Prompt 'Archive ALL listed vestigial paths? [y/N/review]' -AllowExtra '^(r|review)$'
    }
    $reviewEach = ($bulk -match '^[Rr]')

    foreach ($row in $actionable) {
        $doArchive = $false
        if ($bulk -match '^[Yy]$' -or $Force) {
            $doArchive = $true
        }
        elseif ($reviewEach) {
            Write-Host ''
            Write-Warn "$($row.Kind): $($row.Path)"
            Write-Info $row.Detail
            $ans = Read-HubYesNo -Prompt 'Archive this path? [y/N]'
            $doArchive = ($ans -match '^[Yy]')
        }
        if (-not $doArchive) {
            [void]$kept.Add($row.Path)
            continue
        }
        $leaf = ($row.Path -replace '[:\\/]', '_').Trim('_')
        if ([string]::IsNullOrWhiteSpace($leaf)) { $leaf = 'item' }
        $dest = Join-Path $archive $leaf
        if (Test-Path -LiteralPath $dest) {
            $dest = Join-Path $archive ("{0}-{1}" -f $leaf, ([guid]::NewGuid().ToString('n').Substring(0, 6)))
        }
        try {
            Move-Item -LiteralPath $row.Path -Destination $dest -Force
            if (Test-Path -LiteralPath $row.Path) {
                Write-Fail "Archive failed (still exists): $($row.Path)"
                [void]$kept.Add($row.Path)
                continue
            }
            [void]$archived.Add($row.Path)
            [void]$manifest.Add("ARCHIVED $($row.Path) -> $dest ($($row.Kind))")
            Write-Ok "archived $($row.Path)"
            $parent = Split-Path -Parent $row.Path
            if ($parent -and (Test-Path -LiteralPath $parent)) {
                $kids = @(Get-ChildItem -LiteralPath $parent -Force -ErrorAction SilentlyContinue)
                if ($kids.Count -eq 0) {
                    Remove-Item -LiteralPath $parent -Force -ErrorAction SilentlyContinue
                    if (-not (Test-Path -LiteralPath $parent)) {
                        [void]$manifest.Add("REMOVED empty parent $parent")
                    }
                }
            }
        }
        catch {
            Write-Fail "Could not archive $($row.Path): $($_.Exception.Message)"
            [void]$kept.Add($row.Path)
        }
    }

    ($manifest + @("KEPT: $($kept -join '; ')")) | Set-Content (Join-Path $archive 'MANIFEST.txt') -Encoding UTF8
    ($candidates | ConvertTo-Json -Depth 4) | Set-Content (Join-Path $archive 'vestigial-scan.json') -Encoding UTF8
    if ($archived.Count -gt 0) {
        Write-Ok "Vestigial archive: $archive ($($archived.Count) moved)"
    }
    return [pscustomobject]@{
        ArchiveDir = $archive
        Archived   = @($archived)
        Kept       = @($kept)
        Candidates = $candidates
    }
}

function Write-Ok([string]$t) { Write-Host "  [OK]   $t" -ForegroundColor Green }
function Write-Fail([string]$t) { Write-Host "  [FAIL] $t" -ForegroundColor Red }
function Write-Warn([string]$t) { Write-Host "  [WARN] $t" -ForegroundColor Yellow }
function Write-Note([string]$t) { Write-Host "  NOTE:  $t" -ForegroundColor DarkYellow }
function Test-HubVerbose { return [bool]$Script:HubVerbose }
function Write-Info([string]$t) { if (Test-HubVerbose) { Write-Host "  $t" } }
function Write-Attention([string]$t) { Write-Host "  [MERIT] $t" -ForegroundColor Magenta }
function Write-Header([string]$t) {
    Write-Host ''
    Write-Host ('=' * 72) -ForegroundColor Cyan
    Write-Host "  Merit-Hub  |  $t" -ForegroundColor Cyan
    Write-Host ('=' * 72) -ForegroundColor Cyan
}

function Test-HubMenuChoice {
    param([string]$Raw)
    if ([string]::IsNullOrWhiteSpace($Raw)) { return $null }
    $t = $Raw.Trim()
    switch -Regex ($t) {
        '^(P|p|Pristine)$' { return 'P' }
        '^(S|s|Soft)$' { return 'S' }
        '^(A|a|B|b|BackupOnly|PrePristine|Archive)$' { return 'A' }
        '^1$' { return '1' }
        '^(2|J|j|Jumpstart|Oss)$' { return '2' }
        '^3$' { return '3' }
        '^(OC|oc|Oc)$' { return 'OC' }
        '^(4|Vault)$' { return '4' }
        '^(VC|vc|Vc)$' { return 'VC' }
        '^(5|R)$' { return '5' }
        '^(RC|rc|Rc)$' { return 'RC' }
        '^6$' { return '6' }
        { $t -in @('I', 'i', 'Install', 'InstallSkills') } { return 'I' }
        { $t -in @('M', 'm') } { return 'M' }
        { $t -in @('T', 't') } { return 'T' }
        { $t -in @('W', 'w', 'Where', 'Surface') } { return 'W' }
        { $t -in @('G', 'g', 'Sprawl', 'Vestigial') } { return 'G' }
        '^(H|h|\?|Help)$' { return 'H' }
        '^(0|Q|q|Exit)$' { return '0' }
        default { return $null }
    }
}

function Write-HubWrongPrompt {
    param(
        [string]$Got,
        [string]$Needed,
        [string]$WillDo = ''
    )
    Write-Host ''
    Write-Host ('!' * 72) -ForegroundColor Red
    Write-Host "  WRONG PLACE: you typed '$Got' on a prompt that is not Select." -ForegroundColor Red
    Write-Host "  Needed here: $Needed" -ForegroundColor Red
    if ($WillDo) {
        Write-Host "  $WillDo" -ForegroundColor Yellow
    }
    Write-Host ('!' * 72) -ForegroundColor Red
    Write-Host ''
}

function Write-HubConfirmPrompt {
    param(
        [string]$Got,
        [string]$Question
    )
    Write-Host ''
    Write-Host ('!' * 72) -ForegroundColor Red
    Write-Host "  CONFIRM: you typed '$Got' (a Hub menu key)." -ForegroundColor Red
    Write-Host "  $Question" -ForegroundColor Red
    Write-Host ('!' * 72) -ForegroundColor Red
    Write-Host ''
}

function Get-HubMenuActionLabel {
    param([string]$Key)
    switch ($Key) {
        '1' { return '1 Setup laptop' }
        '2' { return '2 Install OSS' }
        '3' { return '3 Try it' }
        'OC' { return 'OC OSS in the Cloud' }
        '4' { return '4 Vault (local)' }
        'VC' { return 'VC Venture Capable' }
        '5' { return '5 catalog clone (R)' }
        'RC' { return 'RC repo in Cloud' }
        '6' { return '6 Join MERIT' }
        'G' { return 'G Sprawl scan' }
        'A' { return 'A Pre-Pristine archive' }
        'P' { return 'P Pristine wipe' }
        'S' { return 'S Soft cleanup' }
        'I' { return 'I Install skills' }
        'M' { return 'M set MYMERITAPP' }
        'T' { return 'T set MYMERITTOOLS' }
        'W' { return 'W Where / Surface' }
        'H' { return 'H Help' }
        '0' { return '0 Stop / exit Hub' }
        default { return $Key }
    }
}

function Read-HubContinue {
    $ans = (Read-Host 'Next (Enter=menu; or a menu key like 3/OC; 0 later at Select to exit)').Trim()
    if ([string]::IsNullOrWhiteSpace($ans)) { return '' }
    $key = Test-HubMenuChoice $ans
    if ($key) {
        Write-Host ''
        Write-Host ('!' * 72) -ForegroundColor Red
        Write-Host ("  CONFIRM: You typed '{0}'. Run menu action {1} now? [y/N]" -f $ans, $key) -ForegroundColor Red
        Write-Host ('!' * 72) -ForegroundColor Red
        $yes = (Read-Host).Trim()
        if ($yes -match '^[Yy]') { return $key }
        return ''
    }
    Write-HubWrongPrompt -Got $ans -Needed 'Enter (menu) or a Hub key (1-6, G, A, P, ...)' -WillDo 'Ignored. Back to Select.'
    return ''
}

function Write-HubNextSteps {
    param([string]$Step)
    Write-Host ''
    Write-Host '  NEXT' -ForegroundColor Cyan
    switch ($Step) {
        '1' {
            Write-Note 'Next: 2 Install OSS (skills pin only). Enter returns to menu; 0 exits at Select.'
        }
        '2' {
             Write-Note 'Next: 3 Try it - clones public merit-demo (Mr-PI-Bala) and opens play; then run 3V to validate. O/OCV are optional hosted-cloud steps after 3.'
            Write-Info 'Docs: merit-agent-skills\docs\howto\launch-over-dinner.md'
            Write-Info 'Demo: https://github.com/Mr-PI-Bala/merit-demo  (public; no GitHub login to clone)'
        }
        '3' {
            Write-Note 'Showcase skills via the open play page; then OC (cloud) or I (install skills to Cursor).'
             Write-Info 'Docs: docs\howto\launch-over-dinner.md * TRY_BUNDLES.md'
            Write-Note 'Enter = menu to continue. Prefer 0 at Select when you are done (do not rely on window close).'
        }
        'OC' { Write-Note 'Next: 6 Join, or keep exploring from the menu (Enter).' }
        '4' { Write-Note 'Next: VC for operator grade, or 5 for catalog. Docs stay in the vault clone.' }
        default { Write-Note 'Enter returns to menu. Type 0 at Select to stop Hub.' }
    }
}

function Read-HubEnterToClose {
    $ans = ''
    try { $ans = (Read-Host 'Press Enter to close (menu keys do not run here)').Trim() } catch { return }
    $key = Test-HubMenuChoice $ans
    if ($key) {
         Write-HubWrongPrompt -Got $ans -Needed 'Enter only - this window is closing' -WillDo "Did NOT run '$key'. Open Hub again and type $key at Select."
    }
    elseif ($ans) {
        Write-HubWrongPrompt -Got $ans -Needed 'Enter only' -WillDo 'Closing anyway.'
    }
}

function Read-HubYesNo {
    param(
        [string]$Prompt,
        [string]$AllowExtra = ''
    )
    while ($true) {
        $ans = (Read-Host $Prompt).Trim()
        if ([string]::IsNullOrWhiteSpace($ans)) { return '' }
        $low = $ans.ToLowerInvariant()
        if ($low -in @('y', 'yes', 'n', 'no')) { return $ans }
        if ($AllowExtra -and ($low -match $AllowExtra)) { return $ans }
        $key = Test-HubMenuChoice $ans
        if ($key) {
            Write-HubWrongPrompt -Got $ans -Needed $Prompt -WillDo "Did NOT run '$key'. Type y or N here (or review if offered), then type $key at Select / Next."
            continue
        }
        Write-HubWrongPrompt -Got $ans -Needed $Prompt -WillDo 'Try again.'
    }
}

function Read-HubLiteralConfirm {
    param(
        [string]$Word,
        [string]$Prompt = 'Confirm'
    )
    $ans = (Read-Host $Prompt).Trim()
    if ($ans -eq $Word) { return $ans }
    $key = Test-HubMenuChoice $ans
    if ($key) {
        Write-HubWrongPrompt -Got $ans -Needed "the word $Word (this is not the menu)" -WillDo "Did NOT run '$key'. Type $Word to proceed, or anything else to abort."
        $ans = (Read-Host $Prompt).Trim()
    }
    return $ans
}

function Get-HubConfig {
    return ($Script:EmbeddedHubConfigJson | ConvertFrom-Json)
}

function Write-HubAgentCloseoutHint {
    param([switch]$Compact)
    $cfg = Get-HubConfig
    if (-not $cfg.agentCloseoutRequired) { return }
    $text = [string]$cfg.agentCloseout
    if ([string]::IsNullOrWhiteSpace($text)) { return }
    if ($Compact) {
        Write-Note "Agent closeout: $text"
        return
    }
    Write-Host ''
     Write-Host '  AGENT CLOSEOUT (MERIT binding - not validate-only closeout)' -ForegroundColor DarkYellow
    Write-Host "  $text"
    $skills = Join-Path (Get-MyMeritAppRoot) 'merit-agent-skills\merit.ps1'
    if (Test-Path -LiteralPath $skills) {
        Write-Host ('  run:           pwsh -NoProfile -File "{0}" law closeout' -f $skills) -ForegroundColor DarkGray
    }
    Write-Host ''
}

function Import-HubMeritResolve {
    if (Get-Command Get-MeritSurface -ErrorAction SilentlyContinue) { return $true }
    $candidates = [System.Collections.Generic.List[string]]::new()
    $benchSkills = Join-Path (Get-MyMeritAppRoot) 'merit-agent-skills\merit\modules\Merit.Surface.ps1'
    [void]$candidates.Add($benchSkills)
    if ($env:MERIT_SKILLS_ROOT -and (Test-HubConfiguredPathUsable -Path $env:MERIT_SKILLS_ROOT -Name 'MERIT_SKILLS_ROOT')) {
        [void]$candidates.Add((Join-Path $env:MERIT_SKILLS_ROOT 'merit\modules\Merit.Surface.ps1'))
    }
    foreach ($bench in @(Get-AllKnownMeritEnvPaths -Name 'MYMERITAPP')) {
        if (-not (Test-HubConfiguredPathUsable -Path $bench -Name 'MYMERITAPP')) { continue }
        [void]$candidates.Add((Join-Path $bench 'merit-agent-skills\merit\modules\Merit.Surface.ps1'))
    }
    foreach ($path in @('C:\DevApps\merit-agent-skills', 'C:\MyMeritApp\merit-agent-skills')) {
        [void]$candidates.Add((Join-Path $path 'merit\modules\Merit.Surface.ps1'))
    }
    foreach ($resolve in $candidates) {
        if (-not (Test-Path -LiteralPath $resolve)) { continue }
        try {
            $Script:MeritResolveRepoRoot = Split-Path -Parent (Split-Path -Parent $resolve)
            $Script:MeritResolveHubScript = $Script:HubScriptPath
            $cfg = Get-HubConfig
            $Script:MeritResolveHubPin = [string]$cfg.skillsPin
            $before = @(Get-ChildItem function: | ForEach-Object { $_.Name })
            . $resolve
            Promote-HubDotsourcedFunctions -BeforeNames $before
            if (Get-Command Get-MeritSurface -ErrorAction SilentlyContinue) { return $true }
            Write-Warn "Resolve loaded but Get-MeritSurface missing: $resolve"
        }
        catch {
            Write-Warn ("Resolve import failed ($resolve): " + $_.Exception.Message)
        }
    }
    Initialize-HubMeritSurfaceEmbed
    $ok = [bool](Get-Command Get-MeritSurface -ErrorAction SilentlyContinue)
    if (-not $ok) { Write-Warn 'Surface resolver unavailable (embed + _resolve both failed).' }
    return $ok
}

function Initialize-HubMeritSurfaceEmbed {
    if (Get-Command Get-MeritSurface -ErrorAction SilentlyContinue) { return }
    function script:Expand-HubMeritPath {
        param([string]$Path)
        if ([string]::IsNullOrWhiteSpace($Path)) { return $null }
        $p = $Path.Trim()
        if ($p -match '^%([A-Za-z_][A-Za-z0-9_]*)%\\?(.*)$') {
            $val = [Environment]::GetEnvironmentVariable($Matches[1], 'Process')
            if ([string]::IsNullOrWhiteSpace($val)) { $val = [Environment]::GetEnvironmentVariable($Matches[1], 'User') }
            if ([string]::IsNullOrWhiteSpace($val)) { $val = [Environment]::GetEnvironmentVariable($Matches[1], 'Machine') }
            if ([string]::IsNullOrWhiteSpace($val)) { return $null }
            $p = if ($Matches[2]) { Join-Path $val $Matches[2] } else { $val }
        }
        if ($p.StartsWith('~/') -or $p -eq '~') {
            $homeRoot = if ($env:USERPROFILE) { $env:USERPROFILE } else { $env:HOME }
            if (-not $homeRoot) { return $null }
            $p = Join-Path $homeRoot ($p.TrimStart([char[]]@('~', '/', '\')))
        }
        try { return [IO.Path]::GetFullPath($p) } catch { return $null }
    }
    function script:Test-HubSkillsRoot {
        param([string]$Path)
        $full = Expand-HubMeritPath $Path
        if (-not $full) { return $false }
        return ((Test-Path -LiteralPath (Join-Path $full 'merit.ps1')) -and (Test-Path -LiteralPath (Join-Path $full 'skills')))
    }
    function script:Test-HubVaultRoot {
        param([string]$Path)
        $full = Expand-HubMeritPath $Path
        if (-not $full) { return $false }
        return (Test-Path -LiteralPath (Join-Path $full 'scripts\merit.ps1'))
    }
    function script:Get-MeritSurface {
        param([switch]$NoWrite, [string]$HubPin = '', [string]$HubScript = '')
        if ($HubScript) { $Script:MeritResolveHubScript = $HubScript }
        $skillsSearch = [System.Collections.Generic.List[string]]::new()
        if ($env:MERIT_SKILLS_ROOT) { [void]$skillsSearch.Add($env:MERIT_SKILLS_ROOT) }
        foreach ($scope in @('Process', 'User', 'Machine')) {
            $app = [Environment]::GetEnvironmentVariable('MYMERITAPP', $scope)
            if ($app) { [void]$skillsSearch.Add((Join-Path $app 'merit-agent-skills')) }
        }
        foreach ($p in @('C:\DevApps\merit-agent-skills', 'C:\MyMeritApp\merit-agent-skills')) { [void]$skillsSearch.Add($p) }
        $benchJson = $null
        foreach ($scope in @('Process', 'User', 'Machine')) {
            $app = [Environment]::GetEnvironmentVariable('MYMERITAPP', $scope)
            if (-not $app) { continue }
            $bj = Join-Path $app 'oss-bench.json'
            if (Test-Path -LiteralPath $bj) {
                $benchJson = $bj
                try {
                    $raw = Get-Content -LiteralPath $bj -Raw -Encoding UTF8 | ConvertFrom-Json
                    if ($raw.skillsFolder) { [void]$skillsSearch.Add([string]$raw.skillsFolder) }
                }
                catch { }
                break
            }
        }
        $skillsRoot = $null
        foreach ($c in $skillsSearch) {
            if (Test-HubSkillsRoot $c) { $skillsRoot = Expand-HubMeritPath $c; break }
        }
        $vaultSearch = [System.Collections.Generic.List[string]]::new()
        if ($env:MERIT_VAULT_ROOT) { [void]$vaultSearch.Add($env:MERIT_VAULT_ROOT) }
        $homeRoot = if ($env:USERPROFILE) { $env:USERPROFILE } else { $env:HOME }
        if ($homeRoot) { [void]$vaultSearch.Add((Join-Path (Join-Path (Join-Path $homeRoot 'dev') 'AgentDraven') 'merit-private-vault')) }
        $vaultRoot = $null
        foreach ($c in $vaultSearch) {
            if (Test-HubVaultRoot $c) { $vaultRoot = Expand-HubMeritPath $c; break }
        }
        $ideHosts = [System.Collections.Generic.List[string]]::new()
        $staleIdeMarker = $false
        $homeRoot = if ($env:USERPROFILE) { $env:USERPROFILE } else { $env:HOME }
        foreach ($pair in @(
                @{ id = 'cursor'; dest = (Join-Path $homeRoot '.cursor\skills') },
                @{ id = 'claude'; dest = (Join-Path $homeRoot '.claude\skills') },
                @{ id = 'codex'; dest = (Join-Path $(if ($env:CODEX_HOME) { $env:CODEX_HOME } else { Join-Path $homeRoot '.codex' }) 'skills') },
                @{ id = 'vscode'; dest = (Join-Path $homeRoot '.agents\skills') }
            )) {
            if (-not (Test-Path -LiteralPath $pair.dest)) { continue }
            $meritDirs = @(Get-ChildItem -LiteralPath $pair.dest -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -like 'merit-*' })
            if ($meritDirs.Count -lt 1) { continue }
            [void]$ideHosts.Add($pair.id)
            $marker = Join-Path $pair.dest '.merit-surface.json'
            if (Test-Path -LiteralPath $marker) {
                try {
                    $m = Get-Content -LiteralPath $marker -Raw -Encoding UTF8 | ConvertFrom-Json
                    if ($m.skillsRepoRoot -and -not (Test-HubSkillsRoot ([string]$m.skillsRepoRoot))) { $staleIdeMarker = $true }
                }
                catch { }
            }
        }
        $hasA = ($ideHosts.Count -gt 0)
        $hasB = [bool]$skillsRoot
        $hasC = [bool]$vaultRoot
        $edition = 'none'
        if ($hasA -and $hasB -and $hasC) { $edition = 'full' }
        elseif ($hasB -and $hasC) { $edition = 'oss+vault' }
        elseif ($hasA -and $hasC) { $edition = 'vault+ide' }
        elseif ($hasA -and $hasB) { $edition = 'oss+ide' }
        elseif ($hasB) { $edition = 'oss' }
        elseif ($hasA) { $edition = 'ide-only' }
        elseif ($hasC) { $edition = 'vault-only' }
        $demoFolder = $null
        if ($skillsRoot) {
            foreach ($scope in @('Process', 'User', 'Machine')) {
                $app = [Environment]::GetEnvironmentVariable('MYMERITAPP', $scope)
                if ($app) { $demoFolder = Join-Path $app 'merit-demo'; break }
            }
        }
        $hubScript = if ($Script:MeritResolveHubScript) { $Script:MeritResolveHubScript } else { $null }
        if (-not $hubScript) {
            foreach ($scope in @('Process', 'User', 'Machine')) {
                $tools = [Environment]::GetEnvironmentVariable('MYMERITTOOLS', $scope)
                if ($tools) {
                    $cand = Join-Path $tools 'Merit-Hub.ps1'
                    if (Test-Path -LiteralPath $cand) { $hubScript = $cand; break }
                }
            }
        }
        $skillsVersion = ''
        if ($skillsRoot) {
            $verFile = Join-Path $skillsRoot 'VERSION'
            if (Test-Path -LiteralPath $verFile) {
                $skillsVersion = ((Get-Content -LiteralPath $verFile -Raw) -split '\r?\n')[0].Trim()
            }
        }
        $hubPinVal = if ($HubPin) { $HubPin } elseif ($Script:MeritResolveHubPin) { $Script:MeritResolveHubPin } else { '' }
        $pinMismatch = $false
        if ($hubPinVal -and $skillsVersion -and ($hubPinVal -ne "skills-v$skillsVersion")) { $pinMismatch = $true }
        $hints = [System.Collections.Generic.List[string]]::new()
        switch ($edition) {
            'none' { [void]$hints.Add('Download Merit-Hub.ps1 Raw to C:\Tools (MYMERITTOOLS need not exist yet)'); [void]$hints.Add('Run Hub 1 then 2 then 3') }
            'ide-only' {
                [void]$hints.Add('Hub 2 clones merit-agent-skills to %MYMERITAPP%')
                 if ($staleIdeMarker) { [void]$hints.Add('IDE .merit-surface.json is stale - re-run Hub 2 after Pristine') }
            }
            default { [void]$hints.Add('Run Hub 2 when B missing; merit.ps1 where when B present') }
        }
        return [pscustomobject]@{
            edition          = $edition
            skillsRepoRoot   = $skillsRoot
            publicMeritCli   = if ($skillsRoot) { Join-Path $skillsRoot 'merit.ps1' } else { $null }
            demoFolder       = $demoFolder
            vaultRoot        = $vaultRoot
            operatorMeritCli = if ($vaultRoot) { Join-Path $vaultRoot 'scripts\merit.ps1' } else { $null }
            hubScript        = $hubScript
            ossBenchJson     = $benchJson
            ideHosts         = @($ideHosts)
            staleIdeMarker   = $staleIdeMarker
            hubPin           = $hubPinVal
            skillsVersion    = $skillsVersion
            pinMismatch      = $pinMismatch
            resolvedFrom     = @{ skills = 'hub-embed'; vault = 'hub-embed' }
            recoveryHints    = @($hints)
        }
    }
    function Write-MeritSurfaceReport {
        param($Surface, [switch]$AsJson)
        if ($Surface -is [System.Array]) {
            $picked = @($Surface | Where-Object {
                    $null -ne $_ -and $_.PSObject -and $_.PSObject.Properties['edition']
                } | Select-Object -Last 1)
            if ($picked.Count -gt 0) { $Surface = $picked[0] }
            else { $Surface = @($Surface)[-1] }
        }
        if ($null -eq $Surface) {
            Write-Host '  MERIT SURFACE: (null)' -ForegroundColor Yellow
            return
        }
        $get = {
            param($Obj, [string]$Name, $Default = $null)
            $p = $Obj.PSObject.Properties[$Name]
            if ($p) { return $p.Value }
            return $Default
        }
        if ($AsJson) { $Surface | ConvertTo-Json -Depth 5; return }
        $edition = & $get $Surface 'edition' '(unknown)'
        $ideHosts = @(& $get $Surface 'ideHosts' @())
        $skillsRoot = & $get $Surface 'skillsRepoRoot' $null
        $vaultRoot = & $get $Surface 'vaultRoot' $null
        $demoFolder = & $get $Surface 'demoFolder' $null
        $hubScript = & $get $Surface 'hubScript' $null
        $publicCli = & $get $Surface 'publicMeritCli' $null
        $pinMismatch = [bool](& $get $Surface 'pinMismatch' $false)
        $hubPin = & $get $Surface 'hubPin' ''
        $skillsVersion = & $get $Surface 'skillsVersion' ''
        $staleIde = [bool](& $get $Surface 'staleIdeMarker' $false)
        $hints = @(& $get $Surface 'recoveryHints' @())
        Write-Host ''
             Write-Host '  MERIT SURFACE (Hub embed - run Hub 2 for full resolver)' -ForegroundColor Cyan
        Write-Host ('  edition:       {0}' -f $edition)
        Write-Host ('  A IDE skills:  {0}' -f $(if ($ideHosts.Count) { $ideHosts -join ', ' } else { '(none)' }))
        Write-Host ('  B OSS bench:   {0}' -f $(if ($skillsRoot) { $skillsRoot } else { '(missing)' }))
        Write-Host ('  C vault:       {0}' -f $(if ($vaultRoot) { $vaultRoot } else { '(missing)' }))
        Write-Host ('  D merit-demo:  {0}' -f $(if ($demoFolder -and (Test-Path -LiteralPath $demoFolder)) { $demoFolder } else { '(missing)' }))
        Write-Host ('  H Hub:         {0}' -f $(if ($hubScript) { $hubScript } else { '(missing)' }))
        if ($publicCli) {
            Write-Host ('  merit.ps1:     {0}' -f $publicCli) -ForegroundColor Green
            Write-Host ('  run:           pwsh -NoProfile -File "{0}" where' -f $publicCli) -ForegroundColor DarkGray
            Write-Host ('  closeout:      pwsh -NoProfile -File "{0}" law closeout' -f $publicCli) -ForegroundColor DarkGray
        }
        if ($pinMismatch) {
            Write-Host ('  WARN pin:      Hub {0} != B VERSION {1}' -f $hubPin, $skillsVersion) -ForegroundColor Yellow
            Write-Host '  CONSEQUENCE:   this bench is running a different skills payload than the Hub default; commands and docs may not match.' -ForegroundColor Yellow
            Write-Host '  FIX:            run Hub 2 (Install OSS) to re-clone the pinned CompatSet, or use K to select an approved pin.' -ForegroundColor Yellow
        }
        if ($staleIde) {
             Write-Host '  WARN:          stale IDE .merit-surface.json (B path gone) - Hub 2 to re-clone' -ForegroundColor Yellow
        }
        if ($hints.Count -gt 0) {
            Write-Host '  recovery:' -ForegroundColor DarkYellow
            foreach ($h in $hints) { Write-Host "    - $h" }
        }
        Write-Host ''
    }
}

function Write-MeritSurfaceReceipt {
    param([switch]$IncludeAgentLaw)
    [void](Import-HubMeritResolve)
    if (-not (Get-Command Get-MeritSurface -ErrorAction SilentlyContinue)) {
        Write-Warn 'Merit Surface resolver unavailable.'
        return
    }
    $cfg = Get-HubConfig
    # -NoWrite: menu/diagnostic must not rewrite oss-bench (also avoids Initialize return pollution)
    $raw = @(Get-MeritSurface -NoWrite -HubPin ([string]$cfg.skillsPin) -HubScript $Script:HubScriptPath)
    $surf = @($raw | Where-Object { $null -ne $_ -and $_.PSObject -and $_.PSObject.Properties['edition'] } | Select-Object -Last 1)
    if ($surf.Count -gt 0) { $surf = $surf[0] } else { $surf = @($raw)[-1] }
    if (Get-Command Write-MeritSurfaceReport -ErrorAction SilentlyContinue) {
        Write-MeritSurfaceReport -Surface $surf
    }
    if ($surf -and $surf.PSObject.Properties['publicMeritCli'] -and $surf.publicMeritCli -and $IncludeAgentLaw) {
        Write-HubAgentCloseoutHint
    }
}

function Invoke-HubSurface {
    Write-Header 'Merit Surface (W)'
    Write-MeritSurfaceReceipt
}

function Test-HubDemoReady {
    $demo = Join-Path (Get-MyMeritAppRoot) 'merit-demo'
    $play = Join-Path $demo 'play\index.html'
    if (Test-Path -LiteralPath $play) { return $true }
    $state = $null
    if (Get-Command Get-OssState -ErrorAction SilentlyContinue) { $state = Get-OssState }
    if ($state -and $state.demoFolder) {
        $play = Join-Path ([string]$state.demoFolder) 'play\index.html'
        return (Test-Path -LiteralPath $play)
    }
    return $false
}

function Expand-HomePath([string]$Path) {
    if ([string]::IsNullOrWhiteSpace($Path)) { return $Path }
    $p = $Path.Trim()
    if ($p.StartsWith('~/') -or $p -eq '~') {
        $p = Join-Path $HOME ($p.TrimStart('~', '/\'))
    }
    return [IO.Path]::GetFullPath($p)
}

function Get-DefaultMyMeritTools {
    $cfg = Get-HubConfig
    if ($Script:HubOnWindows) {
        return Expand-HomePath ([string]$cfg.defaultMyMeritToolsWindows)
    }
    return Expand-HomePath ([string]$cfg.defaultMyMeritToolsUnix)
}

function Get-DefaultMyMeritApp {
    $cfg = Get-HubConfig
    if ($Script:HubOnWindows) {
        return Expand-HomePath ([string]$cfg.defaultMyMeritAppWindows)
    }
    return Expand-HomePath ([string]$cfg.defaultMyMeritAppUnix)
}

function Test-HubConfiguredPathUsable {
    param([string]$Path, [string]$Name)
    if ([string]::IsNullOrWhiteSpace($Path)) { return $false }
    try {
        $full = Expand-HomePath $Path
        $root = [IO.Path]::GetPathRoot($full)
        if ($root -and -not (Test-Path -LiteralPath $root)) {
            Write-Warn ("Ignoring stale {0}={1}; drive/root {2} is unavailable on this device." -f $Name, $Path, $root)
            return $false
        }
        return $true
    }
    catch {
        Write-Warn ("Ignoring invalid {0}={1}: {2}" -f $Name, $Path, $_.Exception.Message)
        return $false
    }
}

function Get-MyMeritToolsRoot {
    foreach ($scope in @('Process', 'User', 'Machine')) {
        $v = [Environment]::GetEnvironmentVariable('MYMERITTOOLS', $scope)
        if ((Test-HubConfiguredPathUsable -Path $v -Name 'MYMERITTOOLS')) {
            return Expand-HomePath $v
        }
    }
    return Get-DefaultMyMeritTools
}

function Get-MyMeritAppRoot {
    foreach ($scope in @('Process', 'User', 'Machine')) {
        $v = [Environment]::GetEnvironmentVariable('MYMERITAPP', $scope)
        if ((Test-HubConfiguredPathUsable -Path $v -Name 'MYMERITAPP')) {
            return Expand-HomePath $v
        }
    }
    return Get-DefaultMyMeritApp
}

function Get-DevRoot {
    $cfg = Get-HubConfig
    $sub = if ($cfg.devSubdir) { [string]$cfg.devSubdir } else { 'dev' }
    return Expand-HomePath (Join-Path $HOME $sub)
}

function Add-HubKnownPath {
    param(
        [System.Collections.Generic.HashSet[string]]$Seen,
        [string]$Path
    )
    if ([string]::IsNullOrWhiteSpace($Path)) { return }
    try {
        $full = Expand-HomePath $Path
        [void]$Seen.Add($full)
    }
    catch { }
}

function Get-AllKnownMeritEnvPaths {
    param(
        [Parameter(Mandatory = $true)]
        [ValidateSet('MYMERITAPP', 'MYMERITTOOLS')]
        [string]$Name,
        [string]$BackupDir = ''
    )
    $seen = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
    foreach ($scope in @('Process', 'User', 'Machine')) {
        Add-HubKnownPath -Seen $seen -Path ([Environment]::GetEnvironmentVariable($Name, $scope))
    }
    if ($Name -eq 'MYMERITAPP') {
        Add-HubKnownPath -Seen $seen -Path (Get-DefaultMyMeritApp)
    }
    else {
        Add-HubKnownPath -Seen $seen -Path (Get-DefaultMyMeritTools)
    }
    $snapDirs = New-Object System.Collections.Generic.List[string]
    if ($BackupDir) { [void]$snapDirs.Add($BackupDir) }
    if ($Script:BackupRoot -and (Test-Path -LiteralPath $Script:BackupRoot)) {
        Get-ChildItem -LiteralPath $Script:BackupRoot -Directory -ErrorAction SilentlyContinue |
            Sort-Object LastWriteTime -Descending |
            Select-Object -First 5 |
            ForEach-Object { [void]$snapDirs.Add($_.FullName) }
    }
    foreach ($dir in $snapDirs) {
        $snap = Join-Path $dir 'env-snapshot.json'
        if (-not (Test-Path -LiteralPath $snap)) { continue }
        try {
            $meta = Get-Content -LiteralPath $snap -Raw -Encoding UTF8 | ConvertFrom-Json
            if ($Name -eq 'MYMERITAPP') {
                Add-HubKnownPath -Seen $seen -Path ([string]$meta.ossBench)
                Add-HubKnownPath -Seen $seen -Path ([string]$meta.myMeritAppUser)
                Add-HubKnownPath -Seen $seen -Path ([string]$meta.myMeritAppProc)
            }
            else {
                Add-HubKnownPath -Seen $seen -Path ([string]$meta.myMeritTools)
                Add-HubKnownPath -Seen $seen -Path ([string]$meta.myMeritToolsUser)
            }
        }
        catch { }
    }
    return @($seen)
}

function Sync-HubMeritEnvFromUser {
    if (Test-HubProcessBenchMode) { return }
    foreach ($name in @('MYMERITTOOLS', 'MYMERITAPP')) {
        $user = [Environment]::GetEnvironmentVariable($name, 'User')
        $proc = [Environment]::GetEnvironmentVariable($name, 'Process')
        if (-not [string]::IsNullOrWhiteSpace($user)) {
            if ($proc -ne $user) {
                Set-Item -Path "Env:$name" -Value $user
                if ($proc) {
                    Write-Note "Synced Process $name to User ($user); was $proc"
                }
            }
        }
        elseif (-not [string]::IsNullOrWhiteSpace($proc)) {
            Remove-Item "Env:$name" -ErrorAction SilentlyContinue
             Write-Note "Dropped stale Process $name ($proc) - User is empty"
        }
    }
}

function Test-HubAdmin {
    if (-not $Script:HubOnWindows) { return $true }
    try {
        return ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
            [Security.Principal.WindowsBuiltInRole]::Administrator)
    }
    catch { return $false }
}

function Write-HubEnvScopes {
    if (-not (Test-HubVerbose)) { return }
    foreach ($name in @('MYMERITTOOLS', 'MYMERITAPP')) {
        $p = [Environment]::GetEnvironmentVariable($name, 'Process')
        $u = [Environment]::GetEnvironmentVariable($name, 'User')
        $m = [Environment]::GetEnvironmentVariable($name, 'Machine')
        Write-Info ("{0}  Process={1}  User={2}  Machine={3}" -f $name,
            $(if ($p) { $p } else { '(empty)' }),
            $(if ($u) { $u } else { '(empty)' }),
            $(if ($m) { $m } else { '(empty)' }))
    }
}

function Get-HubRelaunchArgumentList {
    $list = [System.Collections.Generic.List[string]]::new()
    $list.Add('-NoProfile')
    $list.Add('-ExecutionPolicy')
    $list.Add('Bypass')
    $list.Add('-File')
    $list.Add($Script:HubScriptPath)
    $bound = if ($Script:HubBoundParameters) { $Script:HubBoundParameters } else { $PSBoundParameters }
    foreach ($key in @($bound.Keys)) {
        $val = $bound[$key]
        if ($val -is [switch]) {
            if ($val.IsPresent) { $list.Add("-$key") }
            continue
        }
        if ($val -eq $true) { $list.Add("-$key"); continue }
        $list.Add("-$key")
        $list.Add([string]$val)
    }
    return @($list)
}

function Start-HubTranscript {
    New-Item -ItemType Directory -Force -Path $Script:BackupRoot | Out-Null
    $Script:HistoryLog = Join-Path $Script:BackupRoot 'Merit-Hub-history.log'
    try {
        Start-Transcript -Path $Script:HistoryLog -Append -ErrorAction Stop | Out-Null
        $Script:TranscriptStarted = $true
    }
    catch {
        Write-Warn "Could not start transcript: $($_.Exception.Message)"
        $Script:TranscriptStarted = $false
    }
    if (Test-HubVerbose) {
        Write-Host ''
        Write-Host ('=' * 72) -ForegroundColor DarkGray
        Write-Host ("  Merit-Hub run  {0}" -f (Get-Date).ToString('yyyy-MM-dd HH:mm:ss'))
        Write-Host ("  user={0}  machine={1}  elevated={2}" -f $env:USERNAME, $env:COMPUTERNAME, (Test-HubAdmin))
        Write-HubBuildIdentity
        Write-Host ("  script={0}" -f $Script:HubScriptPath)
        Write-Host ("  log (append)={0}" -f $Script:HistoryLog)
        Write-Host ('=' * 72) -ForegroundColor DarkGray
    }
}

function Stop-HubTranscript {
    if (-not $Script:TranscriptStarted) { return }
    try { Stop-Transcript | Out-Null } catch { }
    $Script:TranscriptStarted = $false
    Write-Note "Run log appended: $Script:HistoryLog"
}

function Wait-HubWindow {
    param([string]$Reason = 'Merit-Hub finished')
    if ($env:MERIT_HUB_NO_ELEVATE -eq '1') { return }
    if (-not [Environment]::UserInteractive) { return }
    Write-Host ''
    Write-Note $Reason
    if ($Script:HistoryLog) { Write-Info "History: $Script:HistoryLog" }
    try { Read-HubEnterToClose } catch { }
}

function Complete-HubSession {
    param([string]$Reason = 'Merit-Hub finished')
    Stop-HubTranscript
    Wait-HubWindow -Reason $Reason
}

function Ensure-HubElevated {
    param([string]$Action = '')
    if (-not $Script:HubOnWindows) { return }
    if ($Help) { return }
    if ($VestigialScan) { return }
    if ($env:MERIT_HUB_NO_ELEVATE -eq '1') { return }
    if (Test-HubAdmin) {
        Write-Ok 'Running elevated (Administrator)'
        return
    }
    $exe = Resolve-MeritPwshExe
    if (-not $exe) { $exe = (Get-Process -Id $PID).Path }
    $argList = if ($Action) {
        $list = [System.Collections.Generic.List[string]]::new()
        foreach ($item in @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $Script:HubScriptPath, "-$Action")) { [void]$list.Add($item) }
        if ($Script:HubInteractiveAction) { [void]$list.Add('-ReturnToMenu') }
        $list.ToArray()
    } else { Get-HubRelaunchArgumentList }
    Write-Note 'Not elevated. Opening an Administrator window (UAC).'
    Write-Info ("{0} {1}" -f $exe, ($argList -join ' '))
    New-Item -ItemType Directory -Force -Path $Script:BackupRoot | Out-Null
    $Script:HistoryLog = Join-Path $Script:BackupRoot 'Merit-Hub-history.log'
    $line = '{0} relaunch-elevated user={1} script={2}' -f (Get-Date).ToString('o'), $env:USERNAME, $Script:HubScriptPath
    try { Add-Content -LiteralPath $Script:HistoryLog -Value $line -Encoding UTF8 } catch { }
    try {
        Start-Process -FilePath $exe -Verb RunAs -ArgumentList $argList
    }
    catch {
        Write-Fail "UAC relaunch failed: $($_.Exception.Message)"
        Write-Info 'Continue without admin - deletes may fail on locked / protected folders.'
        return
    }
    Wait-HubWindow -Reason 'Elevated Merit-Hub is running in the other window. Press Enter to close this one.'
    exit 0
}

function Test-HubIsPwsh7 {
    return ($PSVersionTable.PSVersion.Major -ge 7)
}

function Ensure-HubPwshHost {
    if (Test-HubIsPwsh7) { return }
    if ($env:MERIT_HUB_NO_PWSH_RELAUNCH -eq '1') { return }

    $hint = Get-HubRunHint
    Write-Header 'Use pwsh (PowerShell 7+)'
    Write-HubBuildIdentity
    Write-Note 'Windows PowerShell 5.1 started this file. Daily use is pwsh -- this host is only a bootstrap.'
    Write-Host ''
    Write-Host "  $hint" -ForegroundColor Cyan
    Write-Host ''

    $pwshExe = Resolve-MeritPwshExe
    if ($pwshExe) {
        Write-Ok "pwsh found: $pwshExe"
        Write-Note 'Re-launching with that command (same arguments).'
        $argList = Get-HubRelaunchArgumentList
        & $pwshExe @argList
        exit $LASTEXITCODE
    }

    Write-Warn 'pwsh is not installed (or not on PATH).'
    Show-PwshInstallGuide
    if ($Script:HubOnWindows -and $env:MERIT_HUB_NO_PWSH_PROMPT -ne '1') {
        $installNow = Read-Host 'Install a laptop-local PowerShell 7 now (no admin required)? [Y/n]'
        if ([string]::IsNullOrWhiteSpace($installNow) -or $installNow -match '^[Yy]') {
            if (Install-MeritToolsPwshPortable) {
                $pwshExe = Resolve-MeritPwshExe
                if ($pwshExe) {
                    Write-Ok "pwsh installed: $pwshExe"
                    $argList = Get-HubRelaunchArgumentList
                    & $pwshExe @argList
                    exit $LASTEXITCODE
                }
            }
            Write-Warn 'Portable pwsh installation did not complete; continuing in Windows PowerShell 5.1.'
        }
        else {
            Write-Note 'Skipped pwsh install. Continuing in Windows PowerShell 5.1; menu 1 can retry later.'
        }
    }
    else {
        if (-not $Script:HubOnWindows -and $env:MERIT_HUB_NO_PWSH_PROMPT -ne '1') {
            $installNow = Read-Host 'Install PowerShell 7 using the detected package manager now? [Y/n]'
            if ([string]::IsNullOrWhiteSpace($installNow) -or $installNow -match '^[Yy]') {
                if (Install-MeritPosixPwsh) {
                    $pwshExe = Resolve-MeritPwshExe
                    if ($pwshExe) { $argList = Get-HubRelaunchArgumentList; & $pwshExe @argList; exit $LASTEXITCODE }
                }
            }
        }
        Write-Note 'pwsh was not installed. Follow the platform command above, then run this Hub again.'
    }
}

function Test-HubProcessBenchMode {
    return ($env:MERIT_HUB_NO_PERSIST_ENV -eq '1')
}

function Set-UserEnvVar {
    param([string]$Name, [string]$Value)
    if (Test-HubProcessBenchMode) {
        Set-Item -Path "Env:$Name" -Value $Value
        Write-Note "$Name Process-only (MERIT_HUB_NO_PERSIST_ENV=1). User env not changed - other terminals keep their bench."
        return
    }
    $existing = [Environment]::GetEnvironmentVariable($Name, 'User')
    [Environment]::SetEnvironmentVariable($Name, $Value, 'User')
    Set-Item -Path "Env:$Name" -Value $Value
    if ($existing -eq $Value) {
        Write-Ok "$Name User env already set = $Value"
        return
    }
    Write-Ok "SET User env $Name = $Value (was $(if ($existing) { $existing } else { 'empty' }))"
    Write-Note 'Open a NEW terminal to see User env in other windows. This process already has it.'
    if ($Name -eq 'MYMERITAPP') {
         # Hub 1 may set MYMERITAPP before Hub 2 clones skills - never abort setup on missing OSS helpers.
        try {
            [void](Import-HubOssHelpers)
        }
        catch {
            Write-Warn ("OSS helpers not loaded yet (normal before Hub 2): " + $_.Exception.Message)
        }
    }
}

function Clear-EnvVarAllScopes {
    param([string]$Name)
    foreach ($scope in @('Process', 'User', 'Machine')) {
        try {
            if ($scope -eq 'Process') {
                Remove-Item "Env:$Name" -ErrorAction SilentlyContinue
                continue
            }
            $existing = [Environment]::GetEnvironmentVariable($Name, $scope)
            if ([string]::IsNullOrWhiteSpace($existing)) { continue }
            if ($scope -eq 'Machine') {
                if (-not (Test-HubAdmin)) {
                    Write-Warn "Cannot clear Machine:$Name without admin (was $existing)"
                    continue
                }
            }
            [Environment]::SetEnvironmentVariable($Name, $null, $scope)
            Write-Ok "cleared $scope`:$Name (was $existing)"
        }
        catch {
            Write-Warn "Could not clear $scope`:$Name - $($_.Exception.Message)"
        }
    }
}

function Remove-PathFromUserEnvPath {
    param([string[]]$PathsToRemove)
    $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
    if ([string]::IsNullOrWhiteSpace($userPath)) { return }
    $normRemove = @()
    foreach ($p in $PathsToRemove) {
        if ([string]::IsNullOrWhiteSpace($p)) { continue }
        try { $normRemove += [IO.Path]::GetFullPath($p.Trim().TrimEnd('\', '/')) } catch { }
    }
    $parts = $userPath -split ';' | Where-Object {
        $seg = $_.Trim()
        if ([string]::IsNullOrWhiteSpace($seg)) { return $false }
        try {
            $full = [IO.Path]::GetFullPath($seg)
            return ($normRemove -notcontains $full)
        }
        catch { return $true }
    }
    $newPath = ($parts -join ';').Trim(';')
    if ($newPath -ne $userPath.Trim(';')) {
        [Environment]::SetEnvironmentVariable('Path', $newPath, 'User')
        Write-Ok "removed from User Path: $($normRemove -join ', ')"
    }
}

function Refresh-ProcessPath {
    if ($Script:HubOnWindows) {
        $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' +
            [Environment]::GetEnvironmentVariable('Path', 'User')
    }
}

function Invoke-HubNativeQuiet {
    param(
        [string]$FilePath,
        [string[]]$NativeArgs,
        [int]$TimeoutSeconds = 15
    )
    if (-not (Test-Path -LiteralPath $FilePath)) { return }
    try {
        $p = Start-Process -FilePath $FilePath -ArgumentList $NativeArgs -PassThru -WindowStyle Hidden -ErrorAction SilentlyContinue
        if (-not $p.WaitForExit($TimeoutSeconds * 1000)) {
            try { $p.Kill() } catch { }
            Write-Warn ("cleanup helper timed out after {0}s: {1}" -f $TimeoutSeconds, (Split-Path -Leaf $FilePath))
            return $null
        }
        return $p.ExitCode
    }
    catch { return $null }
}

function Clear-HubPathAttributes {
    param([string]$Path)
    if (-not $Script:HubOnWindows) { return }
    $attrib = Join-Path $env:SystemRoot 'System32\attrib.exe'
    Write-Info "clearing R/A/S/H attributes under $Path"
    [void](Invoke-HubNativeQuiet -FilePath $attrib -NativeArgs @('-R', '-A', '-S', '-H', $Path, '/S', '/D'))
}

function Repair-HubPathAcl {
    param([string]$Path)
    if (-not $Script:HubOnWindows) { return }
    if (-not (Test-HubAdmin)) {
        Write-Info 'skip takeown/icacls (not elevated)'
        return
    }
    $takeown = Join-Path $env:SystemRoot 'System32\takeown.exe'
    $icacls = Join-Path $env:SystemRoot 'System32\icacls.exe'
    Write-Info "takeown / icacls grant for $Path"
    [void](Invoke-HubNativeQuiet -FilePath $takeown -NativeArgs @('/F', $Path, '/R', '/D', 'Y'))
    [void](Invoke-HubNativeQuiet -FilePath $icacls -NativeArgs @($Path, '/grant', "${env:USERNAME}:(OI)(CI)F", '/T', '/C', '/Q'))
}

function Get-HubLockingProcesses {
    param([string]$Path)
    $norm = $Path.TrimEnd('\', '/')
    $hits = @()
    try {
        $hits += @(Get-CimInstance Win32_Process -ErrorAction SilentlyContinue | Where-Object {
                ($_.ExecutablePath -and $_.ExecutablePath.StartsWith($norm, [StringComparison]::OrdinalIgnoreCase)) -or
                ($_.CommandLine -and $_.CommandLine.IndexOf($norm, [StringComparison]::OrdinalIgnoreCase) -ge 0)
            } | Select-Object ProcessId, Name, ExecutablePath)
    }
    catch { }
    return @($hits)
}

function Write-HubDeleteInsight {
    param([string]$Path, [string]$Label)
    Write-Info "delete insight: $Label"
    Write-Info "  path   = $Path"
    Write-Info "  admin  = $(Test-HubAdmin)"
    $lock = @(Get-HubLockingProcesses -Path $Path)
    if ($lock.Count -eq 0) {
        Write-Info '  no Win32_Process image/command line matched this path (Cursor/Explorer can still lock files)'
    }
    else {
        Write-Warn '  processes that look related (close these, then retry):'
        foreach ($p in $lock | Select-Object -First 12) {
            Write-Info ("    pid={0} name={1} exe={2}" -f $p.ProcessId, $p.Name, $p.ExecutablePath)
        }
    }
    if (Test-Path -LiteralPath $Path -PathType Container) {
        $kids = @(Get-ChildItem -LiteralPath $Path -Force -Recurse -ErrorAction SilentlyContinue | Select-Object -First 15)
        Write-Info ("  remaining entries (first {0}):" -f $kids.Count)
        foreach ($k in $kids) { Write-Info ("    {0}" -f $k.FullName) }
    }
}

function Remove-PathSafe {
    param([string]$Path, [string]$Label)
    if ([string]::IsNullOrWhiteSpace($Path)) { return }
    if (-not (Test-Path -LiteralPath $Path)) {
        Write-Info "skip (missing): $Label -> $Path"
        return
    }
    if (-not $PSCmdlet.ShouldProcess($Path, "Remove $Label")) { return }
    try {
        Remove-Item -LiteralPath $Path -Recurse -Force -ErrorAction Stop
        Write-Ok "removed $Label -> $Path"
        return
    }
    catch {
        Write-Warn "first delete failed $Label : $($_.Exception.Message)"
    }
    Write-HubDeleteInsight -Path $Path -Label $Label
    Clear-HubPathAttributes -Path $Path
    Repair-HubPathAcl -Path $Path
    try {
        Remove-Item -LiteralPath $Path -Recurse -Force -ErrorAction Stop
        Write-Ok "removed $Label after attrib/acl -> $Path"
        return
    }
    catch {
        Write-Warn "retry delete failed $Label : $($_.Exception.Message)"
    }
    if (-not (Test-Path -LiteralPath $Path -PathType Container)) { return }
    $parent = Split-Path -Parent $Path
    $leaf = Split-Path -Leaf $Path
    $aside = Join-Path $parent ("{0}.pristine-aside-{1}" -f $leaf, (Get-Date -Format 'yyyyMMdd-HHmmss'))
    try {
        Move-Item -LiteralPath $Path -Destination $aside -Force -ErrorAction Stop
        Write-Warn "moved aside: $aside"
        Write-Ok "cleared path for cold-start: $Path"
    }
    catch {
        Write-Fail "could not remove or move $Label -> $Path"
        Write-Info 'Close locking apps (Cursor, Explorer preview, git, terminals with that cwd) and re-run Pristine elevated.'
    }
}

function Copy-IfExists {
    param([string]$Source, [string]$DestDir, [string]$DestName = $null)
    if (-not (Test-Path -LiteralPath $Source)) { return $false }
    New-Item -ItemType Directory -Force -Path $DestDir | Out-Null
    $leaf = if ($DestName) { $DestName } else { Split-Path -Leaf $Source }
    $dest = Join-Path $DestDir $leaf
    if (Test-Path -LiteralPath $Source -PathType Container) {
        Copy-Item -LiteralPath $Source -Destination $dest -Recurse -Force
    }
    else {
        Copy-Item -LiteralPath $Source -Destination $dest -Force
    }
    return $true
}

function New-MeritBackup {
    param([switch]$BeforeWipe)
    [void](Initialize-HubBackupRoot)
    [void](Install-HubToToolsRoot)
    Write-HubFoolproofGate -BeforeWipe:$BeforeWipe
    $cfg = Get-HubConfig
    $tools = Get-MyMeritToolsRoot
    $oss = Get-MyMeritAppRoot
    $dev = Get-DevRoot
    New-Item -ItemType Directory -Force -Path $Script:BackupRoot | Out-Null
    $stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
    $dir = Join-Path $Script:BackupRoot $stamp
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    Write-Header "Pre-pristine archive -> $dir"

    $vestigial = Invoke-HubVestigialReview -ArchiveParent (Join-Path $dir 'vestigial-archived')
    ($vestigial.Candidates | ConvertTo-Json -Depth 4) | Set-Content -LiteralPath (Join-Path $dir 'vestigial-scan.json') -Encoding UTF8
    Write-Ok 'vestigial-scan.json'

    $benches = @(Get-AllKnownMeritEnvPaths -Name 'MYMERITAPP' -BackupDir $dir)
    $toolsRoots = @(Get-AllKnownMeritEnvPaths -Name 'MYMERITTOOLS' -BackupDir $dir)
    $pathMap = [ordered]@{}
    foreach ($p in @(
            $Script:HubScriptPath,
            $tools,
            $oss,
            $dev,
            (Join-Path $tools 'Merit-Hub.ps1'),
            (Join-Path $oss 'merit-agent-skills'),
            (Join-Path $oss 'oss-bench.json'),
            (Join-Path $oss 'merit-demo')
        ) + $benches + $toolsRoots) {
        if ([string]::IsNullOrWhiteSpace($p)) { continue }
        try {
            $full = Expand-HomePath $p
            if (-not ($pathMap.Keys -contains $full)) {
                $pathMap[$full] = [bool](Test-Path -LiteralPath $full)
            }
        }
        catch { }
    }

    $meta = [ordered]@{
        backedUpAt         = (Get-Date).ToString('o')
        kind               = 'pre-pristine'
        machine            = $env:COMPUTERNAME
        user               = $env:USERNAME
        home               = $HOME
        hubRoot            = $Script:HubRoot
        hubScript          = $Script:HubScriptPath
        myMeritTools       = $tools
        myMeritToolsUser   = [Environment]::GetEnvironmentVariable('MYMERITTOOLS', 'User')
        myMeritToolsProc   = [Environment]::GetEnvironmentVariable('MYMERITTOOLS', 'Process')
        myMeritToolsMachine = [Environment]::GetEnvironmentVariable('MYMERITTOOLS', 'Machine')
        devRoot            = $dev
        ossBench           = $oss
        myMeritAppUser     = [Environment]::GetEnvironmentVariable('MYMERITAPP', 'User')
        myMeritAppProc     = [Environment]::GetEnvironmentVariable('MYMERITAPP', 'Process')
        myMeritAppMachine  = [Environment]::GetEnvironmentVariable('MYMERITAPP', 'Machine')
        skillsPin          = [string]$cfg.skillsPin
        vaultPin           = [string]$cfg.vaultPin
        userPath           = [Environment]::GetEnvironmentVariable('Path', 'User')
        benchesToWipe      = @($benches)
        toolsRootsKnown    = @($toolsRoots)
        paths              = $pathMap
    }
    ($meta | ConvertTo-Json -Depth 6) | Set-Content -LiteralPath (Join-Path $dir 'env-snapshot.json') -Encoding UTF8
    Write-Ok 'env-snapshot.json'

    foreach ($pair in @(
            @{ Src = (Join-Path $dev 'MERIT.json'); Sub = 'dev'; Name = 'MERIT.json' }
            @{ Src = (Join-Path $oss 'cfg\MERIT.template.json'); Sub = 'oss-bootstrap'; Name = 'MERIT.json' }
            @{ Src = $Script:HubScriptPath; Sub = 'hub'; Name = (Split-Path -Leaf $Script:HubScriptPath) }
        )) {
        if (Copy-IfExists -Source $pair.Src -DestDir (Join-Path $dir $pair.Sub) -DestName $pair.Name) {
            Write-Ok "$($pair.Sub)/$($pair.Name)"
        }
    }

    # Also keep a flat copy next to the README (handy when browsing the archive).
    if (Copy-IfExists -Source $Script:HubScriptPath -DestDir $dir -DestName 'Merit-Hub.ps1.archived') {
        Write-Ok 'Merit-Hub.ps1.archived'
    }

    foreach ($bench in $benches) {
        if ([string]::IsNullOrWhiteSpace($bench)) { continue }
        $bj = Join-Path $bench 'oss-bench.json'
        if (-not (Test-Path -LiteralPath $bj)) { continue }
        $safe = (($bench -replace '[:\\/]', '_').Trim('_'))
        if ([string]::IsNullOrWhiteSpace($safe)) { $safe = 'bench' }
        $destName = "oss-bench.$safe.json"
        try {
            Copy-Item -LiteralPath $bj -Destination (Join-Path $dir $destName) -Force
            Write-Ok $destName
        }
        catch {
            Write-Warn "could not archive $bj : $($_.Exception.Message)"
        }
    }

    $runHintTools = "pwsh -NoProfile -ExecutionPolicy Bypass -File `"$(Join-Path $tools 'Merit-Hub.ps1')`""
    $runHint = $runHintTools
    $benchWipe = if ($benches.Count) { ($benches -join '; ') } else { '(none resolved yet)' }
    $readme = @'
# Merit-Hub pre-pristine archive {0}

Pins in this Hub copy: skills={2} vault={3}

## What is here
 - env-snapshot.json - MYMERIT* scopes, benches, path existence
 - vestigial-scan.json + vestigial-archived/ - leftover MERIT folders archived before wipe
 - hub/Merit-Hub.ps1 (+ Merit-Hub.ps1.archived) - Hub script at archive time
 - oss-bench.*.json - live bench status copies (if present)
 - WARNING.txt - wipe scope for this machine

## Survives Pristine?
 - %MYMERITTOOLS%\Merit-Hub.ps1 - YES (kept; Pre-Pristine also refreshes this copy)
 - %MYMERITTOOLS%\backups\ - YES (archive root is forced here so APP wipe cannot eat it)
 - MYMERITAPP benches below - NO (wiped)
 - ~/dev clones - NO on full Pristine
 - GitHub remotes - YES; Hub 2 / 4 re-clone from pins

## MYMERITAPP benches Pristine will wipe
{4}

## Next steps (you run)
```powershell
# Confirm pin (use Tools Hub path)
{1} -Help

# Wipe (interactive UAC; type PRISTINE when asked)
{1} -Pristine

# Cold start (fresh device)
{1}
 # Menu: 1 -> 2 -> 3
```
'@ -f $stamp, $runHint, [string]$cfg.skillsPin, [string]$cfg.vaultPin, $benchWipe
    Set-Content -LiteralPath (Join-Path $dir 'README.md') -Value $readme -Encoding UTF8
    Write-Ok 'README.md'

    $warning = @"
 WARNING - Pristine wipe scope ($stamp)

Hub script : $Script:HubScriptPath
Tools Hub  : $(Join-Path $tools 'Merit-Hub.ps1')
Archive    : $dir
MYMERITAPP : $oss
  User     : $($meta.myMeritAppUser)
  Process  : $($meta.myMeritAppProc)
MYMERITTOOLS: $tools
  User     : $($meta.myMeritToolsUser)
  Process  : $($meta.myMeritToolsProc)

Benches to wipe:
$(($benches | ForEach-Object { "  - $_" }) -join "`n")

Git remotes are safe if already pushed. Re-clone via Hub menu 2 (OSS) / 4 (vault).
Always run:
  $runHint
Do not double-click. Do not run Hub from a path under MYMERITAPP after Pre-Pristine.
"@
    Set-Content -LiteralPath (Join-Path $dir 'WARNING.txt') -Value $warning -Encoding UTF8
    Write-Ok 'WARNING.txt'
    Write-Note "Archive ready: $dir"
     Write-Info 'Next: confirm -Help pin, then -Pristine, then menu 1 -> 2 -> 3.'
    Write-Host ("  $runHint") -ForegroundColor Cyan
    return $dir
}

function Test-HubSafeWipeTarget {
    param(
        [string]$Path,
        [ref]$Reason
    )
    if ($Reason) { $Reason.Value = '' }
    if ([string]::IsNullOrWhiteSpace($Path)) {
        if ($Reason) { $Reason.Value = 'path is empty' }
        return $false
    }
    $full = Expand-HomePath $Path
    $homeRoot = Expand-HomePath $HOME
    $dev = Get-DevRoot
    $tools = Expand-HomePath (Get-MyMeritToolsRoot)
    $hubScript = Expand-HomePath $Script:HubScriptPath
    $pathPrefix = $full.TrimEnd('\', '/') + [IO.Path]::DirectorySeparatorChar
    $toolsPrefix = $tools.TrimEnd('\', '/') + [IO.Path]::DirectorySeparatorChar
    $roots = @($homeRoot)
    if ($Script:HubOnWindows) {
        $roots += [IO.Path]::GetFullPath('C:\')
    }
    if ($full -in $roots) {
        if ($Reason) { $Reason.Value = 'it is a machine/home root' }
        return $false
    }
    if ($full -eq (Expand-HomePath $dev)) {
        if ($Reason) { $Reason.Value = 'it is the shared dev root' }
        return $false
    }
    if ($full -eq $tools -or $full.StartsWith($toolsPrefix, [StringComparison]::OrdinalIgnoreCase)) {
        if ($Reason) { $Reason.Value = "it is inside MYMERITTOOLS ($tools)" }
        return $false
    }
    if ($hubScript.StartsWith($pathPrefix, [StringComparison]::OrdinalIgnoreCase) -or $hubScript -eq $full) {
        if ($Reason) { $Reason.Value = 'it contains the running Hub' }
        return $false
    }
    return $true
}

function Invoke-WipeLegacyMeritHubFolder {
    $tools = Get-MyMeritToolsRoot
    $legacy = Join-Path $tools 'Merit-Hub'
    if (-not (Test-Path -LiteralPath $legacy -PathType Container)) { return }
    $hubNorm = Expand-HomePath $Script:HubScriptPath
    $legacyNorm = Expand-HomePath $legacy
    $inside = $hubNorm.StartsWith(($legacyNorm.TrimEnd('\', '/') + '\'), [StringComparison]::OrdinalIgnoreCase)
    if ($inside) {
        Write-Warn "Hub is still inside leftover $legacy - removing other files; save hub as $(Join-Path $tools 'Merit-Hub.ps1')"
        Get-ChildItem -LiteralPath $legacy -Force -ErrorAction SilentlyContinue |
            Where-Object { $_.FullName -ne $hubNorm } |
            ForEach-Object { Remove-PathSafe -Path $_.FullName -Label "legacy hub $($_.Name)" }
        return
    }
    Remove-PathSafe -Path $legacy -Label 'leftover Tools\Merit-Hub folder (retired layout)'
}

function Invoke-WipeOssBenches {
    param(
        [string]$ConfiguredOss,
        [string]$BackupDir = ''
    )
    $targets = @(Get-AllKnownMeritEnvPaths -Name 'MYMERITAPP' -BackupDir $BackupDir)
    if (-not [string]::IsNullOrWhiteSpace($ConfiguredOss)) {
        $full = Expand-HomePath $ConfiguredOss
        if ($targets -notcontains $full) { $targets += $full }
    }
    $hubDir = Expand-HomePath $Script:HubRoot
    foreach ($fullOss in $targets) {
        $unsafeReason = ''
        if (-not (Test-HubSafeWipeTarget -Path $fullOss -Reason ([ref]$unsafeReason))) {
            Write-Fail "Refusing to wipe unsafe OSS path: $fullOss ($unsafeReason)"
            Write-Note 'No files were removed from that path. Use menu M to set a separate MYMERITAPP bench, then retry.'
            continue
        }
        if ($fullOss -eq $hubDir) {
            Write-Warn "OSS bench equals hub directory $fullOss - not deleting Tools root"
            Invoke-WipeLegacyMeritHubFolder
            continue
        }
        Remove-PathSafe -Path $fullOss -Label 'OSS bench (MYMERITAPP)'
    }
}

function Remove-RetiredOssLiveBootStrap {
    # Old OSS BootStrap copied a second product to %MYMERITAPP%\BootStrap plus a
    # bench-root MERIT_BootStrap.cmd. Hub never creates those. Git source stays at
    # %MYMERITAPP%\merit-agent-skills\merit\modules\Merit.Oss.ps1.
    $benches = [System.Collections.Generic.List[string]]::new()
    foreach ($p in @(Get-AllKnownMeritEnvPaths -Name 'MYMERITAPP')) {
        if (-not $benches.Contains($p)) { [void]$benches.Add($p) }
    }
    foreach ($bench in $benches) {
        if (-not (Test-Path -LiteralPath $bench)) { continue }
        $gitBoot = Join-Path $bench 'merit-agent-skills\BootStrap'
        $liveBoot = Join-Path $bench 'BootStrap'
        $gitFull = $null
        if (Test-Path -LiteralPath $gitBoot) {
            $gitFull = [IO.Path]::GetFullPath($gitBoot)
        }
        if (Test-Path -LiteralPath $liveBoot) {
            $liveFull = [IO.Path]::GetFullPath($liveBoot)
            if ($gitFull -and ($liveFull -eq $gitFull)) {
                Write-Info 'skip retired live BootStrap wipe - path is the git clone BootStrap'
            }
            else {
                Remove-PathSafe -Path $liveFull -Label 'retired live OSS BootStrap copy (not the git clone)'
            }
        }
        $legacyCmd = Join-Path $bench 'MERIT_BootStrap.cmd'
        if (Test-Path -LiteralPath $legacyCmd) {
            Remove-PathSafe -Path $legacyCmd -Label 'retired bench-root MERIT_BootStrap.cmd'
        }
    }
}

function Test-HubProtectedScanPath {
    param([string]$Path)
    $full = Expand-HomePath $Path
    $hubDir = Expand-HomePath $Script:HubRoot
    $tools = Get-MyMeritToolsRoot
    $blocked = @(
        $hubDir,
        $tools,
        (Join-Path $env:SystemRoot ''),
        $env:ProgramFiles,
        ${env:ProgramFiles(x86)},
        (Join-Path $env:SystemDrive 'Windows')
    )
    foreach ($b in $blocked) {
        if ([string]::IsNullOrWhiteSpace($b)) { continue }
        $bn = Expand-HomePath $b
        if ($full -eq $bn) { return $true }
    }
    if ($Script:HubOnWindows -and $full -eq [IO.Path]::GetFullPath('C:\')) { return $true }
    return $false
}

function Get-HubRogueFolderCandidates {
    $cfg = Get-HubConfig
    $names = @($cfg.rogueProfileNames)
    $globs = @($cfg.rogueProfileGlobs)
    $driveNames = @($cfg.rogueDriveRootNames)
    $found = New-Object System.Collections.Generic.List[string]
    $skipUser = @('Public', 'Default', 'Default User', 'All Users', 'DefaultAppPool')

    $roots = New-Object System.Collections.Generic.List[string]
    if ($Script:HubOnWindows -and $env:SystemDrive) {
        $driveRoot = $env:SystemDrive + '\'
        $roots.Add($driveRoot)
        $usersRoot = Join-Path $env:SystemDrive 'Users'
        if (Test-Path -LiteralPath $usersRoot) {
            Get-ChildItem -LiteralPath $usersRoot -Directory -Force -ErrorAction SilentlyContinue |
                Where-Object { $_.Name -notin $skipUser } |
                ForEach-Object { $roots.Add($_.FullName) }
        }
    }
    $dev = Get-DevRoot
    if (Test-Path -LiteralPath $dev) { $roots.Add($dev) }

    foreach ($root in $roots) {
        if (-not (Test-Path -LiteralPath $root)) { continue }
        $isDrive = ($Script:HubOnWindows -and ($root.TrimEnd('\') + '\').ToLower() -eq (($env:SystemDrive + '\').ToLower()))
        $checkNames = if ($isDrive) { $driveNames } else { $names }
        foreach ($n in $checkNames) {
            $p = Join-Path $root $n
            if ((Test-Path -LiteralPath $p) -and -not (Test-HubProtectedScanPath $p) -and -not $found.Contains((Expand-HomePath $p))) {
                $found.Add((Expand-HomePath $p))
            }
        }
        if (-not $isDrive) {
            foreach ($g in $globs) {
                Get-ChildItem -LiteralPath $root -Directory -Force -ErrorAction SilentlyContinue |
                    Where-Object { $_.Name -like $g } |
                    ForEach-Object {
                        $fp = Expand-HomePath $_.FullName
                        if (-not (Test-HubProtectedScanPath $fp) -and -not $found.Contains($fp)) { $found.Add($fp) }
                    }
            }
        }
    }
    return @($found | Sort-Object -Unique)
}

function Invoke-RogueFolderReview {
    $cands = @(Get-HubRogueFolderCandidates)
    Write-Header 'Leftover folder scan'
    if ($cands.Count -eq 0) {
        Write-Ok 'No catalog leftovers (HumanBala, DravenCode.OLD, Code, *Merit*, ...)'
        return
    }
    Write-Note 'These are NOT deleted automatically. Known leftover names under C:\, each C:\Users\<name>, and ~/dev.'
    $i = 1
    foreach ($p in $cands) {
        Write-Info ("  {0}) {1}" -f $i, $p)
        $i++
    }
    if ($Force) {
        Write-Warn '-Force skips leftover deletes (too dangerous). Re-run without -Force to review.'
        return
    }
    $go = Read-HubYesNo -Prompt 'Review leftovers for possible delete? [y/N]'
    if ($go -notmatch '^[Yy]') { Write-Info 'Skipped leftover review.'; return }
    foreach ($p in $cands) {
        Write-Host ''
        Write-Warn "Candidate: $p"
        $d = Read-HubYesNo -Prompt 'Delete this folder? [y/N]'
        if ($d -notmatch '^[Yy]') { Write-Info "kept $p"; continue }
        $ok = Read-HubLiteralConfirm -Word 'DELETE' -Prompt "Type DELETE to confirm removal of $p"
        if ($ok -ne 'DELETE') { Write-Warn "not confirmed - kept $p"; continue }
        Remove-PathSafe -Path $p -Label "leftover $p"
    }
}

function Invoke-WipeMeritToolsArtifacts {
    param(
        [bool]$IncludeGhShims = $true,
        [string]$BackupDir = ''
    )
    $toolsPaths = @(Get-AllKnownMeritEnvPaths -Name 'MYMERITTOOLS' -BackupDir $BackupDir)
    if ($toolsPaths.Count -eq 0) {
        $toolsPaths = @(Get-MyMeritToolsRoot)
    }
    Write-Info ("MYMERITTOOLS wipe targets: " + ($toolsPaths -join '; '))
    Invoke-WipeLegacyMeritHubFolder
    foreach ($tools in $toolsPaths) {
        Remove-PathSafe -Path (Join-Path $tools 'merit-venv') -Label "merit-venv @ $tools"
        foreach ($f in @('merit-python.cmd', 'merit-python', 'merit-python.ps1', 'pwsh.cmd')) {
            Remove-PathSafe -Path (Join-Path $tools $f) -Label "$f @ $tools"
        }
        if ($IncludeGhShims) {
            foreach ($f in @('gh.cmd', 'gh')) {
                $p = Join-Path $tools $f
                if (Test-Path -LiteralPath $p -PathType Leaf) {
                    $size = (Get-Item -LiteralPath $p).Length
                    if ($size -lt 2048) {
                        Remove-PathSafe -Path $p -Label "Tools shim $f @ $tools"
                    }
                    else {
                        Write-Info ('skip large ' + $p + ' (' + $size + ' bytes) - not assumed MERIT shim')
                    }
                }
            }
        }
    }
}

function Invoke-MeritCleanup {
    param(
        [string]$BackupDir,
        [string]$ModeName,
        [string]$ConfirmWord,
        [bool]$DoWipeOss,
        [bool]$DoWipeDevTree,
        [bool]$DoWipeToolsArtifacts
    )
    $cfg = Get-HubConfig
    $oss = Get-MyMeritAppRoot
    $dev = Get-DevRoot
    $tools = Get-MyMeritToolsRoot

    Write-Header "Cleanup plan ($ModeName)"
    Write-Info "Backup:     $BackupDir"
    $benchList = @(Get-AllKnownMeritEnvPaths -Name 'MYMERITAPP' -BackupDir $BackupDir)
    $toolsList = @(Get-AllKnownMeritEnvPaths -Name 'MYMERITTOOLS' -BackupDir $BackupDir)
    Write-Info ("MYMERITAPP benches to wipe ($($benchList.Count)): " + ($benchList -join '; '))
    Write-Info ("MYMERITTOOLS trees to wipe ($($toolsList.Count)): " + ($toolsList -join '; '))
    Write-Info "~/dev:      $dev (wipe tree=$DoWipeDevTree)"
    Write-Info 'Will clear MYMERITAPP + MYMERITTOOLS (User/Machine/Process where allowed)'
    Write-Info 'That is why a later hub run has empty MYMERIT* until you answer the prompts again (Enter = defaults).'
    Write-Info 'Will remove ~/dev from User Path if present'
    Write-HubEnvScopes

    if (-not $Force -and -not $WhatIfPreference) {
        Write-Host ''
        Write-Warn "Type $ConfirmWord to proceed (or -Force)."
        $ans = Read-HubLiteralConfirm -Word $ConfirmWord
        if ($ans -ne $ConfirmWord) {
            Write-Warn 'Aborted - backup kept.'
            return
        }
    }

    Write-Header "Cleanup ($ModeName)"
    Remove-RetiredOssLiveBootStrap

    $liveFiles = @(
        'MERIT.json', 'MERIT_BootStrap.ps1', 'MERIT_BootStrap.cmd', 'MERIT_BootStrap.sh',
        'merit.cmd', 'MERIT.sh', 'MERIT.ps1', 'MERIT.cmd'
    )
    foreach ($n in $liveFiles) {
        Remove-PathSafe -Path (Join-Path $dev $n) -Label "dev live $n"
    }
    Remove-PathSafe -Path (Join-Path $dev '.merit') -Label 'dev/.merit'

    if ($DoWipeDevTree) {
        foreach ($owner in @('AgentDraven', 'Mr-PI-Bala')) {
            Remove-PathSafe -Path (Join-Path $dev $owner) -Label "clone owner $owner"
        }
        if (Test-Path -LiteralPath $dev) {
            Get-ChildItem -LiteralPath $dev -Force -ErrorAction SilentlyContinue |
                Where-Object { $_.Name -like 'merit-private-vault.*bak-*' -or $_.Name -like '*.pristine-aside-*' } |
                ForEach-Object { Remove-PathSafe -Path $_.FullName -Label $_.Name }
            $remaining = @(Get-ChildItem -LiteralPath $dev -Force -ErrorAction SilentlyContinue)
            if ($remaining.Count -eq 0) {
                Remove-PathSafe -Path $dev -Label '~/dev folder'
            }
            else {
                Write-Warn "~/dev not empty after clone wipe - remaining: $($remaining.Name -join ', ')"
                Write-Info 'Remove manually or close handles, then re-run Pristine.'
            }
        }
    }

    if ($DoWipeOss) {
        Invoke-WipeOssBenches -ConfiguredOss $oss -BackupDir $BackupDir
    }
    if ($DoWipeToolsArtifacts) {
        Invoke-WipeMeritToolsArtifacts -BackupDir $BackupDir
    }

    Clear-EnvVarAllScopes -Name 'MYMERITAPP'
    if ($DoWipeToolsArtifacts) {
        Clear-EnvVarAllScopes -Name 'MYMERITTOOLS'
    }
    Write-Note 'MYMERITAPP / MYMERITTOOLS cleared. Next interactive run will prompt (Enter = defaults).'
    Write-HubEnvScopes

    Remove-PathFromUserEnvPath -PathsToRemove @($dev)

    if ($ModeName -eq 'Pristine') {
        Invoke-RogueFolderReview
    }

    Write-Host ''
    Write-Ok "Cleanup finished ($ModeName)."
    Write-Info "Backup: $BackupDir"
    Write-Info "Cold start: pwsh -NoProfile -ExecutionPolicy Bypass -File `"$(Join-Path (Get-MyMeritToolsRoot) 'Merit-Hub.ps1')`"  ->  1 then 2 then 3"
}

function Invoke-Mode {
    param([ValidateSet('Pristine', 'Soft', 'BackupOnly', 'PrePristine')]$Mode)
    Ensure-HubElevated -Action $Mode
    switch ($Mode) {
        'Pristine' {
            Write-Header 'Mode: PRISTINE v2 (brand-new laptop)'
            Write-Info 'First archives (pre-pristine), then wipes every known MYMERITAPP bench, MYMERITTOOLS merit-venv/shims, ~/dev, MYMERIT* env.'
            Write-Info "Keeps tools Hub: $(Join-Path (Get-MyMeritToolsRoot) 'Merit-Hub.ps1')"
            $backup = New-MeritBackup -BeforeWipe
            Invoke-MeritCleanup -BackupDir $backup -ModeName $Mode -ConfirmWord 'PRISTINE' `
                -DoWipeOss $true -DoWipeDevTree $true -DoWipeToolsArtifacts $true
        }
        'Soft' {
            Write-Header 'Mode: SOFT (keep ~/dev clones)'
            $backup = New-MeritBackup
            Invoke-MeritCleanup -BackupDir $backup -ModeName $Mode -ConfirmWord 'CLEAN' `
                -DoWipeOss $true -DoWipeDevTree $false -DoWipeToolsArtifacts $false
        }
        { $_ -in @('BackupOnly', 'PrePristine') } {
            Write-Header 'Mode: PRE-PRISTINE ARCHIVE (no wipe)'
            Write-Info 'Snapshots env, vestigial sprawl review, Hub copy, oss-bench.json. Does not delete MYMERITAPP bench yet.'
            $backup = New-MeritBackup
            Write-Ok "Pre-pristine archive: $backup"
            Write-Host ''
            Write-Note 'When ready to wipe: run Hub -Pristine (or menu P). Cold start after: 1 then 2 then 3.'
        }
    }
}

function Show-PwshInstallGuide {
    Write-Header 'PowerShell 7+ (pwsh)  -  recommended runner'
    Write-Info 'Merit-Hub and merit.ps1 work best with pwsh. Hub runs on Windows PowerShell 5.1 only for bootstrapping.'
    Write-Host ''
    Write-Host '  Download / install by platform:' -ForegroundColor White
    Write-Host '  Windows (winget):     winget install Microsoft.PowerShell'
    Write-Host '  Windows (MSI/docs):   https://learn.microsoft.com/powershell/scripting/install/installing-powershell-on-windows'
    Write-Host '  All releases (zip):   https://github.com/PowerShell/PowerShell/releases'
    Write-Host '  macOS:                brew install powershell/tap/powershell'
    Write-Host '  Linux:                https://learn.microsoft.com/powershell/scripting/install/installing-powershell-on-linux'
    Write-Host ''
    Write-Note 'winget / MSI install to Program Files (system-wide)  -  normal and supported.'
    Write-Note 'Optional laptop-local copy: menu 1 can extract portable pwsh to %MYMERITTOOLS%\pwsh + pwsh.cmd shim (stays under Tools).'
}

function Resolve-MeritPwshExe {
    $tools = Get-MyMeritToolsRoot
    foreach ($candidate in @(
            (Join-Path $tools 'pwsh\pwsh.exe'),
            (Join-Path $tools 'pwsh\PowerShell\pwsh.exe')
        )) {
        if ($candidate -and (Test-Path -LiteralPath $candidate)) { return $candidate }
    }
    if ($Script:HubOnWindows) {
        foreach ($c in @(
                (Join-Path $env:ProgramFiles 'PowerShell\7\pwsh.exe'),
                (Join-Path ${env:ProgramFiles(x86)} 'PowerShell\7\pwsh.exe')
            )) {
            if ($c -and (Test-Path -LiteralPath $c)) { return $c }
        }
    }
    $cmd = Get-Command pwsh -ErrorAction SilentlyContinue
    if ($cmd -and $cmd.Source -and (Test-Path -LiteralPath $cmd.Source)) {
        return $cmd.Source
    }
    if ($cmd) { return 'pwsh' }
    return $null
}

function Resolve-HubPowerShellRunner {
    $preferred = Resolve-MeritPwshExe
    if ($preferred) { return $preferred }
    $fallback = Get-Command powershell -ErrorAction SilentlyContinue
    if ($fallback -and $fallback.Source) { return $fallback.Source }
    $current = Join-Path $PSHOME 'powershell.exe'
    if (Test-Path -LiteralPath $current) { return $current }
    throw 'No PowerShell runner is available. Install PowerShell 7+ or use the Windows PowerShell 5.1 launcher.'
}

function Install-MeritToolsPwshPortable {
    if (-not $Script:HubOnWindows) {
        Show-PwshInstallGuide
        return $false
    }
    $cfg = Get-HubConfig
    $ver = if ($cfg.pwshPortableVersion) { [string]$cfg.pwshPortableVersion } else { '7.5.2' }
    $tools = Get-MyMeritToolsRoot
    $destRoot = Join-Path $tools 'pwsh'
    $url = "https://github.com/PowerShell/PowerShell/releases/download/v$ver/PowerShell-$ver-win-x64.zip"
    $zip = Join-Path $env:TEMP "PowerShell-$ver-win-x64.zip"
    Write-Header "Portable pwsh -> $destRoot"
    Write-Info "Download: $url"
    try {
        Invoke-WebRequest -Uri $url -OutFile $zip -UseBasicParsing
    }
    catch {
        Write-Fail "Download failed: $($_.Exception.Message)"
        Show-PwshInstallGuide
        return $false
    }
    if (Test-Path -LiteralPath $destRoot) {
        Remove-Item -LiteralPath $destRoot -Recurse -Force
    }
    New-Item -ItemType Directory -Force -Path $destRoot | Out-Null
    Expand-Archive -LiteralPath $zip -DestinationPath $destRoot -Force
    Remove-Item -LiteralPath $zip -Force -ErrorAction SilentlyContinue
    $pwshExe = Get-ChildItem -LiteralPath $destRoot -Recurse -Filter 'pwsh.exe' -ErrorAction SilentlyContinue |
        Select-Object -First 1 -ExpandProperty FullName
    if (-not $pwshExe) {
        Write-Fail 'pwsh.exe not found after extract'
        return $false
    }
    $shim = Join-Path $tools 'pwsh.cmd'
    Set-Content -LiteralPath $shim -Value "@echo off`r`n`"$pwshExe`" %*`r`n" -Encoding ASCII
    # Persist both the executable directory and shim directory for new shells,
    # and refresh this process so UAC/elevated child launches can resolve pwsh.
    $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
    $pathParts = @($userPath -split ';' | Where-Object { $_ -and $_.Trim() })
    foreach ($pathEntry in @((Split-Path -Parent $pwshExe), $tools)) {
        if ($pathParts -notcontains $pathEntry) { $pathParts += $pathEntry }
    }
    [Environment]::SetEnvironmentVariable('Path', ($pathParts -join ';'), 'User')
    $machinePath = [Environment]::GetEnvironmentVariable('Path', 'Machine')
    $env:Path = (($machinePath, ($pathParts -join ';')) -join ';')
    $env:MERIT_PWSH_EXE = $pwshExe
    Write-Ok "Portable pwsh: $pwshExe"
    Write-Ok "PATH updated: $(Split-Path -Parent $pwshExe) and $tools"
    Write-Ok "Shim: $shim"
    return $true
}

function Install-MeritPosixPwsh {
    if ($Script:HubOnWindows) { return $false }
    $commands = @(
        @{ Name = 'brew'; Args = @('install','--cask','powershell') },
        @{ Name = 'apt-get'; Args = @('update') },
        @{ Name = 'apt-get'; Args = @('install','-y','powershell') },
        @{ Name = 'dnf'; Args = @('install','-y','powershell') },
        @{ Name = 'yum'; Args = @('install','-y','powershell') }
    )
    $brew = Get-Command brew -ErrorAction SilentlyContinue
    if ($brew) { & $brew.Source @($commands[0].Args); return ($LASTEXITCODE -eq 0) }
    $apt = Get-Command apt-get -ErrorAction SilentlyContinue
    if ($apt) {
        & $apt.Source @($commands[1].Args); if ($LASTEXITCODE -ne 0) { return $false }
        & $apt.Source @($commands[2].Args); return ($LASTEXITCODE -eq 0)
    }
    foreach ($name in @('dnf','yum')) {
        $cmd = Get-Command $name -ErrorAction SilentlyContinue
        if ($cmd) { & $cmd.Source @('install','-y','powershell'); return ($LASTEXITCODE -eq 0) }
    }
    Write-Warn 'No supported POSIX package manager found (brew, apt-get, dnf, or yum).'
    return $false
}

function Get-SkillsRepoRoot {
    [void](Import-HubMeritResolve)
    if (Get-Command Resolve-MeritSkillsRepoRoot -ErrorAction SilentlyContinue) {
        try {
            $resolved = Resolve-MeritSkillsRepoRoot -AllowIdeMarker
            if ($resolved -and -not [string]::IsNullOrWhiteSpace([string]$resolved.Root)) {
                return [string]$resolved.Root
            }
        }
        catch {
            Write-Warn ("Skills root resolve failed (will use bench path): " + $_.Exception.Message)
        }
    }
    $bench = Get-MyMeritAppRoot
    if ([string]::IsNullOrWhiteSpace($bench)) { return $null }
    return Join-Path $bench 'merit-agent-skills'
}

function Get-HubOssInternalScript {
    $root = Get-SkillsRepoRoot
    if ([string]::IsNullOrWhiteSpace($root)) { return $null }
    return Join-Path $root 'merit\modules\Merit.Oss.ps1'
}

function Promote-HubDotsourcedFunctions {
    param([string[]]$BeforeNames)
    $after = @(Get-ChildItem function: -ErrorAction SilentlyContinue | ForEach-Object { $_.Name })
    foreach ($n in $after) {
        if ($BeforeNames -contains $n) { continue }
        $cmd = Get-Command $n -CommandType Function -ErrorAction SilentlyContinue
        if ($cmd) {
            Set-Item -Path ("function:script:{0}" -f $n) -Value $cmd.ScriptBlock -Force
        }
    }
}

function Import-HubOssHelpers {
    $oss = $null
    try { $oss = Get-HubOssInternalScript } catch { return $false }
    if ([string]::IsNullOrWhiteSpace($oss) -or -not (Test-Path -LiteralPath $oss)) { return $false }
    try {
        $before = @(Get-ChildItem function: -ErrorAction SilentlyContinue | ForEach-Object { $_.Name })
        . $oss
        Promote-HubDotsourcedFunctions -BeforeNames $before
    }
    catch {
        Write-Fail ("Failed to load OSS helpers from $oss : " + $_.Exception.Message)
        return $false
    }
    $haveState = [bool](Get-Command Get-OssState -ErrorAction SilentlyContinue)
    $haveDemo = [bool](Get-Command Invoke-OssEnsureDemo -ErrorAction SilentlyContinue)
    if (-not $haveState -or -not $haveDemo) {
        Write-Fail "OSS helpers incomplete after dotsource: $oss (Get-OssState=$haveState Invoke-OssEnsureDemo=$haveDemo)"
        return $false
    }
    return $true
}

function Import-HubOssHelpersFromSkills {
    param([string]$SkillsRoot)
    if ([string]::IsNullOrWhiteSpace($SkillsRoot)) { return $false }
    $oss = Join-Path $SkillsRoot 'merit\modules\Merit.Oss.ps1'
    if (-not (Test-Path -LiteralPath $oss)) {
        Write-Fail "OSS helpers missing: $oss"
        return $false
    }
    try {
        $before = @(Get-ChildItem function: -ErrorAction SilentlyContinue | ForEach-Object { $_.Name })
        . $oss
        Promote-HubDotsourcedFunctions -BeforeNames $before
    }
    catch {
        Write-Fail ("Failed to load $oss : " + $_.Exception.Message)
        return $false
    }
    if (-not (Get-Command Invoke-OssEnsureDemo -ErrorAction SilentlyContinue)) {
        Write-Fail "Invoke-OssEnsureDemo still missing after loading $oss"
        return $false
    }
    if (-not (Get-Command Get-OssState -ErrorAction SilentlyContinue)) {
        Write-Fail "Get-OssState still missing after loading $oss"
        return $false
    }
    return $true
}

function Invoke-HubEnsureDemoFallback {
    $cfg = Get-HubConfig
    $url = [string]$cfg.showcaseUrl
    if ([string]::IsNullOrWhiteSpace($url)) { $url = 'https://github.com/Mr-PI-Bala/merit-demo.git' }
    $bench = Get-MyMeritAppRoot
    $dest = Join-Path $bench 'merit-demo'
    Write-Header 'Seed merit-demo (Hub fallback)'
    Write-Info "Clone target: $dest"
    Write-Info "Remote (public, no login): $url"
    if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
        Write-Fail 'git not on PATH. Hub menu 1 first.'
        return $false
    }
    $prevNative = $null
    if ($null -ne (Get-Variable -Name PSNativeCommandUseErrorActionPreference -ErrorAction SilentlyContinue)) {
        $prevNative = $PSNativeCommandUseErrorActionPreference
        $PSNativeCommandUseErrorActionPreference = $false
    }
    try {
        New-Item -ItemType Directory -Force -Path $bench | Out-Null
        $gitDir = Join-Path $dest '.git'
        if (Test-Path -LiteralPath $gitDir) {
            $before = (& git -C $dest rev-parse --short HEAD 2>$null)
            Write-Attention "merit-demo: checking origin/main (local $before)"
            & git -C $dest pull --ff-only 2>&1 | Out-Host
            if ($LASTEXITCODE -ne 0) {
                Write-Fail "git pull failed (exit $LASTEXITCODE)"
                return $false
            }
            $after = (& git -C $dest rev-parse --short HEAD 2>$null)
            if ($before -eq $after) { Write-Attention "merit-demo: already current at $after" }
            else { Write-Attention "merit-demo: refreshed origin/main $before -> $after" }
        }
        elseif (Test-Path -LiteralPath $dest) {
            Write-Fail "$dest exists but is not a git clone. Move it aside and retry 3."
            return $false
        }
        else {
            Write-Info "Cloning $url ..."
            & git clone $url $dest 2>&1 | Out-Host
            if ($LASTEXITCODE -ne 0) {
                Write-Fail "git clone failed (exit $LASTEXITCODE). Public URL: $url"
                return $false
            }
            Write-Ok "Cloned $dest"
        }
        $play = Join-Path $dest 'play\index.html'
        if (-not (Test-Path -LiteralPath $play)) {
            Write-Fail "Clone ok but play missing: $play"
            return $false
        }
        return $true
    }
    catch {
        Write-Fail ("Hub demo fallback error: " + $_.Exception.Message)
        return $false
    }
    finally {
        if ($null -ne $prevNative) { $PSNativeCommandUseErrorActionPreference = $prevNative }
    }
}

function Ensure-SkillsRepo {
    $cfg = Get-HubConfig
    $dest = Get-SkillsRepoRoot
    if (Test-Path -LiteralPath (Join-Path $dest 'skills')) {
        Write-Ok "skills repo present: $dest"
        return $dest
    }
    Write-Note 'merit-agent-skills not on bench  -  cloning pinned release ...'
    if (-not (Invoke-GitClonePin -Url ([string]$cfg.skillsUrl) -Pin ([string]$cfg.skillsPin) -Dest $dest -Label 'merit-agent-skills')) {
        return $null
    }
    if (-not (Import-HubOssHelpers)) {
             Write-Warn 'Skills cloned but OSS helpers failed to load - Hub 3 may use fallback clone.'
    }
    return $dest
}

function Invoke-InstallMeritSkills {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Target,
        [string]$ProjectPath = ''
    )
    $known = @('Cursor', 'ClaudeCode', 'Claude', 'Codex', 'VSCode', 'Agents', 'Hermes', 'OpenClaw', 'GrokBot', 'Grok', 'Devin', 'Project')
    if ($known -notcontains $Target) {
        Write-Fail "Unknown host '$Target'. Use: $($known -join ', ')"
        return $false
    }
    [void](Invoke-MeritPrereqs)
    $repoRoot = Ensure-SkillsRepo
    if (-not $repoRoot) { return $false }
    # Single installer authority: route Hub installs through the public OSS CLI.
    $publicCli = Join-Path $repoRoot 'merit.ps1'
    if (Test-Path -LiteralPath $publicCli) {
        $cliArgs = @('skills', 'install', '--target', $Target)
        if ($Target -eq 'Project' -and $ProjectPath) { $cliArgs += @('--path', $ProjectPath) }
        & $publicCli @cliArgs
        return ($LASTEXITCODE -eq 0)
    }
    $skillsSrc = Join-Path $repoRoot 'skills'
    if (-not (Test-Path -LiteralPath $skillsSrc)) {
        Write-Fail "skills/ missing under $repoRoot"
        return $false
    }
    $closeoutContractPath = Join-Path $repoRoot 'cfg\merit_closeout_contract.json'
    if (-not (Test-Path -LiteralPath $closeoutContractPath)) {
        Write-Fail "Missing closeout law contract: $closeoutContractPath"
        return $false
    }
    try { $closeoutContract = Get-Content -LiteralPath $closeoutContractPath -Raw -Encoding UTF8 | ConvertFrom-Json }
    catch { Write-Fail "Invalid closeout law contract: $closeoutContractPath"; return $false }
    $homeRoot = if ($env:USERPROFILE) { $env:USERPROFILE } else { $env:HOME }
    $resolved = switch ($Target) {
        'Claude' { 'ClaudeCode' }
        'Agents' { 'VSCode' }
        'Grok' { 'GrokBot' }
        default { $Target }
    }
    $destRoot = switch ($resolved) {
        'Cursor' { Join-Path $homeRoot '.cursor\skills' }
        'ClaudeCode' { Join-Path $homeRoot '.claude\skills' }
        'Codex' {
            $codexHome = if ($env:CODEX_HOME) { $env:CODEX_HOME } else { Join-Path $homeRoot '.codex' }
            Join-Path $codexHome 'skills'
        }
        'VSCode' { Join-Path $homeRoot '.agents\skills' }
        'Hermes' { Join-Path $homeRoot '.hermes\skills' }
        'OpenClaw' { Join-Path $homeRoot '.openclaw\skills' }
        'GrokBot' { Join-Path $homeRoot '.grok\skills' }
        'Devin' { Join-Path $homeRoot '.devin\skills' }
        'Project' {
            if ([string]::IsNullOrWhiteSpace($ProjectPath)) {
                Write-Fail 'Project install requires -InstallSkillsPath (repo-root)'
                return $false
            }
            Join-Path (Resolve-Path $ProjectPath).Path '.cursor\skills'
        }
    }
    Write-Header "Install MERIT skills -> $destRoot"
    New-Item -ItemType Directory -Force -Path $destRoot | Out-Null
    $count = 0
    $fail = 0
    Get-ChildItem -LiteralPath $skillsSrc -Directory | ForEach-Object {
        $destSkill = Join-Path $destRoot $_.Name
        try {
            if (Test-Path -LiteralPath $destSkill) {
                Remove-Item -LiteralPath $destSkill -Recurse -Force
            }
            Copy-Item -LiteralPath $_.FullName -Destination $destSkill -Recurse -Force
            Write-Ok "install $($_.Name)"
            $count++
        }
        catch {
            Write-Fail ("install $($_.Name) failed: " + $_.Exception.Message)
            $fail++
        }
    }
    if ($fail -gt 0) {
        Write-Fail "Installed $count skills; $fail failed (Target=$Target)"
        return $false
    }
    Write-Ok "Installed $count skills (Target=$Target)"
    $pin = ''
    $verFile = Join-Path $repoRoot 'VERSION'
    if (Test-Path -LiteralPath $verFile) {
        $v = ((Get-Content -LiteralPath $verFile -Raw) -split '\r?\n')[0].Trim()
        if ($v) { $pin = "skills-v$v" }
    }
    $marker = @{
        schemaVersion  = 1
        skillsRepoRoot = $repoRoot
        installedAt    = (Get-Date).ToString('o')
        pin            = $pin
        installTarget  = $resolved
    } | ConvertTo-Json -Depth 3
    Set-Content -LiteralPath (Join-Path $destRoot '.merit-surface.json') -Value $marker -Encoding UTF8
    Write-Ok "Surface marker -> $(Join-Path $destRoot '.merit-surface.json')"
    $lawReceipt = @{
        schemaVersion = 1
        contractId = [string]$closeoutContract.contractId
        contractVersion = [int]$closeoutContract.schemaVersion
        lawCommand = [string]$closeoutContract.lawCommand
        validationCommand = [string]$closeoutContract.validationCommand
        releaseCommand = if ($resolved -eq 'Project') { '' } else { [string]$closeoutContract.ossReleaseCommand }
        chatThreeThreeRequired = [bool]$closeoutContract.chatThreeThreeRequired
        installedAt = (Get-Date).ToString('o')
        skillsPin = $pin
        sourceContractSha256 = (Get-FileHash -LiteralPath $closeoutContractPath -Algorithm SHA256).Hash.ToLowerInvariant()
        installTarget = $resolved
    } | ConvertTo-Json -Depth 4
    Set-Content -LiteralPath (Join-Path $destRoot '.merit-closeout.json') -Value $lawReceipt -Encoding UTF8
    Write-Ok "Closeout law receipt -> $(Join-Path $destRoot '.merit-closeout.json')"
    if ($resolved -eq 'Cursor') {
        $hooksDir = Join-Path $homeRoot '.cursor\hooks'
        New-Item -ItemType Directory -Force -Path $hooksDir | Out-Null
        $hookSource = Join-Path $repoRoot 'hooks\merit-closeout-stop.ps1'
        if (Test-Path -LiteralPath $hookSource) { Copy-Item -LiteralPath $hookSource -Destination (Join-Path $hooksDir 'merit-closeout-stop.ps1') -Force }
        $hooksPath = Join-Path $homeRoot '.cursor\hooks.json'
        $hooks = [ordered]@{ version = 1; hooks = [ordered]@{} }
        if (Test-Path -LiteralPath $hooksPath) {
            try {
                $existing = Get-Content -LiteralPath $hooksPath -Raw -Encoding UTF8 | ConvertFrom-Json
                if ($existing) { $hooks.version = if ($existing.version) { $existing.version } else { 1 }; foreach ($p in $existing.hooks.psobject.Properties) { $hooks.hooks[$p.Name] = @($p.Value) } }
            } catch { Write-Warning "Existing hooks.json is invalid; MERIT hook not merged and file preserved: $hooksPath"; $hooks = $null }
        }
        if ($hooks) {
            $stop = @($hooks.hooks['stop'])
            if (-not ($stop | Where-Object { $_.command -eq './hooks/merit-closeout-stop.ps1' })) { $stop += [ordered]@{ type = 'command'; command = './hooks/merit-closeout-stop.ps1'; timeout = 10 } }
            $hooks.hooks['stop'] = $stop
            $hooks | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $hooksPath -Encoding UTF8
            Write-Ok "Cursor stop hook installed -> $hooksPath"
        }
    } else {
        Write-Warning "No post-turn MERIT hook is supported for $resolved; law + 3-3 guidance and release receipt gate remain active."
    }
    if ($resolved -eq 'OpenClaw') {
        Write-Note 'Tip: openclaw skills install ./skills/<skill> for CLI single-skill installs.'
    }
    if ($resolved -eq 'Hermes') {
        Write-Note 'Tip: hermes skills tap add AgentDraven/merit-agent-skills for tap refresh.'
    }
    return $true
}

function Invoke-InstallSkillsMenu {
    Write-Header 'Install skills to AI host'
    Write-Info 'Same as repo merit.ps1 skills install  -  built into Merit-Hub (no separate script needed).'
    Write-Host ''
    Write-Host '  1 Cursor   2 Claude Code   3 Codex   4 VS Code/Agents'
    Write-Host '  5 Hermes   6 OpenClaw      7 Grok    8 Devin'
    Write-Host '  9 Project (repo path prompt)'
    Write-Host ''
    $pick = (Read-Host 'Host').Trim()
    $target = switch ($pick) {
        { $_ -in @('1', 'Cursor', 'cursor') } { 'Cursor' }
        { $_ -in @('2', 'Claude', 'ClaudeCode') } { 'ClaudeCode' }
        { $_ -in @('3', 'Codex', 'codex') } { 'Codex' }
        { $_ -in @('4', 'VSCode', 'Agents', 'VS Code') } { 'VSCode' }
        { $_ -in @('5', 'Hermes', 'hermes') } { 'Hermes' }
        { $_ -in @('6', 'OpenClaw', 'openclaw') } { 'OpenClaw' }
        { $_ -in @('7', 'Grok', 'GrokBot') } { 'GrokBot' }
        { $_ -in @('8', 'Devin', 'devin') } { 'Devin' }
        { $_ -in @('9', 'Project', 'project') } { 'Project' }
        default { $null }
    }
    if (-not $target) {
        Write-Warn 'Cancelled or unknown host.'
        return
    }
    $projPath = ''
    if ($target -eq 'Project') {
        $projPath = Read-Host 'Repo root path'
    }
    [void](Invoke-InstallMeritSkills -Target $target -ProjectPath $projPath)
}

function Test-Winget { return $Script:HubOnWindows -and [bool](Get-Command winget -ErrorAction SilentlyContinue) }

function Install-WingetPkg {
    param([string]$Id, [string]$Name)
    if (-not (Test-Winget)) {
        Write-Fail "winget missing; install $Name manually"
        return $false
    }
    Write-Info "Installing $Name ($Id) ..."
    & winget install --id $Id -e --accept-package-agreements --accept-source-agreements
    if ($LASTEXITCODE -eq 0 -or $LASTEXITCODE -eq -1978335189) {
        Write-Ok "$Name ok"
        return $true
    }
    Write-Fail "$Name failed (exit $LASTEXITCODE)"
    return $false
}

function Resolve-BasePythonExe {
    Refresh-ProcessPath
    foreach ($name in @('python', 'python3', 'py')) {
        $cmd = Get-Command $name -ErrorAction SilentlyContinue
        if (-not $cmd) { continue }
        if ($name -eq 'py') {
            try {
                $viaPy = & py -3 -c "import sys; print(sys.executable)" 2>$null
                if ($viaPy -and (Test-Path -LiteralPath $viaPy.Trim())) { return $viaPy.Trim() }
            }
            catch { }
            continue
        }
        if ($cmd.Source -and (Test-Path -LiteralPath $cmd.Source) -and ($cmd.Source -notmatch 'WindowsApps')) {
            return $cmd.Source
        }
    }
    if ($Script:HubOnWindows) {
        foreach ($c in @(
                (Join-Path $env:LOCALAPPDATA 'Programs\Python\Python312\python.exe'),
                (Join-Path $env:ProgramFiles 'Python312\python.exe')
            )) {
            if ($c -and (Test-Path -LiteralPath $c)) { return $c }
        }
    }
    return $null
}

function Get-MeritVenvPython {
    $tools = Get-MyMeritToolsRoot
    if ($Script:HubOnWindows) { return Join-Path $tools 'merit-venv\Scripts\python.exe' }
    return Join-Path $tools 'merit-venv/bin/python3'
}

function Set-MeritPythonShim {
    param([Parameter(Mandatory = $true)][string]$PythonExe)
    $tools = Get-MyMeritToolsRoot
    New-Item -ItemType Directory -Force -Path $tools | Out-Null
    if (-not (Test-Path -LiteralPath $PythonExe)) {
        Write-Fail "Python exe missing for shim: $PythonExe"
        return $false
    }
    if ($Script:HubOnWindows) {
        Set-Content -LiteralPath (Join-Path $tools 'merit-python.cmd') -Value "@echo off`r`n`"$PythonExe`" %*`r`n" -Encoding ASCII
        Write-Ok "Shim: $(Join-Path $tools 'merit-python.cmd') -> $PythonExe"
    }
    else {
        $shim = Join-Path $tools 'merit-python'
        Set-Content -LiteralPath $shim -Value "#!/usr/bin/env bash`nexec `"$PythonExe`" `"$@`"`n" -Encoding UTF8
        try { & chmod +x $shim } catch { }
        Write-Ok "Shim: $shim -> $PythonExe"
    }
    return $true
}

function Install-MeritToolsPython {
    $tools = Get-MyMeritToolsRoot
    Write-Header "Creating MERIT Python venv under MYMERITTOOLS ($tools)"
    $venvDir = Join-Path $tools 'merit-venv'
    $venvPy = if ($Script:HubOnWindows) { Join-Path $venvDir 'Scripts\python.exe' } else { Join-Path $venvDir 'bin/python3' }
    New-Item -ItemType Directory -Force -Path $tools | Out-Null
    if (Test-Path -LiteralPath $venvPy) {
        Write-Ok "Already present: $venvPy"
        [void](Set-MeritPythonShim -PythonExe $venvPy)
        return $true
    }
    $base = Resolve-BasePythonExe
    if (-not $base) {
        if ($Script:HubOnWindows) {
            if (-not (Install-WingetPkg -Id 'Python.Python.3.12' -Name 'Python 3.12')) { return $false }
        }
        else {
            Write-Fail 'Install python3 via your package manager, then re-run.'
            return $false
        }
        Refresh-ProcessPath
        $base = Resolve-BasePythonExe
        if (-not $base) {
            Write-Fail 'Python not on PATH - open a new terminal and re-run.'
            return $false
        }
    }
    Write-Ok "Base Python: $base"
    & $base -m venv $venvDir
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $venvPy)) {
        Write-Fail "venv create failed at $venvDir"
        return $false
    }
    [void](Set-MeritPythonShim -PythonExe $venvPy)
    Write-Ok "MERIT laptop Python: $venvPy"
    return $true
}

function Invoke-MeritPrereqs {
    Write-Header 'Prerequisites - check tools, Python venv, and MYMERIT* env'
    $tools = Get-MyMeritToolsRoot
    $app = Get-MyMeritAppRoot
    $toolsUser = [Environment]::GetEnvironmentVariable('MYMERITTOOLS', 'User')
    $appUser = [Environment]::GetEnvironmentVariable('MYMERITAPP', 'User')
    $needPersistTools = [string]::IsNullOrWhiteSpace($toolsUser)
    $needPersistApp = [string]::IsNullOrWhiteSpace($appUser)

    Write-Info '--- Environment (not the same as git/gh/pwsh) ---'
    Write-Ok "MYMERITTOOLS resolved = $tools"
    Write-Ok "MYMERITAPP    resolved = $app"
    if ($needPersistTools) { Write-Warn "MYMERITTOOLS User env - not persisted yet" }
    else { Write-Ok "MYMERITTOOLS User env already set = $toolsUser" }
    if ($needPersistApp) { Write-Warn "MYMERITAPP User env - not persisted yet" }
    else { Write-Ok "MYMERITAPP User env already set = $appUser" }

    # Ask path choices before assuming defaults (unless -Force).
    $pyChoice = 'V'  # V=venv G=global S=skip
    if (-not $Force) {
        if ($needPersistTools) {
            Write-Host ''
            Write-Note "Choose MYMERITTOOLS (laptop tools root). Enter keeps default."
            $ansTools = Read-Host "MYMERITTOOLS path [$tools]"
            if (-not [string]::IsNullOrWhiteSpace($ansTools)) {
                $tools = Expand-HomePath $ansTools
            }
        }
        if ($needPersistApp) {
            Write-Host ''
            Write-Note "Choose MYMERITAPP (OSS bench). Enter keeps default."
            $ansApp = Read-Host "MYMERITAPP path [$app]"
            if (-not [string]::IsNullOrWhiteSpace($ansApp)) {
                $app = Expand-HomePath $ansApp
            }
        }
    }

    Write-Host ''
    Write-Info '--- Tools ---'
    $needGit = -not (Get-Command git -ErrorAction SilentlyContinue)
    $pwshExe = Resolve-MeritPwshExe
    $needPwsh = -not $pwshExe
    $needGh = $true
    $ghExe = $null
    if ($Script:HubOnWindows) {
        foreach ($c in @(
                (Join-Path $env:ProgramFiles 'GitHub CLI\gh.exe'),
                (Join-Path ${env:ProgramFiles(x86)} 'GitHub CLI\gh.exe')
            )) {
            if ($c -and (Test-Path -LiteralPath $c)) { $ghExe = $c; break }
        }
    }
    if (-not $ghExe) {
        $ghCmd = Get-Command gh -ErrorAction SilentlyContinue
        $toolsGh = Join-Path (Get-MyMeritToolsRoot) 'gh'
        $isToolsShim = $ghCmd -and $ghCmd.Source -and (
            $ghCmd.Source.StartsWith($toolsGh, [StringComparison]::OrdinalIgnoreCase) -or
            $ghCmd.Source -match '(?i)[\\/]Tools[\\/]gh'
        )
        if ($ghCmd -and $ghCmd.Source -and -not $isToolsShim) {
            $ghExe = $ghCmd.Source
        }
    }
    if ($ghExe) { Write-Ok "gh - $ghExe"; $needGh = $false }
    else { Write-Warn 'gh - missing (optional; install for PRs / identity)' }

    if (-not $needGit) { Write-Ok ("Git - " + ((& git --version 2>&1 | Out-String).Trim())) }
    else { Write-Fail 'Git - missing' }
    if (-not $needPwsh) { Write-Ok "pwsh - $pwshExe" }
    else {
        Write-Warn 'pwsh - missing (hub runs on Windows PowerShell 5.1 for now; install pwsh for best experience)'
        Show-PwshInstallGuide
    }

    $venvPy = if ($Script:HubOnWindows) { Join-Path $tools 'merit-venv\Scripts\python.exe' } else { Join-Path $tools 'merit-venv/bin/python3' }
    $needPy = -not (Test-Path -LiteralPath $venvPy)
    $basePy = Resolve-BasePythonExe
    $toolsShim = if ($Script:HubOnWindows) { Join-Path $tools 'merit-python.cmd' } else { Join-Path $tools 'merit-python' }
    $pythonReady = (-not $needPy) -or (Test-Path -LiteralPath $toolsShim)
    if (-not $needPy) {
        Write-Ok "MERIT Python venv - $venvPy"
        $needPy = $false
        $pyChoice = 'V'
    }
    elseif ($pythonReady) {
        Write-Ok "MERIT Python shim present - $toolsShim (venv optional)"
        $needPy = $false
        $pyChoice = 'G'
    }
    else {
        Write-Warn "MERIT Python venv - MISSING at $venvPy"
        if ($basePy) {
            Write-Note "System Python found ($basePy)."
            Write-Info '  Venv (recommended/default): isolated under MYMERITTOOLS; does not change global Python.'
            Write-Info '  Global: point merit-python.cmd at system Python (no venv).'
            Write-Info '  Skip: leave unset for now.'
            if (-not $Force) {
                $pyAns = Read-Host 'Python for MERIT: [V]env (recommended) / [G]lobal shim / [S]kip [V/G/S] (Enter=V)'
                if ([string]::IsNullOrWhiteSpace($pyAns)) { $pyChoice = 'V' }
                elseif ($pyAns -match '^[Gg]') { $pyChoice = 'G' }
                elseif ($pyAns -match '^[Ss]') { $pyChoice = 'S'; $needPy = $false }
                else { $pyChoice = 'V' }
            }
        }
        else {
            Write-Note 'Base Python is also missing. Default V will install Python 3.12 then create the venv.'
            $pyChoice = 'V'
        }
    }

    $missingTools = [System.Collections.Generic.List[string]]::new()
    if ($needGit) { $missingTools.Add('Git') }
    if ($needPwsh) { $missingTools.Add('pwsh (PowerShell 7+)') }
    if ($needGh) { $missingTools.Add('GitHub CLI (gh) - optional') }
    if ($needPy) {
        if ($pyChoice -eq 'G') { $missingTools.Add("MERIT Python global shim -> $basePy") }
        else { $missingTools.Add("MERIT Python venv ($venvPy)") }
    }
    $needAnyTool = $needGit -or $needPwsh -or $needGh -or $needPy
    $needAnyEnv = $needPersistTools -or $needPersistApp

    if (-not $needAnyTool -and -not $needAnyEnv) {
        Write-Host ''
        Write-Ok 'Nothing missing. Tools and User env are already set.'
        return
    }

    Write-Host ''
    Write-Info '--- What y will do ---'
    if ($needAnyTool) {
        Write-Note 'Install / create:'
        foreach ($item in $missingTools) { Write-Info "    - $item" }
    }
    else {
        Write-Ok 'No packages to install (Git, gh, pwsh, and MERIT Python are present).'
    }
    if ($needAnyEnv) {
        Write-Note 'Set User environment variables:'
        if ($needPersistTools) { Write-Info "    - MYMERITTOOLS = $tools" }
        if ($needPersistApp) { Write-Info "    - MYMERITAPP = $app" }
    }

    if ($Force) {
        if ($needPersistTools) { Set-UserEnvVar -Name 'MYMERITTOOLS' -Value $tools }
        if ($needPersistApp) { Set-UserEnvVar -Name 'MYMERITAPP' -Value $app }
        if ($needGit) { [void](Install-WingetPkg -Id 'Git.Git' -Name 'Git') }
        if ($needPwsh) {
            if ($Script:HubOnWindows -and (Test-Winget)) {
                [void](Install-WingetPkg -Id 'Microsoft.PowerShell' -Name 'PowerShell 7+')
            }
            elseif ($Script:HubOnWindows) {
                [void](Install-MeritToolsPwshPortable)
            }
        }
        if ($needGh) { [void](Install-WingetPkg -Id 'GitHub.cli' -Name 'GitHub CLI') }
        if ($needPy) { [void](Install-MeritToolsPython) }
        return
    }

    $prompt = if ($needAnyTool -and $needAnyEnv) {
        'Install missing items and set User env listed above? [y/N]'
    }
    elseif ($needAnyTool) {
        'Install / create the missing items listed above? [y/N]'
    }
    else {
        'Set the User environment variables listed above? [y/N]'
    }
    $ans = Read-Host $prompt
    if ($ans -notmatch '^[Yy]') { Write-Warn 'Skipped.'; return }
    if ($needPersistTools) { Set-UserEnvVar -Name 'MYMERITTOOLS' -Value $tools }
    if ($needPersistApp) { Set-UserEnvVar -Name 'MYMERITAPP' -Value $app }
    if ($needGit) { [void](Install-WingetPkg -Id 'Git.Git' -Name 'Git') }
    if ($needPwsh) {
        if ($Script:HubOnWindows) {
            $how = Read-Host 'pwsh: [W]inget (Program Files) or [P]ortable to MYMERITTOOLS\pwsh [W/P/skip]'
            switch -Regex ($how) {
                '^[Pp]' { [void](Install-MeritToolsPwshPortable) }
                '^[Ww]' { [void](Install-WingetPkg -Id 'Microsoft.PowerShell' -Name 'PowerShell 7+') }
                default { Show-PwshInstallGuide }
            }
        }
        else {
            Show-PwshInstallGuide
        }
    }
    if ($needGh) { [void](Install-WingetPkg -Id 'GitHub.cli' -Name 'GitHub CLI') }
    if ($needPy) {
        if ($pyChoice -eq 'G' -and $basePy) {
            if (Set-MeritPythonShim -PythonExe $basePy) {
                Write-Ok "Using global Python for MERIT via merit-python shim ($basePy)."
            }
        }
        elseif ($pyChoice -eq 'S') {
             Write-Warn 'Python skipped - merit-python shim not set.'
        }
        else {
            [void](Install-MeritToolsPython)
        }
    }
}

function Ensure-MeritHubEnvAtStart {
    param([switch]$Reconfigure)
    if ($Force -and -not $Reconfigure) { return }
    Write-Header 'MYMERIT* environment'
    Write-HubEnvScopes
    if (Test-HubProcessBenchMode) {
        Write-Note 'MERIT_HUB_NO_PERSIST_ENV=1 -- using Process MYMERIT* only (multi-creator bench). User env not written.'
        Write-Ok "MYMERITTOOLS resolved = $(Get-MyMeritToolsRoot)"
        Write-Ok "MYMERITAPP    resolved = $(Get-MyMeritAppRoot)"
        return
    }
    $toolsUser = [Environment]::GetEnvironmentVariable('MYMERITTOOLS', 'User')
    $toolsProc = [Environment]::GetEnvironmentVariable('MYMERITTOOLS', 'Process')
    if ($Reconfigure -or [string]::IsNullOrWhiteSpace($toolsUser)) {
        $def = Get-DefaultMyMeritTools
        Write-Note 'MYMERITTOOLS User is empty (new laptop, or Pristine cleared it).'
        if ($toolsProc) { Write-Info "This process still has MYMERITTOOLS=$toolsProc (not persisted to User)." }
        Write-Info "Default: $def"
        $ans = Read-Host "MYMERITTOOLS path [$def]"
        $path = if ([string]::IsNullOrWhiteSpace($ans)) { $def } else { $ans }
        Set-UserEnvVar -Name 'MYMERITTOOLS' -Value (Expand-HomePath $path)
    }
    $appUser = [Environment]::GetEnvironmentVariable('MYMERITAPP', 'User')
    $appProc = [Environment]::GetEnvironmentVariable('MYMERITAPP', 'Process')
    if ($Reconfigure -or [string]::IsNullOrWhiteSpace($appUser)) {
        $def = Get-DefaultMyMeritApp
        Write-Note 'MYMERITAPP User is empty (new laptop, or Pristine cleared it).'
        if ($appProc) { Write-Info "This process still has MYMERITAPP=$appProc (not persisted to User)." }
        Write-Info "Default: $def"
        $ans = Read-Host "MYMERITAPP path [$def]"
        $path = if ([string]::IsNullOrWhiteSpace($ans)) { $def } else { $ans }
        Set-UserEnvVar -Name 'MYMERITAPP' -Value (Expand-HomePath $path)
    }
    [void](Import-HubOssHelpers)
}

function Ensure-MyMeritAppPrompt {
    $current = Get-MyMeritAppRoot
    $userSet = [Environment]::GetEnvironmentVariable('MYMERITAPP', 'User')
    if (-not [string]::IsNullOrWhiteSpace($userSet) -and -not $Force) {
        Write-Ok "MYMERITAPP = $current"
        return $current
    }
    Write-Note "OSS bench folder (skills + demo). Default: $(Get-DefaultMyMeritApp)"
    $ans = Read-Host "MYMERITAPP path [$current]"
    $path = if ([string]::IsNullOrWhiteSpace($ans)) { $current } else { $ans }
    $full = Expand-HomePath $path
    Set-UserEnvVar -Name 'MYMERITAPP' -Value $full
    return $full
}

function Invoke-GitClonePin {
    param(
        [string]$Url,
        [string]$Pin,
        [string]$Dest,
        [string]$Label
    )
    if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
        Write-Fail 'git not on PATH - run Prereqs (menu 1) first.'
        return $false
    }
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $Dest) | Out-Null
    $prevNative = $null
    if ($null -ne (Get-Variable -Name PSNativeCommandUseErrorActionPreference -ErrorAction SilentlyContinue)) {
        $prevNative = $PSNativeCommandUseErrorActionPreference
        $PSNativeCommandUseErrorActionPreference = $false
    }
    try {
        $gitDir = Join-Path $Dest '.git'
        if (Test-Path -LiteralPath $gitDir) {
            $beforeHead = (& git -C $Dest rev-parse --short HEAD 2>$null)
            Write-Attention "${Label}: pinned refresh -> $Pin (local $beforeHead)"
            Write-Info "Fetching / checking out exact supported tag $Pin ..."
            & git -C $Dest fetch --tags origin 2>&1 | Out-Host
            & git -C $Dest checkout --detach "refs/tags/$Pin" 2>&1 | Out-Host
            if ($LASTEXITCODE -eq 0) { Write-Attention "${Label}: PIN APPLIED -> $Pin (no floating branch update)" }
            if ($Dest -match '[\\/]merit-agent-skills$') { [void](Import-HubOssHelpers) }
            return ($LASTEXITCODE -eq 0)
        }
        if (Test-Path -LiteralPath $Dest) {
            Write-Fail "$Dest exists but is not a git clone - move aside and retry."
            return $false
        }
        Write-Info "Cloning $Url @ $Pin -> $Dest"
        & git clone --branch $Pin $Url $Dest
        if ($LASTEXITCODE -ne 0) {
            Write-Fail "git clone failed (exit $LASTEXITCODE)"
            return $false
        }
        Write-Ok "Cloned $Label @ $Pin"
            if ($Dest -match '[\\/]merit-agent-skills$') { [void](Import-HubOssHelpers) }
        return $true
    }
    finally {
        if ($null -ne $prevNative) { $PSNativeCommandUseErrorActionPreference = $prevNative }
    }
}

function Write-HubLegend {
    Write-Host ''
    Write-Host '  LEGEND  Primary: 1 Setup -> 2 Install -> 3 Try -> 4 Vault -> 5 Repo' -ForegroundColor White
    Write-Host '          Validation: 3V local demo | OCV hosted OC result' -ForegroundColor DarkGray
    Write-Host '          Publish: OC OSS in Cloud | VC Venture Capable | RC Repo in Cloud' -ForegroundColor DarkGray
    Write-Host '          0 is the only exit; subcommands are indented under their parent.' -ForegroundColor DarkGray
}

function Write-HubMap {
    param([string]$Here = '')
    if (-not (Test-HubVerbose)) { return }
    $mark = {
        param([string]$Step, [string]$Text)
        if ($Here -and $Step -eq $Here) { return "* $Text" }
        return "  $Text"
    }
    Write-HubLegend
    Write-Host ''
    Write-Host '  MAP (always)   * = you are here' -ForegroundColor White
    Write-Host ('  ' + (& $mark '1' '1 Setup laptop'))
    Write-Host '         |'
    Write-Host '         v'
    Write-Host ('  ' + (& $mark '2' '2 Install OSS  (J)'))
    Write-Host '         |'
    Write-Host ('         +--> ' + (& $mark '3' '3 Try it'))
    Write-Host ('                |--> ' + (& $mark '3V' '3V Validate local demo'))
    Write-Host ('                +--> ' + (& $mark 'OC' 'OC Publish OSS in Cloud'))
    Write-Host ('                       +--> ' + (& $mark 'OCV' 'OCV Validate hosted OC'))
    Write-Host ('         +--> ' + (& $mark '4' '4 Vault (local)'))
    Write-Host ('                +--> ' + (& $mark 'VC' 'VC Validate Venture Capable'))
    Write-Host ('         +--> ' + (& $mark '5' '5 Repo (local)'))
    Write-Host ('                +--> ' + (& $mark '5R' '5R Repo/Cloud status'))
    Write-Host ('                       +--> ' + (& $mark 'RC' 'RC Validate Repo in Cloud'))
    Write-Host ('         +--> ' + (& $mark '6' '6 Join MERIT (sign up)  after OC or 4'))
    Write-Host '         +--> 0 Stop'
}

function Write-HubDrillIn {
    param([string]$Step)
    if (-not (Test-HubVerbose)) { return }
    switch ($Step) {
        '1' { Write-Note 'Drill-in: git / gh / pwsh + MERIT Python (venv or global shim) under MYMERITTOOLS. Persist MYMERIT*. Not hosted.' }
        '2' { Write-Note 'Drill-in: clone merit-agent-skills pin only (no merit-demo). Optional host install via I. Not cloud.' }
        '3' { Write-Note 'Drill-in: clone public Mr-PI-Bala/merit-demo under MYMERITAPP, then open play\index.html. Still not hosted.' }
        'OC' { Write-Note 'Drill-in: publish play+cfg + portal/ marketing site to merit-prod; store activate MUST succeed. here.now is a platform-key upgrade (no laptop key).' }
        '4' { Write-Note 'Drill-in: clone private vault into ~/dev. Still local. Existing working clone is kept (no detach to Hub pin).' }
        'VC' { Write-Note 'Drill-in: operator grade after 4. BootStrap + gates + runtime. Vault stays private git - not hosted on merit-prod. Validate: git remote private, merit git verify, runtime verify.' }
        '5' { Write-Note 'Drill-in: clone a catalog consumer or provider repo to ~/dev/<GitHub user>/<folder>. Requires 4. Not OC.' }
        'R' { Write-Note 'Drill-in: same as 5 - local catalog clone. Pick role consumer|provider. First consumer: m4fi.' }
        'RC' { Write-Note 'Drill-in: deploy THAT repo to its production host (merit.ps1 deploy vercel). Not merit-prod DualRail (that is OC).' }
        '6' { Write-Note 'Drill-in: Join = sign up. Same key after OC (store register) or after 4 (operator/partner). Links only. Affiliate is ?affiliate= on register.' }
        default { }
    }
}

function Get-HubVaultDest {
    $cfg = Get-HubConfig
    $dev = Get-DevRoot
    $owner = [string]$cfg.vaultOwner
    if ([string]::IsNullOrWhiteSpace($owner)) { $owner = 'AgentDraven' }
    $repo = [string]$cfg.vaultRepo
    if ([string]::IsNullOrWhiteSpace($repo)) { $repo = 'merit-private-vault' }
    return Join-Path (Join-Path $dev $owner) $repo
}

function Write-HubReceipt {
    param([string]$Step)
    [void](Initialize-HubBackupRoot)
    $tools = Get-MyMeritToolsRoot
    $bench = Get-MyMeritAppRoot
    $venv = Join-Path $tools 'merit-venv'
    $skills = Join-Path $bench 'merit-agent-skills'
    $demo = Join-Path $bench 'merit-demo'
    $status = Join-Path $bench 'oss-bench.json'
    $vault = Get-HubVaultDest
    try {
        $stamp = Get-Date -Format 'yyyyMMdd-HHmmssfff'
        $receipt = [ordered]@{
            recordedAt = (Get-Date).ToString('o')
            step       = $Step
            release    = (Get-HubConfig).release
            hubScript  = $Script:HubScriptPath
            toolsRoot  = $tools
            appRoot    = $bench
            historyLog = $Script:HistoryLog
        } | ConvertTo-Json
        $receiptPath = Join-Path $Script:ReceiptRoot ("{0}-step-{1}.json" -f $stamp, $Step)
        Set-Content -LiteralPath $receiptPath -Value $receipt -Encoding UTF8
        Write-Info "Receipt saved: $receiptPath"
    }
    catch { Write-Warn "Could not save Hub receipt: $($_.Exception.Message)" }
    Write-Host ''
    Write-Host "  RECEIPT - step $Step" -ForegroundColor Cyan
    Write-Host '  LEGEND: 1 Setup | 2 Install OSS | 3 Try it | 3V Validate demo | O/OC OSS in Cloud + OCV hosted validation | 0 Stop' -ForegroundColor DarkGray
    switch ($Step) {
        '1' {
            Write-Info "Hub script : $Script:HubScriptPath"
            if (Test-Path -LiteralPath $venv) { Write-Ok "Tools venv : $venv" } else { Write-Warn "Tools venv missing: $venv" }
            Write-Info "Bench      : $bench"
            Write-Note 'Not hosted. Cloud starts at OC after Install OSS + Try it.'
        }
        '2' {
            if (Test-Path -LiteralPath (Join-Path $skills 'merit.ps1')) { Write-Ok "Skills : $skills" } else { Write-Warn "Skills missing: $skills" }
            Write-Info "Status : $status"
            Write-Note 'Skills only on this step. merit-demo is Hub 3 (public Mr-PI-Bala clone).'
        }
        '3' {
            $play = Join-Path $demo 'play\index.html'
            if (Test-Path -LiteralPath $play) { Write-Ok "Local play: $play" } else { Write-Warn "Local play missing: $play (re-run 3; needs network for github.com/Mr-PI-Bala/merit-demo)" }
            Write-Note 'Not hosted yet. OC puts this on merit-prod.'
        }
        'OC' {
            $state = $null
            if (Get-Command Get-OssState -ErrorAction SilentlyContinue) { $state = Get-OssState }
            $cid = ''
            try { $cid = [string]$state.ocConsumerId } catch { }
            $playUrl = ''
            try { $playUrl = [string]$state.ocPlayUrl } catch { }
            $regUrl = ''
            try { $regUrl = [string]$state.ocRegisterUrl } catch { }
            $hn = ''
            try { $hn = [string]$state.ocHereNowUrl } catch { }
            $portalUrl = ''
            try { $portalUrl = [string]$state.ocPortalUrl } catch { }
            $pname = ''
            try { $pname = [string]$state.ocProductName } catch { }
            if ($cid) { Write-Ok "consumer_id: $cid" } else { Write-Warn 'No OC consumer_id yet' }
            if ($pname) { Write-Info "product   : $pname" }
            $playLive = $false
            $portalLive = $false
            if ($playUrl -match '^https?://') {
                try {
                    $playHtml = [string](Invoke-WebRequest -Uri $playUrl -UseBasicParsing -TimeoutSec 45).Content
                    $playLive = ($playHtml -match 'createAppShell' -and $playHtml -match 'Register free' -and $playHtml -notmatch 'Play UI not published')
                } catch { $playLive = $false }
            }
            if ($portalUrl -match '^https?://') {
                try {
                    $siteHtml = [string](Invoke-WebRequest -Uri $portalUrl -Headers @{ Accept = 'text/html' } -UseBasicParsing -TimeoutSec 45).Content
                    $portalLive = ($siteHtml.Length -gt 300 -and $siteHtml -notmatch 'Play UI not published' -and $siteHtml -notmatch '"error"\s*:\s*"not_found"')
                } catch { $portalLive = $false }
            }
            if ($playUrl) {
                if ($playLive) { Write-Ok "play      : $playUrl" } else { Write-Fail "play      : $playUrl (not DualRail yet -- unpublished shell)"; $Script:HubStepFailed = $true }
            } else { Write-Warn 'play URL missing' }
            if ($regUrl) { Write-Ok "register  : $regUrl" } else { Write-Warn 'register URL missing (activate required)' }
            if ($portalUrl) {
                if ($portalLive) { Write-Ok "portal    : $portalUrl" } else { Write-Fail "portal    : $portalUrl (marketing site not live)"; $Script:HubStepFailed = $true }
            } else { Write-Warn 'marketing portal missing - OC publishes the demo portal/ tree' }
            if ($hn -match '^https?://') {
                Write-Ok "here.now  : $hn"
            } elseif ($hn) {
                Write-Note "here.now  : not published ($hn). Marketing portal above is MERIT-hosted; no laptop key was ever asked for."
            } else {
                Write-Note 'here.now  : not published (platform-key upgrade).'
            }
            Write-Note 'Subscribers get: guest play, journal/AMA shells, marketing portal, Community Member $0. Not Plus, not payouts, not vault.'
        }
        '4' {
            if (Test-Path -LiteralPath (Join-Path $vault '.git')) { Write-Ok "Vault (local): $vault" } else { Write-Warn "Vault not cloned: $vault" }
            Write-Note 'Still local. VC is operator grade (BootStrap/gates), not a hosted vault.'
        }
        'VC' {
            if (Test-Path -LiteralPath (Join-Path $vault '.git')) { Write-Ok "Vault local: $vault" } else { Write-Warn 'Run 4 first (clone vault).' }
            Write-Note 'OC = freeware Community Member on merit-prod. VC = operator/tenant grade. Vault is not published to merit-prod.'
        }
        '5' {
            Write-Note 'R = local catalog clone under ~/dev/<user>/<folder>. Run 4 first. Pick role consumer or provider.'
        }
        'R' {
            Write-Note 'R = local catalog clone. Next: RC for that repo host, or mXout from the clone.'
        }
        'RC' {
            Write-Note 'RC = this catalog repo on its Vercel/host. Not OC (OSS demo on merit-prod).'
        }
        '6' {
            $demoRoot = ''
            try { $demoRoot = [string](Get-OssState).demoFolder } catch { }
            $provider = Get-HubProviderProfile -DemoRoot $demoRoot
            $gw = ([string]$provider.gateway).TrimEnd('/')
            $reg = if ($provider.register_base) { ([string]$provider.register_base).TrimEnd('/') } else { "$gw/store" }
            Write-Info "$gw/portal/"
            Write-Info "$gw/portal/partners.html"
            Write-Info "After OC: $reg/{your-oc-id}/register"
            Write-Note 'Join (sign up) after OC or after 4 - same key. Affiliate: ?affiliate= on register. Not a here.now slug.'
        }
    }
}

function Ensure-HubOssHelpers {
    $oss = Get-HubOssInternalScript
    if (-not (Test-Path -LiteralPath $oss)) {
        # Prefer bench skills even if Resolve-MeritSkillsRepoRoot pointed elsewhere (IDE marker).
        $benchOss = Join-Path (Get-MyMeritAppRoot) 'merit-agent-skills\merit\modules\Merit.Oss.ps1'
        if (Test-Path -LiteralPath $benchOss) {
            Write-Warn "Primary OSS path missing ($oss) - loading bench copy: $benchOss"
            return (Import-HubOssHelpersFromSkills -SkillsRoot (Join-Path (Get-MyMeritAppRoot) 'merit-agent-skills'))
        }
        Write-Fail "Install OSS internals missing: $oss"
        Write-Note 'Run Hub 2 first so merit-agent-skills is cloned under MYMERITAPP.'
        return $false
    }
    if (-not (Import-HubOssHelpers)) {
        $benchSkills = Join-Path (Get-MyMeritAppRoot) 'merit-agent-skills'
        if (Import-HubOssHelpersFromSkills -SkillsRoot $benchSkills) { return $true }
        Write-Fail "OSS helpers did not load Invoke-OssEnsureDemo from $oss"
        return $false
    }
    return $true
}

function New-HubOcConsumerId {
    return ('oc-' + [guid]::NewGuid().ToString('n').Substring(0, 10))
}

function Invoke-HubSetupLaptop {
    Write-Header '1 Setup laptop'
    Write-HubMap -Here '1'
    Write-HubDrillIn '1'
    # Option 1 is the recovery/reset path as well as first-time setup: always
    # let the user correct both roots instead of silently reusing stale values.
    Ensure-MeritHubEnvAtStart -Reconfigure
    [void](Invoke-MeritPrereqs)
    Write-HubReceipt '1'
    Write-HubNextSteps '1'
}

function Invoke-HubInstallOss {
    param([switch]$SkipPrereqs)
    $cfg = Get-HubConfig
    Write-Header "2 Install OSS @ $($cfg.skillsPin)"
    Write-HubMap -Here '2'
    Write-HubDrillIn '2'
    if (-not $SkipPrereqs) { [void](Invoke-MeritPrereqs) }
    $bench = Ensure-MyMeritAppPrompt
    $skillsDest = Join-Path $bench 'merit-agent-skills'
    $ok = Invoke-GitClonePin -Url ([string]$cfg.skillsUrl) -Pin ([string]$cfg.skillsPin) -Dest $skillsDest -Label 'merit-agent-skills'
    if (-not $ok) {
        Write-Fail 'Skills clone failed. Fix git/network and retry 2. Menu stays available after Next.'
        Write-HubReceipt '2'
        Write-HubNextSteps '2'
        return
    }

    if (-not $Force) {
        $ins = Read-Host 'Install MERIT skills to an AI host now? [y/N] (menu I later)'
        if ($ins -match '^[Yy]') {
            Invoke-InstallSkillsMenu
        }
    }

    $benchSaved = $false
    if (Import-HubOssHelpersFromSkills -SkillsRoot $skillsDest) {
        try {
            $st = Get-OssState
            Save-OssState $st
            $benchSaved = $true
            Write-Ok "oss-bench.json refreshed under $bench"
        }
        catch {
            Write-Fail ("Could not refresh oss-bench.json: " + $_.Exception.Message)
            Write-Note 'Skills clone is OK; status file update failed. Re-run 2 or W after fixing helpers.'
        }
    }
    elseif (Ensure-HubOssHelpers) {
        try {
            $st = Get-OssState
            Save-OssState $st
            $benchSaved = $true
            Write-Ok "oss-bench.json refreshed under $bench"
        }
        catch {
            Write-Fail ("Could not refresh oss-bench.json: " + $_.Exception.Message)
        }
    }
    else {
        Write-Fail 'OSS helpers did not load (Get-OssState). Skills may still be cloned; oss-bench.json not updated.'
    }
    if ($benchSaved) {
         Write-Ok 'Install OSS complete (skills pin). merit-demo is not part of step 2 - use 3 Try it.'
    }
    else {
         Write-Fail 'Install OSS incomplete: skills pin may be cloned, but Get-OssState/Save failed after Import - do not treat as OK complete.'
        $Script:HubStepFailed = $true
    }
    Write-HubReceipt '2'
    Write-HubNextSteps '2'
}

function Ensure-HubDemoPlay {
    if (Test-HubDemoReady) { return $true }
    Write-Warn 'merit-demo play missing - cloning public showcase now (Hub 3 work; not Hub 2).'
    $cfg = Get-HubConfig
    $bench = Get-MyMeritAppRoot
    $skillsDest = Join-Path $bench 'merit-agent-skills'
    $ossPath = Join-Path $skillsDest 'merit\modules\Merit.Oss.ps1'
    if (-not (Test-Path -LiteralPath (Join-Path $skillsDest 'merit.ps1'))) {
        Write-Note 'Skills clone missing - cloning skills pin first (still not seeding demo via 2).'
        $okSkills = Invoke-GitClonePin -Url ([string]$cfg.skillsUrl) -Pin ([string]$cfg.skillsPin) -Dest $skillsDest -Label 'merit-agent-skills'
        if (-not $okSkills) {
            Write-Fail 'Cannot seed demo without merit-agent-skills. Fix git/network and retry 2 or 3.'
            return $false
        }
    }
    # Always prefer the bench skills BootStrap (authoritative for Invoke-OssEnsureDemo).
    $helpersOk = Import-HubOssHelpersFromSkills -SkillsRoot $skillsDest
    if (-not $helpersOk) {
        $helpersOk = Ensure-HubOssHelpers
    }
    # Re-check after Ensure; if still missing, force absolute re-dot-source.
    if (-not (Get-Command Invoke-OssEnsureDemo -ErrorAction SilentlyContinue)) {
        if (Test-Path -LiteralPath $ossPath) {
            Write-Warn "Invoke-OssEnsureDemo missing after Ensure-HubOssHelpers - re-dot-sourcing $ossPath"
            try {
                $before = @(Get-ChildItem function: -ErrorAction SilentlyContinue | ForEach-Object { $_.Name })
                . $ossPath
                Promote-HubDotsourcedFunctions -BeforeNames $before
            }
            catch {
                Write-Fail ("Re-dot-source failed for $ossPath : " + $_.Exception.Message)
            }
            $helpersOk = [bool](Get-Command Invoke-OssEnsureDemo -ErrorAction SilentlyContinue)
            if (-not $helpersOk) {
                Write-Fail "Invoke-OssEnsureDemo still missing after dotsource: $ossPath"
            }
        }
        else {
            Write-Fail "Bench OSS helpers path missing: $ossPath"
            $helpersOk = $false
        }
    }
    $seeded = $false
    if ($helpersOk -and (Get-Command Invoke-OssEnsureDemo -ErrorAction SilentlyContinue)) {
        try {
            $seeded = [bool](Invoke-OssEnsureDemo)
        }
        catch {
            Write-Fail ("merit-demo seed threw: " + $_.Exception.Message)
            Write-Warn 'Falling back to Hub-local git clone...'
            $seeded = [bool](Invoke-HubEnsureDemoFallback)
        }
    }
    else {
        Write-Warn 'OSS EnsureDemo helper unavailable - using Hub-local git clone fallback.'
        $seeded = [bool](Invoke-HubEnsureDemoFallback)
    }
    if (-not $seeded) {
        Write-Fail 'merit-demo seed failed. Public clone: https://github.com/Mr-PI-Bala/merit-demo.git (no GitHub login).'
        return $false
    }
    if (-not (Test-HubDemoReady)) {
        Write-Fail 'merit-demo still missing play\index.html after clone. Inspect MYMERITAPP\merit-demo.'
        return $false
    }
    Write-Ok 'merit-demo seeded under MYMERITAPP.'
    return $true
}

function Invoke-HubTryIt {
    Write-Header '3 Try it'
    Write-HubMap -Here '3'
    Write-HubDrillIn '3'
    if (-not (Ensure-HubDemoPlay)) {
        Write-HubReceipt '3'
        Write-HubNextSteps '3'
        return
    }
    $play = $null
    if (Ensure-HubOssHelpers -and (Get-Command Get-OssState -ErrorAction SilentlyContinue)) {
        try {
            $state = Get-OssState
            if ($state -and $state.demoFolder) {
                $play = Join-Path ([string]$state.demoFolder) 'play\index.html'
            }
        }
        catch {
            Write-Warn ("Get-OssState failed after Ensure-HubDemoPlay: " + $_.Exception.Message)
        }
    }
    if (-not $play -or -not (Test-Path -LiteralPath $play)) {
        $play = Join-Path (Get-MyMeritAppRoot) 'merit-demo\play\index.html'
    }
    if (-not (Test-Path -LiteralPath $play)) {
        Write-Fail "Local play missing: $play"
        Write-HubReceipt '3'
        Write-HubNextSteps '3'
        return
    }
    # Use the consumer's HTTP server so absolute/relative links (especially
    # Marketing portal) behave like a real deployment.  file:// is smoke-only.
    $demoRoot = Split-Path -Parent $play
    $demoRoot = Split-Path -Parent $demoRoot
    $cli = Join-Path $demoRoot 'merit.ps1'
    $opened = $false
    if (Test-Path -LiteralPath $cli) {
        try {
            Write-Attention 'Step 3 architecture: local HTML/portal shell + hosted merit_workbench runtime from merit-prod.'
            Write-Note 'This is a thin consumer scaffold; it does not copy or mimic the cloud workbench locally.'
            $listener = Get-NetTCPConnection -LocalPort 3000 -State Listen -ErrorAction SilentlyContinue | Select-Object -First 1
            if ($listener) {
                Write-Ok 'Reusing the existing merit-demo HTTP server on port 3000.'
            } else {
                $log = Join-Path $demoRoot 'merit-demo docs\IAR\evidence\hub-serve.log'
                New-Item -ItemType Directory -Force -Path (Split-Path $log) | Out-Null
                $runner = Resolve-HubPowerShellRunner
                Start-Process -FilePath $runner -WorkingDirectory $demoRoot -ArgumentList @('-NoProfile','-File',$cli,'serve') -RedirectStandardOutput $log -RedirectStandardError $log -WindowStyle Minimized | Out-Null
                $ready = $false
                for ($i = 0; $i -lt 20; $i++) {
                    Start-Sleep -Milliseconds 250
                    try {
                        $probe = Invoke-WebRequest -UseBasicParsing -Uri 'http://localhost:3000/play/' -TimeoutSec 1 -ErrorAction Stop
                        if ($probe.StatusCode -ge 200 -and $probe.StatusCode -lt 500) { $ready = $true; break }
                    } catch { }
                }
                if ($ready) {
                    Write-Ok 'Started the merit-demo HTTP server on port 3000 (output -> IAR/evidence/hub-serve.log).'
                } else {
                    Write-Warn 'The merit-demo HTTP server did not answer within 5 seconds; check IAR/evidence/hub-serve.log.'
                }
            }
            Start-Process 'http://localhost:3000/play/'
            Write-Ok 'Serving merit-demo over HTTP and opening http://localhost:3000/play/.'
            Write-Note 'Leave the server window running while testing; stop it with Ctrl+C when finished.'
            $opened = $true
        } catch { Write-Warn "HTTP serve could not start ($($_.Exception.Message)); opening file smoke view instead." }
    }
    if (-not $opened) { try { Start-Process $play } catch { Write-Warn "Could not open browser: $($_.Exception.Message)" } }
    Write-HubReceipt '3'
    Write-HubNextSteps '3'
}

function Invoke-HubOc {
    Write-Header 'OC  OSS in the Cloud'
    Write-HubMap -Here 'OC'
    Write-HubDrillIn 'OC'
    if (-not (Ensure-HubDemoPlay)) {
        Write-HubReceipt 'OC'
        return
    }
    if (-not (Ensure-HubOssHelpers)) { return }
    $state = Get-OssState
    $cli = Join-Path ([string]$state.skillsFolder) 'merit.ps1'
    $demo = [string]$state.demoFolder
    $provider = Get-HubProviderProfile -DemoRoot $demo
    $gateway = ([string]$provider.gateway).TrimEnd('/')
    if (-not (Test-Path -LiteralPath $cli)) {
        Write-Fail "merit.ps1 missing: $cli - run 2 first."
        return
    }
    if (-not (Test-Path -LiteralPath (Join-Path $demo 'play\index.html'))) {
        Write-Fail "Demo play missing under $demo - run 3."
        return
    }
    $preflight = Join-Path $Script:HubRoot 'oc-preflight.ps1'
    if (Test-Path -LiteralPath $preflight) {
        Write-Attention "Running OC preflight: local routes, CompatSet pin/artifact, $gateway health, and here.now (if configured)."
        & (Resolve-HubPowerShellRunner) -NoProfile -File $preflight -DemoRoot $demo -Gateway $gateway
        if ($LASTEXITCODE -ne 0) { $Script:HubStepFailed=$true; Write-Fail 'OC stopped by preflight. Fix the listed checks, then retry O.'; Write-HubReceipt 'OC'; return }
    }
    $cid = ''
    try { $cid = [string]$state.ocConsumerId } catch { }
    if ($NewOc -or [string]::IsNullOrWhiteSpace($cid) -or $cid -notmatch '^oc-') {
        $cid = New-HubOcConsumerId
        if ($NewOc) { Write-Note " -NewOc: minting $cid (not reusing oss-bench.json)" }
    }
    $defaultName = 'My DualRail app'
    try {
        $bp = Join-Path $demo 'cfg\branding.json'
        if (Test-Path -LiteralPath $bp) {
            $b = Get-Content -LiteralPath $bp -Raw -Encoding UTF8 | ConvertFrom-Json
            if ($b.product_name -and [string]$b.product_name -ne 'MERIT Demo') {
                $defaultName = [string]$b.product_name
            }
        }
    } catch { }
    $pname = [string]$env:MERIT_OC_PRODUCT_NAME
    if ([string]::IsNullOrWhiteSpace($pname)) {
        try { $pname = [string]$state.ocProductName } catch { $pname = '' }
    }
    if ([string]::IsNullOrWhiteSpace($pname)) {
        if ($env:MERIT_HUB_NO_ELEVATE -eq '1') {
            $pname = $defaultName
        } else {
            $ans = Read-Host "Product name (your DualRail face) [$defaultName]"
            $pname = if ([string]::IsNullOrWhiteSpace($ans)) { $defaultName } else { $ans.Trim() }
        }
    }
    Write-Attention "OC publish starting  |  product='$pname'  |  consumer=$cid"
    Write-Info 'The Hub will publish play/config, activate registration, publish the marketing portal, then run live checks.'
    $runner = Get-OssRunner
    $env:MERIT_VERIFY_QUIET = '1'
    $ocLines = & $runner.Exe -NoProfile -File $cli 'oc' '--path' $demo '--consumer-id' $cid '--product-name' $pname 6>&1
    foreach ($line in @($ocLines)) {
        $text = [string]$line
        if (-not $text.Trim()) { continue }
        if ($text -match '(?i)fail|error|denied|not found') { Write-Fail $text; continue }
        if ($text -match 'par scaffold OK') { Write-Ok 'Demo scaffold ready' }
        elseif ($text -match 'Packing play') { Write-Info 'Publishing play and configuration...' }
        elseif ($text -match 'Store activated') { Write-Ok 'Registration route activated' }
        elseif ($text -match 'Packing portal') { Write-Info 'Publishing marketing portal...' }
        elseif ($text -match 'OC here.now') { Write-Note ($text.Trim()) }
    }
    if ($LASTEXITCODE -ne 0) {
        $Script:HubStepFailed = $true
        Write-Fail "OC failed (exit $LASTEXITCODE). Play publish, store activate, and the marketing portal are all required; play-only is not OC-done."
        Write-HubReceipt 'OC'
        return
    }
    $gw = $gateway
    $store = if ($provider.register_base) { ([string]$provider.register_base).TrimEnd('/') } elseif ($provider.store) { ([string]$provider.store).TrimEnd('/') } else { "$gw/store" }
    $state.ocConsumerId = $cid
    $state.ocProductName = $pname
    $state.ocPlayUrl = "$gw/apps/$cid/play"
    $state.ocRegisterUrl = "$store/$cid/register"
    $state.ocPortalUrl = "$gw/apps/$cid/play/site"
    $state.ocHereNowUrl = ''
    # Scalar, not array: -match on an array filters and never fills $Matches.
    $receiptLine = [string](@($ocLines | ForEach-Object { "$_" } | Where-Object { $_ -match 'OC_RECEIPT ' } | Select-Object -Last 1))
    if ($receiptLine) {
        if ($receiptLine -match 'play=(\S+)') { $state.ocPlayUrl = $Matches[1] }
        if ($receiptLine -match 'register=(\S+)') { $state.ocRegisterUrl = $Matches[1] }
        if ($receiptLine -match 'portal=(\S+)') { $state.ocPortalUrl = $Matches[1] }
        if ($receiptLine -match 'herenow=(\S+)') { $state.ocHereNowUrl = $Matches[1] }
    } else {
        Write-Warn 'OC receipt line not captured from merit.ps1 - URLs below are the expected shapes, not confirmed output.'
    }
    Save-OssState $state
    Write-HubReceipt 'OC'
}

function Get-HubCatalogRows {
    $vault = Get-HubVaultDest
    $cfgPath = Join-Path $vault 'cfg\merit-config.json'
    if (-not (Test-Path -LiteralPath $cfgPath)) {
        Write-Fail "Vault catalog missing: $cfgPath"
        Write-Note 'Run 4 first so the private vault is on this laptop.'
        return @()
    }
    $cfg = Get-Content -LiteralPath $cfgPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $projects = $cfg.catalog.projects
    $acronyms = $cfg.catalog.repo_acronyms.projects
    $rows = @()
    foreach ($prop in $projects.PSObject.Properties) {
        $id = [string]$prop.Name
        $row = $prop.Value
        $status = ''
        if ($row.PSObject.Properties['lifecycle_status']) { $status = [string]$row.lifecycle_status }
        if ($status -eq 'archived') { continue }
        $explicitRole = ''
        if ($row.PSObject.Properties['role']) { $explicitRole = [string]$row.role }
        if ($explicitRole -eq 'pristine_mirror') { continue }
        $profile = ''
        if ($row.PSObject.Properties['conformance_profile']) { $profile = [string]$row.conformance_profile }
        $hubRole = ''
        if ($profile -match 'provider') { $hubRole = 'provider' }
        elseif ($profile -match 'consumer') { $hubRole = 'consumer' }
        else { continue }
        $folder = $id
        if ($row.PSObject.Properties['folder'] -and $row.folder) { $folder = [string]$row.folder }
        $github = ''
        $acro = $acronyms.PSObject.Properties[$id]
        if ($acro -and $acro.Value.github) {
            $github = [string]$acro.Value.github
        }
        if ([string]::IsNullOrWhiteSpace($github)) {
            if ($id -in @('merit-demo', 'merit-test')) {
                $github = "Mr-PI-Bala/$folder"
            }
            else {
                $github = "AgentDraven/$folder"
            }
        }
        $owner, $repo = $github.Split('/', 2)
        if ([string]::IsNullOrWhiteSpace($owner) -or [string]::IsNullOrWhiteSpace($repo)) { continue }
        $dest = Join-Path (Join-Path (Get-DevRoot) $owner) $folder
        $rows += [pscustomobject]@{
            Id       = $id
            Role     = $hubRole
            Folder   = $folder
            Owner    = $owner
            Repo     = $repo
            Github   = $github
            Dest     = $dest
            Cloned   = (Test-Path -LiteralPath (Join-Path $dest '.git'))
        }
    }
    return $rows
}

function Show-HubCatalogPicker {
    param(
        [string]$WantRole,
        [object[]]$Rows
    )
    $i = 1
    foreach ($row in $Rows) {
        $mark = if ($row.Cloned) { 'cloned' } else { 'missing' }
        Write-Host ("    {0,2}. {1,-16} {2,-10} {3,-28} [{4}]" -f $i, $row.Id, $row.Role, $row.Github, $mark)
        $i++
    }
    if ($WantRole -eq 'consumer') {
        Write-Note 'First consumer on this laptop: m4fi (type m4fi or its number).'
    }
}

function Invoke-HubCloneCatalogRow {
    param($Row)
    if (-not $Row) { return $false }
    if ($Row.Cloned) {
        Write-Ok ("Already cloned: {0}" -f $Row.Dest)
        return $true
    }
    if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
        Write-Fail 'git not on PATH - run 1 first.'
        return $false
    }
    $parent = Split-Path -Parent $Row.Dest
    New-Item -ItemType Directory -Force -Path $parent | Out-Null
    if ((Test-Path -LiteralPath $Row.Dest) -and -not (Test-Path -LiteralPath (Join-Path $Row.Dest '.git'))) {
        $items = @(Get-ChildItem -LiteralPath $Row.Dest -Force -ErrorAction SilentlyContinue)
        if ($items.Count -gt 0) {
            Write-Fail ("{0} exists but is not a git clone - move aside and retry." -f $Row.Dest)
            return $false
        }
        Write-Note ("Empty placeholder OK: {0}" -f $Row.Dest)
    }
    $url = "https://github.com/$($Row.Github).git"
    Write-Info "Cloning $url -> $($Row.Dest)"
    & git clone $url $Row.Dest
    if ($LASTEXITCODE -ne 0) {
        Write-Fail "git clone failed (exit $LASTEXITCODE). Sign in as $($Row.Owner) (GCM) and retry."
        return $false
    }
    Write-Ok ("Cloned {0} -> {1}" -f $Row.Id, $Row.Dest)
    Write-Note "Day-to-day: cd $($Row.Dest) then .\\scripts\\merit.ps1 mXout"
    return $true
}

function Invoke-HubR {
    Write-Header '5 R  catalog repo (local)'
    Write-HubMap -Here '5'
    Write-HubDrillIn '5'
    $vault = Get-HubVaultDest
    if (-not (Test-Path -LiteralPath (Join-Path $vault '.git'))) {
        Write-Fail 'Vault not cloned yet. Run 4 first (still local).'
        Write-HubReceipt '5'
        return
    }
    $rows = @(Get-HubCatalogRows)
    if ($rows.Count -eq 0) { Write-HubReceipt '5'; return }

    $wantRole = $Role
    if ([string]::IsNullOrWhiteSpace($wantRole)) {
        if ($Force -and $CatalogProject) {
            $hit = $rows | Where-Object { $_.Id -eq $CatalogProject } | Select-Object -First 1
            if ($hit) { $wantRole = [string]$hit.Role }
        }
        if ([string]::IsNullOrWhiteSpace($wantRole) -and -not $Force) {
            $ans = Read-Host 'Role [C]onsumer / [P]rovider (default C)'
            if ($ans -match '^[Pp]') { $wantRole = 'provider' } else { $wantRole = 'consumer' }
        }
        if ([string]::IsNullOrWhiteSpace($wantRole)) { $wantRole = 'consumer' }
    }
    $filtered = @($rows | Where-Object { $_.Role -eq $wantRole })
    if ($filtered.Count -eq 0) {
        Write-Fail "No $wantRole catalog repos found."
        Write-HubReceipt '5'
        return
    }
    Write-Info "Role: $wantRole"
    Show-HubCatalogPicker -WantRole $wantRole -Rows $filtered

    $pick = $CatalogProject
    if ([string]::IsNullOrWhiteSpace($pick) -and -not $Force) {
        $pick = Read-Host 'Project id or number (consumer default: m4fi)'
    }
    if ([string]::IsNullOrWhiteSpace($pick) -and $wantRole -eq 'consumer') { $pick = 'm4fi' }
    $row = $null
    if ($pick -match '^\d+$') {
        $idx = [int]$pick
        if ($idx -ge 1 -and $idx -le $filtered.Count) { $row = $filtered[$idx - 1] }
    }
    else {
        $row = $filtered | Where-Object { $_.Id -eq $pick } | Select-Object -First 1
    }
    if (-not $row) {
        Write-Fail "Unknown catalog pick: $pick"
        Write-HubReceipt '5'
        return
    }
    $ok = Invoke-HubCloneCatalogRow -Row $row
    $script:HubLastCatalogRow = $row
    Write-HubReceipt 'R'
    if ($ok) {
        Write-Ok ("R local: {0}" -f $row.Dest)
        if (-not $Force) {
            $next = Read-Host 'Run RC (deploy this repo to its host) now? [y/N]'
            if ($next -match '^[Yy]') { Invoke-HubRc }
        }
    }
}

function Invoke-HubRc {
    Write-Header 'RC  catalog repo in the Cloud'
    Write-HubMap -Here 'RC'
    Write-HubDrillIn 'RC'
    $vault = Get-HubVaultDest
    if (-not (Test-Path -LiteralPath (Join-Path $vault '.git'))) {
        Write-Fail 'Vault not cloned yet. Run 4 then 5 R first.'
        Write-HubReceipt 'RC'
        return
    }
    $row = $null
    if ($script:HubLastCatalogRow) { $row = $script:HubLastCatalogRow }
    $rows = @(Get-HubCatalogRows)
    $pick = $CatalogProject
    if (-not $row -and $pick) {
        $row = $rows | Where-Object { $_.Id -eq $pick } | Select-Object -First 1
    }
    if (-not $row -and -not $Force) {
        $wantRole = $Role
        if ([string]::IsNullOrWhiteSpace($wantRole)) { $wantRole = 'consumer' }
        $filtered = @($rows | Where-Object { $_.Role -eq $wantRole -and $_.Cloned })
        if ($filtered.Count -eq 0) {
            Write-Fail "No cloned $wantRole repos. Run 5 R first."
            Write-HubReceipt 'RC'
            return
        }
        Show-HubCatalogPicker -WantRole $wantRole -Rows $filtered
        $ans = Read-Host 'Project id or number to deploy'
        if ($ans -match '^\d+$') {
            $idx = [int]$ans
            if ($idx -ge 1 -and $idx -le $filtered.Count) { $row = $filtered[$idx - 1] }
        }
        else {
            $row = $filtered | Where-Object { $_.Id -eq $ans } | Select-Object -First 1
        }
    }
    if (-not $row) {
        Write-Fail 'RC needs a catalog project. Pass -CatalogProject m4fi or run 5 R first.'
        Write-HubReceipt 'RC'
        return
    }
    if (-not $row.Cloned) {
        Write-Fail ("Not cloned yet: {0}. Run 5 R first." -f $row.Dest)
        Write-HubReceipt 'RC'
        return
    }
    Write-Ok ("R local: {0}" -f $row.Dest)
    Write-Note 'RC = this repo on its host (Vercel). OC is the OSS demo on merit-prod - different product.'
    $merit = Join-Path $vault 'scripts\merit.ps1'
    Write-Info "From $($row.Dest):"
    Write-Info "  & `"$merit`" deploy vercel -Project $($row.Id)"
    Write-HubReceipt 'RC'
    if ($Force) { return }
    $go = Read-Host "Run deploy vercel -Project $($row.Id) now? [y/N]"
    if ($go -notmatch '^[Yy]') {
        Write-Note 'Skipped deploy. Repo is local; RC when you are ready.'
        return
    }
    $prevCwd = $env:MERIT_OPERATOR_CWD
    $env:MERIT_OPERATOR_CWD = $row.Dest
    Push-Location $row.Dest
    try {
        & $merit deploy vercel -Project $row.Id
    }
    finally {
        Pop-Location
        if ($null -eq $prevCwd -or $prevCwd -eq '') { Remove-Item Env:MERIT_OPERATOR_CWD -ErrorAction SilentlyContinue }
        else { $env:MERIT_OPERATOR_CWD = $prevCwd }
    }
}

function Invoke-HubJoinMerit {
    Write-Header '6 Join MERIT'
    Write-HubMap -Here '6'
    Write-HubDrillIn '6'
    Write-HubReceipt '6'
    $demo = ''
    try { $demo = [string](Get-OssState).demoFolder } catch { }
    $portal = "$((Get-HubProviderProfile -DemoRoot $demo).gateway.TrimEnd('/'))/portal/"
    try { Start-Process $portal } catch { Write-Warn "Could not open $portal" }
}

function Invoke-HubVc {
    Write-Header 'VC  Venture Capable'
    Write-HubMap -Here 'VC'
    Write-HubDrillIn 'VC'
    $vault = Get-HubVaultDest
    if (-not (Test-Path -LiteralPath (Join-Path $vault '.git'))) {
        Write-Fail 'Vault not cloned yet. Run 4 first (still local).'
        Write-HubReceipt 'VC'
        return
    }
    Write-HubReceipt 'VC'
    Write-Note 'OC is freeware on merit-prod (Community Member). VC is the operator path.'
    $launch = Read-Host 'Launch vault operator BootStrap now? [y/N]'
    if ($launch -match '^[Yy]') {
        Invoke-JumpstartVault
    }
}

function Invoke-JumpstartOss {
    Invoke-HubInstallOss
}

function Enter-HubOssPhase {
    param([switch]$Chain)
    Remove-RetiredOssLiveBootStrap
    Invoke-HubInstallOss -SkipPrereqs:$false
}

function Invoke-JumpstartVault {
    $cfg = Get-HubConfig
    Write-Header '4 V (local)'
    Write-HubMap -Here '4'
    Write-HubDrillIn '4'
    [void](Invoke-MeritPrereqs)
    [void](Install-MeritVercelCli)
    $vaultDest = Get-HubVaultDest
    $gitDir = Join-Path $vaultDest '.git'
    if (Test-Path -LiteralPath $gitDir) {
        Write-Ok "Vault already cloned (working copy preserved): $vaultDest"
        Write-Note 'Cold-start pin is only for a missing clone. Hub will not detach this checkout to vaultPin.'
        Write-HubReceipt '4'
        if ($Force) { return }
        $go = Read-Host 'Launch vault BootStrap now? [y/N] (needed before VC operator menus)'
        if ($go -notmatch '^[Yy]') {
            Write-Note 'Vault is local. Run VC when you want operator grade (BootStrap).'
            return
        }
        $seedCmd = Join-Path $vaultDest 'BootStrap\seed-private-dev.cmd'
        $bootCmd = Join-Path $vaultDest 'BootStrap\MERIT_BootStrap.cmd'
        $bootPs1 = Join-Path $vaultDest 'BootStrap\MERIT_BootStrap.ps1'
        if (Test-Path -LiteralPath $seedCmd) { Write-Ok 'Launching seed-private-dev.cmd ...'; & $seedCmd; return }
        if (Test-Path -LiteralPath $bootCmd) { Write-Ok 'Launching vault MERIT_BootStrap.cmd ...'; & $bootCmd; return }
        if (Test-Path -LiteralPath $bootPs1) { Write-Ok 'Launching vault MERIT_BootStrap.ps1 ...'; & $bootPs1; return }
        Write-Fail 'Vault BootStrap not found on this clone.'
        return
    }

    $ok = Invoke-GitClonePin -Url ([string]$cfg.vaultUrl) -Pin ([string]$cfg.vaultPin) -Dest $vaultDest -Label 'merit-private-vault'
    if (-not $ok) { return }
    if (Get-Command Save-OssState -ErrorAction SilentlyContinue) {
        $st = Get-OssState
        $st.vaultFolder = $vaultDest
        Save-OssState $st
    }

    Write-HubReceipt '4'
    if ($Force) { return }
    $seedCmd = Join-Path $vaultDest 'BootStrap\seed-private-dev.cmd'
    $bootCmd = Join-Path $vaultDest 'BootStrap\MERIT_BootStrap.cmd'
    $bootPs1 = Join-Path $vaultDest 'BootStrap\MERIT_BootStrap.ps1'
    $go = Read-Host 'Launch vault BootStrap now? [y/N] (needed before VC operator menus)'
    if ($go -notmatch '^[Yy]') {
        Write-Note 'Vault is local. Run VC when you want operator grade (BootStrap).'
        return
    }
    if (Test-Path -LiteralPath $seedCmd) {
        Write-Ok 'Launching seed-private-dev.cmd ...'
        & $seedCmd
        return
    }
    if (Test-Path -LiteralPath $bootCmd) {
        Write-Ok 'Launching vault MERIT_BootStrap.cmd ...'
        & $bootCmd
        return
    }
    if (Test-Path -LiteralPath $bootPs1) {
        Write-Ok 'Launching vault MERIT_BootStrap.ps1 ...'
        & $bootPs1
        return
    }
    Write-Fail 'Vault BootStrap not found on pinned tag.'
}

function Install-MeritVercelCli {
    <#
      Keep the Vercel CLI inside the MERIT tools root. Authentication remains
      a separate session under C:\Tools\Vercel\profiles\v01; this function
      installs only the CLI package and never writes credentials.
    #>
    # Vercel is deliberately sandboxed in the canonical tools surface.  Do
    # not inherit a stale MYMERITTOOLS override (for example C:\DTools) for
    # this installer; the deploy wrapper resolves C:\Tools first as well.
    $tools = 'C:\Tools'
    $vercelRoot = Join-Path $tools 'Vercel'
    $cliRoot = Join-Path $vercelRoot 'cli'
    $profileRoot = Join-Path $vercelRoot 'profiles\v01'
    New-Item -ItemType Directory -Force -Path $cliRoot, $profileRoot | Out-Null
    $npm = Get-Command npm.cmd -ErrorAction SilentlyContinue
    if (-not $npm) { $npm = Get-Command npm -ErrorAction SilentlyContinue }
    if (-not $npm) {
        Write-Warn 'npm was not found; Vercel CLI was not installed. Install Node LTS, then rerun Vault setup.'
        return $false
    }
    $pkg = Join-Path $cliRoot 'package.json'
    if (-not (Test-Path -LiteralPath $pkg)) {
        Push-Location $cliRoot
        try { & $npm.Source init -y --silent | Out-Null } finally { Pop-Location }
    }
    $vercelBin = Join-Path $cliRoot 'node_modules\.bin\vercel.cmd'
    if (-not (Test-Path -LiteralPath $vercelBin)) {
        Write-Info 'Installing pinned Vercel CLI under MYMERITTOOLS\Vercel\cli ...'
        Push-Location $cliRoot
        try { & $npm.Source install --no-package-lock --no-save 'vercel@59.7.0' | Out-Host } finally { Pop-Location }
    }
    if (Test-Path -LiteralPath $vercelBin) {
        Set-Item -Path 'Env:MERIT_VERCEL_CLI' -Value $vercelBin
        Set-Item -Path 'Env:MERIT_VERCEL_GLOBAL_CONFIG' -Value $profileRoot
        Write-Ok "Vercel CLI ready: $vercelBin"
        Write-Note "Vercel profile root: $profileRoot (login session only; credentials are not bundled)"
        return $true
    }
    Write-Warn 'Vercel CLI installation did not complete.'
    return $false
}

function Invoke-HubSprawlScan {
    Write-Header 'Sprawl scan (G)'
    [void](Initialize-HubBackupRoot)
    [void](Invoke-HubVestigialReview -ScanOnly)
}

function Invoke-HubVestigialScan {
    Invoke-HubSprawlScan
}

function Show-MeritHubHelp {
    param([switch]$AgentLaw)
    [void](Initialize-HubBackupRoot)
    $cfg = Get-HubConfig
    Write-Header 'Merit-Hub'
    Write-Info "Location: $Script:HubScriptPath"
    Write-HubBuildIdentity
    Write-Info "Elevated: $(Test-HubAdmin)"
    Write-HubEnvScopes
    Write-Info "Resolved MYMERITTOOLS=$(Get-MyMeritToolsRoot)  MYMERITAPP=$(Get-MyMeritAppRoot)"
    Write-Info "History log (append): $Script:HistoryLog"
    Write-HubMap
    Write-Host ''
    if (Test-HubVerbose) {
        Write-Host '  +-- BEGINNER PATH ----------------------------------------------------+' -ForegroundColor Cyan
        Write-Host '  |  1 Setup -> 2 Install -> 3 Try -> 3V Validate -> OC Publish -> OCV |' -ForegroundColor Cyan
        Write-Host '  +---------------------------------------------------------------------+' -ForegroundColor Cyan
        Write-Host '  NEXT FOR A NEW LAPTOP: choose 1, then 2, then 3.' -ForegroundColor Green
        Write-Host '  LOCAL PROOF: 3V     CLOUD PROOF: OC → OCV     EXIT: 0' -ForegroundColor Magenta
        Write-Host ''
        Write-Host '  +-- ADVANCED PATHS ---------------------------------------------------+' -ForegroundColor Yellow
        Write-Host '  |  4 Vault -> VC Validate     5 Repo -> 5R Status -> RC Cloud check   |' -ForegroundColor Yellow
        Write-Host '  +---------------------------------------------------------------------+' -ForegroundColor Yellow
        Write-Host '  +-- HELPERS ----------------------------------------------------------+' -ForegroundColor DarkCyan
        Write-Host '  |  G scan  A archive  P pristine  S soft  I IDE  M app  T tools       |' -ForegroundColor DarkCyan
        Write-Host '  |  W surface  K CompatSet  H help                                     |' -ForegroundColor DarkCyan
        Write-Host '  +---------------------------------------------------------------------+' -ForegroundColor DarkCyan
    } else {
        Write-Host '  START:  1 Setup -> 2 Install -> 3 Try it' -ForegroundColor Green
        Write-Host '  PROVE:  3V local -> OC publish -> OCV hosted' -ForegroundColor Cyan
        Write-Host '  CLEAN:  G scan -> A archive -> P pristine  (S = soft cleanup)' -ForegroundColor Yellow
        Write-Host '  MORE:   4/VC Vault | 5/5R/RC Repo | I skills | K rollback | 0 exit' -ForegroundColor DarkCyan
        Write-Note 'Use -Verbose (or -v) for the journey map, paths, environment, and diagnostic details.'
    }
    Write-Host ''
     Write-Note 'Every action returns to this menu. Colors reinforce the words; copied logs remain understandable.'
    if ($AgentLaw) {
        Write-HubAgentCloseoutHint -Compact
    }
}

function Set-MyMeritToolsPrompt {
    $current = Get-MyMeritToolsRoot
    Write-Note "Laptop tools root (merit-venv, shims). Default: $(Get-DefaultMyMeritTools)"
    $ans = Read-Host "MYMERITTOOLS path [$current]"
    $path = if ([string]::IsNullOrWhiteSpace($ans)) { $current } else { $ans }
    Set-UserEnvVar -Name 'MYMERITTOOLS' -Value (Expand-HomePath $path)
}

function Invoke-HubOcTutorial {
    $bench = Get-MyMeritAppRoot
    $script = Join-Path $Script:HubRoot 'OC-Tutorial.ps1'
    $url = 'https://raw.githubusercontent.com/AgentDraven/merit-agent-skills/main/Merit-Hub/OC-Tutorial.ps1'
    if (Test-Path -LiteralPath $script) { Write-Info "OC tutorial helper found; refreshing latest copy from GitHub..." }
    else { Write-Warn "OC tutorial helper missing; downloading it from GitHub..." }
    try {
        Invoke-WebRequest -Uri ([Uri]$url) -Headers @{ 'Cache-Control' = 'no-cache' } -OutFile $script -UseBasicParsing -ErrorAction Stop
        Write-Ok "OC tutorial helper ready: $script"
    } catch { Write-Fail "Could not download OC tutorial helper: $($_.Exception.Message)"; return }
    Write-Attention 'OCV: walking through the published play, registration, and marketing URLs from the OC receipt.'
    & (Resolve-HubPowerShellRunner) -NoProfile -File $script -BenchRoot $bench
}

function Get-HubConsumerRegistrationUrl {
    param([string]$DemoRoot)
    try {
        if (Get-Command Get-OssState -ErrorAction SilentlyContinue) {
            $state = Get-OssState
            $receiptUrl = [string]$state.ocRegisterUrl
            if ($receiptUrl -match '^https?://') { return $receiptUrl }
        }
    } catch { }
    $contractPath = Join-Path $DemoRoot 'cfg\alpha_trial_consumer.json'
    if (Test-Path -LiteralPath $contractPath) {
        try {
            $contract = Get-Content -LiteralPath $contractPath -Raw -Encoding UTF8 | ConvertFrom-Json
            $contractUrl = [string]$contract.register_url
            if ($contractUrl -match '^https?://') { return $contractUrl }
        } catch { }
    }
    return ''
}

function Get-HubProviderProfile {
    param([string]$DemoRoot)
    $catalogPath = Join-Path (Split-Path -Parent $Script:HubRoot) 'cfg\live_ecosystems.json'
    if (-not (Test-Path -LiteralPath $catalogPath)) { throw "Provider ecosystem catalog missing: $catalogPath" }
    $catalog = Get-Content -LiteralPath $catalogPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $selected = ''
    $launch = Join-Path $DemoRoot '.merit_launch.md'
    if (Test-Path -LiteralPath $launch) {
        foreach ($line in Get-Content -LiteralPath $launch -Encoding UTF8) {
            if ($line -match '^\s*ecosystem_id\s*=\s*(\S+)') { $selected = $Matches[1]; break }
        }
    }
    if (-not $selected) { $selected = [Environment]::GetEnvironmentVariable('MERIT_ECOSYSTEM_ID', 'Process') }
    if (-not $selected) { $selected = [Environment]::GetEnvironmentVariable('MERIT_ECOSYSTEM_ID', 'User') }
    if (-not $selected) { $selected = [string]$catalog.default_ecosystem_id }
    $profile = @($catalog.ecosystems | Where-Object { [string]$_.id -eq $selected }) | Select-Object -First 1
    if (-not $profile) { throw "Unknown provider ecosystem '$selected'. Run merit.ps1 ecosystem list." }
    if ([string]$profile.status -ne 'live_public') { throw "Provider ecosystem '$selected' is $($profile.status), not live_public." }
    return $profile
}

function Invoke-HubTryItValidate {
    Write-Header '3V Validate the demo'
    Write-Note 'Run any check repeatedly, or choose A to run all checks. Enter returns to the Hub menu.'
    $url = 'http://localhost:3000/play/'
    while ($true) {
        Write-Host ''
        Write-Host '3V CHECKS' -ForegroundColor Cyan
        Write-Host '1  Open /play/ (local page + hosted MERIT workbench)'
        Write-Host '2  Open Register free (hosted; may open the MERIT commerce guide)'
        Write-Host '3  Open Marketing portal (local /portal/; OC/OCV opens the hosted copy)'
        Write-Host '4  Run merit.ps1 verify'
        Write-Host '5  Run merit.ps1 e2e'
        Write-Host 'A  Run all checks'
        Write-Host '0  Return to Hub menu'
        $c = (Read-Host '3V select').Trim()
        if ($c -match '^(0|q)$') { return }
        try {
            $demo = Get-MyMeritAppRoot; $repo = Join-Path $demo 'merit-demo'; $cli = Join-Path $repo 'merit.ps1'; $registerUrl = Get-HubConsumerRegistrationUrl -DemoRoot $repo
            switch -Regex ($c) {
                '^1$' { Start-Process $url; Write-Ok 'Opened /play/. Confirm Hosted Ready and mounted workbench.' }
                '^2$' { if ($registerUrl) { Start-Process $registerUrl; Write-Ok "Opened consumer registration: $registerUrl" } else { Write-Warn 'Registration URL missing. Run OC for this consumer or add its consumer-owned contract.' } }
                '^3$' { Start-Process 'http://localhost:3000/portal/'; Write-Ok 'Opened the local marketing portal. Use OC then OCV when you want the hosted portal URL.' }
                '^4$' { & (Resolve-HubPowerShellRunner) -NoProfile -File $cli verify }
                '^5$' { & (Resolve-HubPowerShellRunner) -NoProfile -File $cli e2e }
                '^[Aa]$' { $runner = Resolve-HubPowerShellRunner; Start-Process $url; if ($registerUrl) { Start-Process $registerUrl } else { Write-Warn 'Registration URL missing; skipped hosted registration.' }; Start-Process 'http://localhost:3000/portal/'; & $runner -NoProfile -File $cli verify; & $runner -NoProfile -File $cli e2e }
                default { Write-Warn 'Choose 1, 2, 3, 4, 5, A, or 0.' }
            }
        } catch { Write-Fail ("3V check failed: " + $_.Exception.Message) }
    }
}

function Write-HubBuildIdentity {
    $cfg = $null
    try { $cfg = Get-HubConfig } catch { }
    $release = if ($cfg -and $cfg.release) { [string]$cfg.release } else { 'unknown' }
    $pin = if ($cfg -and $cfg.skillsPin) { [string]$cfg.skillsPin } else { 'unknown' }
    $tip = 'unknown'
    try { $tip = ((Get-Content -LiteralPath (Join-Path $Script:HubRoot 'VERSION') -Raw) -split '\r?\n')[0].Trim() } catch { }
    $expectedPin = if ($tip -match '^\d+\.\d+\.\d+$') { 'skills-v' + $tip } else { 'unknown' }
    if ($release -eq $tip -or $tip -eq 'unknown') {
        Write-Ok ("MERIT Skills release {0} is ready." -f $release)
    } else {
        Write-Warn ("Hub release {0} differs from repository release {1}." -f $release, $tip)
        Write-Note 'Refresh the root launcher, then run Hub 2 before relying on the installed skills or docs.'
    }
    if ($pin -ne $expectedPin) {
        Write-Note ("Approved alternate CompatSet selected through K: {0}." -f $pin)
    }
    try {
        $reg = Join-Path $Script:HubRoot 'cfg\compatset.skills.json'
        $approved = @((Get-Content $reg -Raw | ConvertFrom-Json).sets | Where-Object { $_.status -eq 'supported' -and $_.pin -eq $pin })
        if (-not $approved) { Write-Warn "Embedded pin $pin is not present in the supported CompatSet registry." }
    } catch { Write-Warn 'Supported CompatSet registry could not be checked.' }
}

function Invoke-HubPathRecovery {
    param([string]$Choice)
    Write-Warn "The $Choice action could not use the configured MERIT folder."
    Write-Note 'Choose corrected roots now, then retry the same menu option.'
    try {
        Ensure-MeritHubEnvAtStart -Reconfigure
        Write-Ok 'MERIT paths refreshed. The menu remains open; retry the option.'
    }
    catch {
        Write-Fail ("Path repair failed: " + $_.Exception.Message)
        Write-Note 'Use M to change MYMERITAPP or T to change MYMERITTOOLS, then retry.'
    }
}

function Repair-HubProcessEnvironment {
    if (Test-HubProcessBenchMode) { return }
    foreach ($name in @('MYMERITTOOLS', 'MYMERITAPP')) {
        $current = [Environment]::GetEnvironmentVariable($name, 'Process')
        if (Test-HubConfiguredPathUsable -Path $current -Name $name) { continue }
        $fallback = if ($name -eq 'MYMERITTOOLS') { Get-DefaultMyMeritTools } else { Get-DefaultMyMeritApp }
        Set-Item -Path "Env:$name" -Value $fallback
        Write-Warn ("Using process-only default for {0}: {1}. The saved User value was not changed; choose menu 1 to repair it." -f $name, $fallback)
    }
}

function Invoke-HubListCompatSets {
    Write-Header 'Advanced: supported skills CompatSets'
    $cfg = Get-HubConfig
    $registry = Join-Path $Script:HubRoot 'cfg\compatset.skills.json'
    if (-not (Test-Path -LiteralPath $registry)) { Write-Fail "Supported CompatSet registry missing: $registry"; return }
    $sets = @((Get-Content $registry -Raw | ConvertFrom-Json).sets | Where-Object { $_.status -eq 'supported' } | Sort-Object { [version](($_.pin -replace '^skills-v','')) } -Descending)
    if (-not $sets) { Write-Fail 'No supported skills CompatSets are registered.'; return }
    Write-Host 'Supported skills CompatSets (curated registry):' -ForegroundColor Cyan
    for ($i=0;$i -lt $sets.Count;$i++) { Write-Host ("  {0}) {1}  released {2}  [{3}]" -f ($i+1),$sets[$i].pin,$sets[$i].releasedAt,$sets[$i].notes) }
    $pick = (Read-Host 'Choose a pin number, or Enter to keep the default').Trim()
    if ($pick -match '^\d+$' -and [int]$pick -ge 1 -and [int]$pick -le $sets.Count) {
        $selected = $sets[[int]$pick-1].pin
        $Script:EmbeddedHubConfigJson = $Script:EmbeddedHubConfigJson -replace '"skillsPin"\s*:\s*"[^"]+"', ('"skillsPin": "' + $selected + '"')
        Write-Attention "Selected approved CompatSet $selected for this Hub session."
    } else { Write-Note 'Default CompatSet retained.' }
}

function Show-InteractiveMenu {
    $Script:HubInteractiveAction = $true
    try {
        Ensure-MeritHubEnvAtStart
    }
    catch {
        Write-Fail ("Env setup: " + $_.Exception.Message)
        Write-Note 'Continuing to menu anyway.'
    }
    try { Remove-RetiredOssLiveBootStrap } catch { Write-Warn ("Retired BootStrap cleanup: " + $_.Exception.Message) }
    try { Write-MeritSurfaceReceipt } catch { Write-Fail ("Surface map: " + $_.Exception.Message); Write-Note 'Continuing to menu anyway.' }
    $pending = ''
    while ($true) {
        if (-not $pending) {
            Show-MeritHubHelp
             Write-Host '  Recommended:  1 then 2 then 3  *  cleanup: G then A then P' -ForegroundColor Yellow
            Write-Host ''
        }
        $c = if ($pending) { $pending } else { (Read-Host 'Select').Trim() }
        $pending = ''
        try {
            switch -Regex ($c) {
                '^(P|p|Pristine)$' {
                    Invoke-Mode -Mode Pristine
                    Write-Note 'A/P/S finished - Hub stays open. Enter=menu; continue with 1 then 2 then 3, or 0 to exit.'
                    $pending = Read-HubContinue
                }
                '^(S|s|Soft)$' {
                    Invoke-Mode -Mode Soft
                    Write-Note 'A/P/S finished - Hub stays open. Enter=menu; continue with 1 then 2 then 3, or 0 to exit.'
                    $pending = Read-HubContinue
                }
                '^(A|a|B|b|BackupOnly|PrePristine|Archive)$' {
                    Invoke-Mode -Mode PrePristine
                    Write-Note 'A/P/S finished - Hub stays open. Enter=menu; continue with 1 then 2 then 3, or 0 to exit.'
                    $pending = Read-HubContinue
                }
                '^1$' { Invoke-HubSetupLaptop; $pending = Read-HubContinue }
                '^(2|J|j|Jumpstart|Oss)$' { Invoke-HubInstallOss; $pending = Read-HubContinue }
                '^3$' { Invoke-HubTryIt; $pending = Read-HubContinue }
                '^(3V|3v)$' { Invoke-HubTryItValidate; $pending = Read-HubContinue }
                '^(OC|oc|Oc)$' { Invoke-HubOc; $pending = Read-HubContinue }
                '^(OCV|ocv)$' { Invoke-HubOcTutorial; $pending = Read-HubContinue }
                '^(4|Vault)$' { Invoke-JumpstartVault; $pending = Read-HubContinue }
                '^(VC|vc|Vc)$' { Invoke-HubVc; $pending = Read-HubContinue }
                '^(5|5R|5r|R)$' { Invoke-HubR; $pending = Read-HubContinue }
                '^(RC|rc|Rc)$' { Invoke-HubRc; $pending = Read-HubContinue }
                '^6$' { Invoke-HubJoinMerit; $pending = Read-HubContinue }
                { $_ -in @('I', 'i', 'Install', 'InstallSkills') } { Invoke-InstallSkillsMenu; $pending = Read-HubContinue }
                { $_ -in @('M', 'm') } { Ensure-MyMeritAppPrompt | Out-Null; $pending = Read-HubContinue }
                { $_ -in @('T', 't') } { Set-MyMeritToolsPrompt; $pending = Read-HubContinue }
                { $_ -in @('W', 'w', 'Where', 'Surface') } { Invoke-HubSurface; $pending = Read-HubContinue }
                { $_ -in @('K', 'k', 'CompatSet', 'Pins') } { Invoke-HubListCompatSets; $pending = Read-HubContinue }
                { $_ -in @('G', 'g', 'Sprawl', 'Vestigial') } { Invoke-HubSprawlScan; $pending = Read-HubContinue }
                '^(H|h|\?|Help)$' { continue }
                '^(0|Q|q|Exit)$' { Write-Info 'Bye.'; return }
                default {
                    if ($c) { Write-Warn 'Unknown - choose 1, 2, 3, OC, 4, VC, 5, R, RC, 6, 0 (or G A P S I M T W H).' }
                }
            }
        }
        catch {
            Write-Fail ("Step error: " + $_.Exception.Message)
            if ($c -match '^(G|g|A|a|B|b|P|p|S|s|1|2|J|j)$') {
                Invoke-HubPathRecovery -Choice $c
            }
            Write-Note 'Menu stays open. Fix the issue and retry, or pick another key. Type 0 at Select to exit.'
            $pending = Read-HubContinue
        }
    }
}

# --- main ---
Ensure-HubPwshHost
if ($Help) {
    Show-MeritHubHelp -AgentLaw
    return
}
[void](Initialize-HubBackupRoot)
Sync-HubMeritEnvFromUser
Repair-HubProcessEnvironment
[void](Import-HubMeritResolve)
[void](Import-HubOssHelpers)
Start-HubTranscript
try {
    if ($Pristine) { Invoke-Mode -Mode Pristine; if ($ReturnToMenu) { Show-InteractiveMenu }; return }
    if ($Soft) { Invoke-Mode -Mode Soft; if ($ReturnToMenu) { Show-InteractiveMenu }; return }
    if ($BackupOnly -or $PrePristine) { Invoke-Mode -Mode PrePristine; if ($ReturnToMenu) { Show-InteractiveMenu }; return }
    if ($Surface) { Invoke-HubSurface; return }
    if ($VestigialScan) { Invoke-HubSprawlScan; return }
    if ($Prereqs) { Invoke-HubSetupLaptop; return }
    if ($InstallSkills) {
        [void](Invoke-InstallMeritSkills -Target $InstallSkills -ProjectPath $InstallSkillsPath)
        return
    }
    if ($OssPhase -or $InstallOss) { Invoke-HubInstallOss; return }
    if ($TryIt) { Invoke-HubTryIt; return }
    if ($Oc -or $NewOc) { Invoke-HubOc; if ($Script:HubStepFailed) { exit 1 }; return }
    if ($Vc) { Invoke-HubVc; return }
    if ($R) { Invoke-HubR; return }
    if ($Rc) { Invoke-HubRc; return }
    if ($JoinMerit) { Invoke-HubJoinMerit; return }
    if ($Jumpstart -eq 'Oss') { Invoke-HubInstallOss; return }
    if ($Jumpstart -eq 'Vault') { Invoke-JumpstartVault; return }

    $bound = $PSBoundParameters.Keys
    $hasAction = @('Pristine', 'Soft', 'BackupOnly', 'PrePristine', 'Prereqs', 'Jumpstart', 'InstallSkills', 'Help', 'OssPhase', 'InstallOss', 'TryIt', 'Oc', 'NewOc', 'Vc', 'R', 'Rc', 'JoinMerit', 'Surface', 'VestigialScan', 'SprawlScan') | Where-Object { $bound -contains $_ }
    if (-not $hasAction) {
        Show-InteractiveMenu
    }
}
finally {
    Complete-HubSession
}
