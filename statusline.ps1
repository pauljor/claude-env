# Claude Code statusline: two lines, no hardcoded values.
#   line 1: <email> | Dir | Effort | Style | Branch[*] [up/down counts]
#   line 2: Model | Context | 5h (resets ..) | Weekly (resets ..)
# Session data arrives as JSON on stdin; the email comes from Claude Code's own account record.
# Data values are green; Context turns red at/above $ContextHighPercent. Unavailable data prints "n/a".
$ErrorActionPreference = 'SilentlyContinue'
# Emit UTF-8 so the ahead/behind arrows survive (default console code page mangles them).
[Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false)
$inv = [System.Globalization.CultureInfo]::InvariantCulture
$ContextWarnPercent = 60
$ContextHighPercent = 80
# Plan expiry is not exposed by Claude Code; copy it from claude.ai > Settings > Billing and update on renewal.
$PlanExpires = [datetime]'2027-01-11'
$PlanWarnDays = 7

$esc   = [char]27
$Green = "$esc[32m"
$Red   = "$esc[31m"
$Yellow = "$esc[33m"
$Reset = "$esc[0m"

function Paint($text, $color = $Green) { "$color$text$Reset" }

function Format-Percent($value) {
    if ($null -eq $value -or "$value" -eq '') { return 'n/a' }
    return ([math]::Round([double]$value)).ToString($inv) + '%'
}

function Format-TimeLeft($epochSeconds) {
    if ($null -eq $epochSeconds -or "$epochSeconds" -eq '') { return $null }
    $left = [DateTimeOffset]::FromUnixTimeSeconds([long]$epochSeconds) - [DateTimeOffset]::UtcNow
    if ($left.TotalSeconds -le 0) { return 'now' }
    $d = $left.Days
    $h = $left.Hours
    $m = $left.Minutes
    if ($d -gt 0) { return "${d}d ${h}h ${m}m" }
    $h = [int][math]::Floor($left.TotalHours)
    if ($h -gt 0) { return "${h}h ${m}m" }
    return "${m}m"
}

function Get-AccountLabel {
    $file = Join-Path $env:USERPROFILE '.claude.json'
    if (Test-Path $file) {
        $raw = Get-Content $file -Raw
        $email = $null
        try { $email = ($raw | ConvertFrom-Json -ErrorAction Stop).oauthAccount.emailAddress } catch {}
        # Windows PowerShell 5.1 rejects .claude.json when "projects" holds two keys that differ only in
        # case (D:/x and d:/x), so fall back to reading the email straight from the oauthAccount block.
        if (-not $email -and $raw -match '"oauthAccount"\s*:\s*\{[^}]*?"emailAddress"\s*:\s*"([^"]+)"') { $email = $Matches[1] }
        if ($email) { return $email }
    }
    return 'Claude Code'
}

function Get-Branch($dirs) {
    if (-not (Get-Command git -ErrorAction SilentlyContinue)) { return 'n/a' }
    # Try each candidate dir (current_dir, project_dir, cwd) until one is inside a git repo.
    foreach ($d in $dirs) {
        if (-not $d -or -not (Test-Path -LiteralPath $d)) { continue }
        $branch = (git -C $d symbolic-ref --short -q HEAD 2>$null)
        if (-not $branch) {
            $sha = (git -C $d rev-parse --short HEAD 2>$null)
            if ($sha) { $branch = "detached@$("$sha".Trim())" }
        }
        if ($branch) {
            # '*' marks uncommitted changes (staged, unstaged or untracked).
            $dirty = (git -C $d status --porcelain 2>$null)
            $label = "$branch".Trim()
            if ($dirty) { $label += '*' }
            # Ahead/behind vs upstream: up-arrow = commits to push, down-arrow = commits to pull.
            $counts = (git -C $d rev-list --left-right --count '@{upstream}...HEAD' 2>$null)
            if ($counts) {
                $behind, $ahead = "$counts".Trim() -split '\s+'
                if ([int]$ahead -gt 0)  { $label += " $([char]0x2191)$ahead" }
                if ([int]$behind -gt 0) { $label += " $([char]0x2193)$behind" }
            }
            return $label
        }
    }
    return 'n/a'
}

# Spec progress: the checked-out branch feat/<TICKET>-<slug> maps to docs/specs/<TICKET>-<slug>/tasks.md in the repo;
# a task line is "- [x] 1.1 ..." (done) or "- [ ] 1.1 ..." (open). No matching spec folder: the line is left out.
function Get-SpecProgress($dirs) {
    if (-not (Get-Command git -ErrorAction SilentlyContinue)) { return $null }
    foreach ($d in $dirs) {
        if (-not $d -or -not (Test-Path -LiteralPath $d)) { continue }
        $branch = (git -C $d symbolic-ref --short -q HEAD 2>$null)
        $top = (git -C $d rev-parse --show-toplevel 2>$null)
        if (-not $branch -or -not $top) { continue }
        $specs = Join-Path "$top".Trim() 'docs/specs'
        if (-not (Test-Path -LiteralPath $specs)) { continue }
        $slug = "$branch".Trim() -replace '^[^/]+/', ''
        $dir = Join-Path $specs $slug
        if (-not (Test-Path -LiteralPath $dir) -and $slug -match '^([A-Za-z]+-\d+)') {
            $hit = Get-ChildItem -LiteralPath $specs -Directory | Where-Object { $_.Name -like "$($Matches[1])-*" } | Select-Object -First 1
            if ($hit) { $dir = $hit.FullName }
        }
        $tasks = Join-Path $dir 'tasks.md'
        if (-not (Test-Path -LiteralPath $tasks)) { continue }
        $lines = Get-Content -LiteralPath $tasks
        $done = @($lines | Where-Object { $_ -match '^\s*- \[[xX]\] \d' }).Count
        $open = @($lines | Where-Object { $_ -match '^\s*- \[ \] \d' }).Count
        $busy = @($lines | Where-Object { $_ -match '^\s*- \[~\] \d' }).Count
        $total = $done + $open + $busy
        if ($total -eq 0) { continue }
        $pct = [int][math]::Round(100 * $done / $total)
        $color = if ($done -eq $total) { $Green } elseif ($done -eq 0 -and $busy -eq 0) { $Yellow } else { $Green }
        return "Spec: $(Paint (Split-Path -Leaf $dir)) $(Paint "$done/$total ($pct%)$(if ($busy -gt 0) { " | $busy working" })" $color)"
    }
    return $null
}

