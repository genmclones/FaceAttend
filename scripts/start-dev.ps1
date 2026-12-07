# Start all local development services for FaceAttend Pro on Windows
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot

Write-Host "=== FaceAttend Pro Local Dev Launcher ===" -ForegroundColor Cyan

# Ensure Go and MariaDB are on PATH if installed in LocalAppData\Programs
foreach ($p in @("$env:LOCALAPPDATA\Programs\go\bin", "$env:LOCALAPPDATA\Programs\mariadb\bin")) {
    if ((Test-Path $p) -and ($env:PATH -notlike "*$p*")) {
        $env:PATH = "$p;$env:PATH"
    }
}

# 1. Start MariaDB/MySQL if port 3306 is not listening
$port3306 = Get-NetTCPConnection -LocalPort 3306 -State Listen -ErrorAction SilentlyContinue
if (-not $port3306) {
    $mysqld = Get-Command mysqld -ErrorAction SilentlyContinue
    if ($mysqld) {
        $dataDir = "$env:LOCALAPPDATA\Programs\mariadb\data"
        Write-Host "[1/4] Starting MariaDB on port 3306..." -ForegroundColor Yellow
        Start-Process -FilePath $mysqld.Source -ArgumentList "--datadir=`"$dataDir`" --port=3306" -WindowStyle Minimized
        Start-Sleep -Seconds 3
    } else {
        Write-Warning "MySQL/MariaDB is not running on port 3306. Please start your MySQL server first."
    }
} else {
    Write-Host "[1/4] MySQL/MariaDB already listening on port 3306." -ForegroundColor Green
}

# 2. Start Python Face Inference Microservice (port 8001)
Write-Host "[2/4] Starting Face Inference Service on http://127.0.0.1:8001 ..." -ForegroundColor Yellow
Start-Process -FilePath "$root\face-service\.venv\Scripts\python.exe" `
    -ArgumentList "-m uvicorn app.main:app --host 127.0.0.1 --port 8001" `
    -WorkingDirectory "$root\face-service" `
    -WindowStyle Minimized

# 3. Start Golang Backend (port 8080)
Write-Host "[3/4] Starting Go Backend on http://127.0.0.1:8080 ..." -ForegroundColor Yellow
Start-Process -FilePath "powershell.exe" `
    -ArgumentList "-NoExit -Command `"cd '$root\backend'; go run -buildvcs=false ./cmd/server`"" `
    -WindowStyle Minimized

# 4. Start Vue 3 Frontend (port 5173)
Write-Host "[4/4] Starting Vue 3 Frontend on http://localhost:5173 ..." -ForegroundColor Yellow
Start-Process -FilePath "powershell.exe" `
    -ArgumentList "-NoExit -Command `"cd '$root\frontend'; npm run dev`""

Write-Host ""
Write-Host "All services launched! Open http://localhost:5173 in your browser." -ForegroundColor Green
Write-Host "Default Admin Login: admin / admin123" -ForegroundColor Cyan
