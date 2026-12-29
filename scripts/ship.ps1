<#
.SYNOPSIS
    Commit the staged changes, open a pull request, wait for CI and merge it.

.EXAMPLE
    .\scripts\ship.ps1 -Message "feat: add OpenSky client"

.EXAMPLE
    .\scripts\ship.ps1 -Message "fix: handle empty feed" -Body "Why this change is needed." -NoMerge
#>
param(
    [Parameter(Mandatory = $true)]
    [string]$Message,

    [string]$Body = "Shipped with scripts/ship.ps1.",

    [switch]$NoMerge
)

function Stop-Ship {
    param([string]$Reason)
    Write-Host "Stopped: $Reason" -ForegroundColor Red
    exit 1
}

function Invoke-Step {
    param([string]$Name, [scriptblock]$Command, [string]$Hint = "")
    Write-Host ""
    Write-Host "==> $Name" -ForegroundColor Cyan
    & $Command
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Stopped: '$Name' failed (exit code $LASTEXITCODE)." -ForegroundColor Red
        if ($Hint) { Write-Host "Hint: $Hint" -ForegroundColor Yellow }
        exit $LASTEXITCODE
    }
}

# 1. Safety checks before anything changes
$branch = git branch --show-current
if ($branch -eq "main") {
    Stop-Ship "you are on main. Create a branch first: git switch -c <type>/<description>"
}

$staged = @(git diff --cached --name-only)
if ($staged.Count -eq 0) {
    Stop-Ship "nothing is staged. Stage your files first: git add <files>"
}

Write-Host "Branch: $branch"
Write-Host "Staged files:"
$staged | ForEach-Object { Write-Host "  $_" }

# 2. Checks
Invoke-Step "Run tests" { uv run pytest -q } `
    -Hint "Fix the failing tests, git add the files, then run ship again."
Invoke-Step "Run pre-commit hooks on the staged files" { uv run pre-commit run } `
    -Hint "If a hook changed files, review them with 'git diff', git add them, then run ship again."

# 3. Commit and push
Invoke-Step "Commit" { git commit -m $Message }
Invoke-Step "Push" { git push -u origin HEAD }

# 4. Pull request (reuse it if one already exists for this branch)
gh pr view --json number *> $null
if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "==> Pull request already exists, reusing it" -ForegroundColor Cyan
} else {
    Invoke-Step "Open pull request" { gh pr create --title $Message --body $Body }
}

# 5. CI and merge
Write-Host ""
Write-Host "==> Waiting a moment for CI to start" -ForegroundColor Cyan
Start-Sleep -Seconds 10
Invoke-Step "Wait for CI" { gh pr checks --watch --fail-fast } `
    -Hint "See why with: gh run view --log-failed"

if ($NoMerge) {
    Write-Host ""
    Write-Host "CI is green. Not merging, because -NoMerge was given." -ForegroundColor Green
    exit 0
}

Invoke-Step "Merge" { gh pr merge --squash --delete-branch }
Invoke-Step "Update main" { git pull }

Write-Host ""
Write-Host "Done: '$Message' is on main." -ForegroundColor Green
