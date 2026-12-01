# ============================================================
# push-to-github.ps1
# Pushes the portfolio to: https://github.com/mohammed-hayath/haytt.git
# Run from inside the portfolio folder.
# ============================================================

$ErrorActionPreference = "Stop"
$REPO_URL = "https://github.com/mohammed-hayath/haytt.git"
$BRANCH   = "main"

Write-Host ""
Write-Host "============================================" -ForegroundColor Cyan
Write-Host "  Mohammed Hayath Portfolio — GitHub Push  " -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""

# --- 1. Locate git ---
$gitExe = $null
$candidates = @(
    "C:\Program Files\Git\cmd\git.exe",
    "C:\Program Files\Git\bin\git.exe",
    "C:\Program Files (x86)\Git\cmd\git.exe",
    "$env:LOCALAPPDATA\Programs\Git\cmd\git.exe"
)
foreach ($c in $candidates) {
    if (Test-Path $c) { $gitExe = $c; break }
}
if (-not $gitExe) {
    # Try winget install
    Write-Host "Git not found. Installing via winget..." -ForegroundColor Yellow
    winget install --id Git.Git -e --source winget --accept-package-agreements --accept-source-agreements
    # Refresh PATH
    $env:PATH = [System.Environment]::GetEnvironmentVariable("PATH","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("PATH","User")
    $gitExe = "git"
}

Write-Host "Using git: $gitExe" -ForegroundColor Green
& $gitExe --version

# --- 2. Init repo if needed ---
if (-not (Test-Path ".git")) {
    Write-Host "`nInitialising git repository..." -ForegroundColor Yellow
    & $gitExe init
    & $gitExe checkout -b $BRANCH
} else {
    Write-Host "`nExisting git repository found." -ForegroundColor Green
}

# --- 3. Configure remote ---
$remotes = & $gitExe remote 2>$null
if ($remotes -contains "origin") {
    Write-Host "Updating remote origin to $REPO_URL" -ForegroundColor Yellow
    & $gitExe remote set-url origin $REPO_URL
} else {
    Write-Host "Adding remote origin: $REPO_URL" -ForegroundColor Yellow
    & $gitExe remote add origin $REPO_URL
}

# --- 4. Stage all files ---
Write-Host "`nStaging all files..." -ForegroundColor Yellow
& $gitExe add .
& $gitExe status

# --- 5. Commit ---
$timestamp = Get-Date -Format "yyyy-MM-dd HH:mm"
$commitMsg = "Portfolio update: editorial design, photo, footer — $timestamp"
Write-Host "`nCommitting: $commitMsg" -ForegroundColor Yellow
& $gitExe commit -m $commitMsg

# --- 6. Push ---
Write-Host "`nPushing to $REPO_URL ..." -ForegroundColor Yellow
& $gitExe branch -M $BRANCH
& $gitExe push -u origin $BRANCH --force

Write-Host ""
Write-Host "============================================" -ForegroundColor Green
Write-Host "  DONE! Portfolio pushed successfully.      " -ForegroundColor Green
Write-Host "  https://github.com/mohammed-hayath/haytt  " -ForegroundColor Green
Write-Host "============================================" -ForegroundColor Green
Write-Host ""
Write-Host "To enable GitHub Pages:" -ForegroundColor Cyan
Write-Host "  Repo Settings -> Pages -> Branch: main -> / (root) -> Save" -ForegroundColor Cyan
Write-Host "  Live URL: https://mohammed-hayath.github.io/haytt/" -ForegroundColor Cyan