# Planning progress: the spec-plan skill rewrites ~/.claude/spec-plan-progress.json at the start of each step
# ({"slug","step","total","label","dir","updated"} with updated in epoch seconds) and deletes it when it stops.
# The line shows only while the file is fresh (a crashed run goes quiet after 45 minutes) and belongs to this folder.
function Get-PlanProgress($dirs) {
    $file = Join-Path $HOME '.claude/spec-plan-progress.json'
    if (-not (Test-Path -LiteralPath $file)) { return $null }
    $p = $null
    try { $p = Get-Content -LiteralPath $file -Raw | ConvertFrom-Json } catch { return $null }
    if (-not $p -or -not $p.total -or [int]$p.total -le 0) { return $null }
    $age = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds() - [long]$p.updated
    if ($age -gt 2700 -or $age -lt -60) { return $null }
    $mine = $false
    foreach ($d in $dirs) {
        $a = ("$d" -replace '\\', '/').TrimEnd('/').ToLowerInvariant()
        $b = ("$($p.dir)" -replace '\\', '/').TrimEnd('/').ToLowerInvariant()
        if ($a -and $b -and ($a -eq $b -or $a.StartsWith("$b/") -or $b.StartsWith("$a/"))) { $mine = $true; break }
    }
    if (-not $mine) { return $null }
    $step = [math]::Min([int]$p.step, [int]$p.total)
    $pct = [int][math]::Round(100 * $step / [int]$p.total)
    return "Planning: $(Paint $p.slug) $(Paint "step $step/$($p.total) $($p.label) ($pct%)" $Yellow)"
}

$data = $null
try { $data = [Console]::In.ReadToEnd() | ConvertFrom-Json } catch {}

$model = if ($data.model.display_name) { $data.model.display_name } else { 'n/a' }
$effort = if ($data.effort.level) { $data.effort.level } else { 'n/a' }
$style  = if ($data.output_style.name) { $data.output_style.name } else { 'n/a' }

$ctxValue = $data.context_window.used_percentage
$ctxColor = $Green
if ($null -ne $ctxValue -and "$ctxValue" -ne '') {
    if ([double]$ctxValue -ge $ContextHighPercent) { $ctxColor = $Red }
    elseif ([double]$ctxValue -ge $ContextWarnPercent) { $ctxColor = $Yellow }
}

function Format-Limit($limit) {
    $text = Format-Percent $limit.used_percentage
    $resetIn = Format-TimeLeft $limit.resets_at
    if ($resetIn -and $text -ne 'n/a') { $text = "$text (resets $resetIn)" }
    return $text
}
$five   = Format-Limit $data.rate_limits.five_hour
$weekly = Format-Limit $data.rate_limits.seven_day

$dirs = @($data.workspace.current_dir, $data.cwd, $data.workspace.project_dir, (Get-Location).Path) | Where-Object { $_ } | Select-Object -Unique

$planDays = [int][math]::Floor(($PlanExpires.Date - (Get-Date).Date).TotalDays)
$planColor = if ($planDays -le 0) { $Red } elseif ($planDays -le $PlanWarnDays) { $Yellow } else { $Green }
$planText = if ($planDays -lt 0) { "expired $($PlanExpires.ToString('MMM d', $inv))" }
            elseif ($planDays -eq 0) { "expires today" }
            else { "${planDays}d left ($($PlanExpires.ToString('MMM d', $inv)))" }

$details = @(
    "Model: $(Paint $model)",
    "Context: $(Paint (Format-Percent $ctxValue) $ctxColor)",
    "5h: $(Paint $five)",
    "Weekly: $(Paint $weekly)",
    "Plan: $(Paint $planText $planColor)"
) -join ' | '
$dirName = if ($dirs) { Split-Path -Leaf ($dirs | Select-Object -First 1) } else { 'n/a' }
$specLine = Get-SpecProgress $dirs
$out = "$(Paint (Get-AccountLabel)) | Dir: $(Paint $dirName) | Effort: $(Paint $effort) | Style: $(Paint $style) | Branch: $(Paint (Get-Branch $dirs))`n$details"
$planLine = Get-PlanProgress $dirs
if ($planLine) { $out += "`n$planLine" }
if ($specLine) { $out += "`n$specLine" }
[Console]::Out.Write($out)
