# Deploy MyBuddy LeafLock to GitHub + Render
# Run from PowerShell: .\deploy.ps1

$ErrorActionPreference = "Stop"
$ProjectDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$git = Join-Path $ProjectDir "tools\MinGit\cmd\git.exe"
$gh = Join-Path $ProjectDir "tools\gh\gh.exe"

if (-not (Test-Path $git)) { throw "Git not found at $git" }
if (-not (Test-Path $gh)) { throw "GitHub CLI not found at $gh" }

Set-Location $ProjectDir

Write-Host "Checking GitHub authentication..."
& $gh auth status
if ($LASTEXITCODE -ne 0) {
    Write-Host "Not logged in. Starting GitHub device login..."
    & $gh auth login --hostname github.com --git-protocol https --web
}

$repoName = "mybuddy-leaflock"
Write-Host "Creating GitHub repo: $repoName"
$existing = & $gh repo view $repoName --json name -q .name 2>$null
if ($LASTEXITCODE -ne 0) {
    & $gh repo create $repoName --public --source . --remote origin --description "MyBuddy powered by LeafLock - Australian pharmacy finder"
} else {
    Write-Host "Repo already exists, adding remote if needed..."
    $remotes = & $git remote
    if ($remotes -notcontains "origin") {
        $user = & $gh api user -q .login
        & $git remote add origin "https://github.com/$user/$repoName.git"
    }
}

& $git branch -M main
& $git push -u origin main --force

$remoteUrl = & $git remote get-url origin
Write-Host ""
Write-Host "GitHub repo pushed: $remoteUrl"
Write-Host ""
Write-Host "Next: deploy on Render"
Write-Host "1. Open https://dashboard.render.com/select-repo?type=static"
Write-Host "2. Connect your GitHub account if prompted"
Write-Host "3. Select repo: $repoName"
Write-Host "4. Render will read render.yaml automatically"
Write-Host "5. Click Deploy"
Write-Host ""
Write-Host "Or use Render Blueprint:"
$user = & $gh api user -q .login
Write-Host "https://dashboard.render.com/blueprint/new?repo=https://github.com/$user/$repoName"