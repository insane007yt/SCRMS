Param(
    [switch]$Clean,
    [int]$Port = 8082
)

Write-Host "run-dev: starting (port=$Port)" -ForegroundColor Cyan

# Kill any process listening on the port (Windows)
try {
    $pids = netstat -ano | findstr ":$Port" | ForEach-Object { $_ -replace '\s+', ' ' } | ForEach-Object { ($_ -split ' ')[4] } | Select-Object -Unique
    foreach ($pid in $pids) {
        if ($pid -and $pid -ne '') {
            Write-Host "Killing PID $pid" -ForegroundColor Yellow
            taskkill /F /PID $pid | Out-Null
        }
    }
} catch {
    Write-Host "No existing process detected for port $Port" -ForegroundColor Green
}

if ($Clean) {
    Write-Host "Removing target directory..." -ForegroundColor Yellow
    if (Test-Path -LiteralPath 'target') {
        # Retry deletion a few times in case of transient locks
        $tries = 0
        while ((Test-Path -LiteralPath 'target') -and ($tries -lt 3)) {
            try {
                Remove-Item -Recurse -Force -LiteralPath 'target'
            } catch {
                Start-Sleep -Seconds 1
                $tries++
            }
        }
        # If still locked, stop lingering Java processes that may hold jar locks
        if (Test-Path -LiteralPath 'target') {
            Write-Host "Releasing locks by stopping lingering Java processes..." -ForegroundColor Yellow
            Get-Process java -ErrorAction SilentlyContinue | Stop-Process -Force
            Start-Sleep -Seconds 1
            if (Test-Path -LiteralPath 'target') { Remove-Item -Recurse -Force -LiteralPath 'target' }
        }
        # If still present, clear attributes and use cmd rmdir fallback
        if (Test-Path -LiteralPath 'target') {
            Write-Host "Clearing attributes and using rmdir fallback..." -ForegroundColor Yellow
            try { attrib -r -s -h -a /s /d "target\*" 2>$null } catch {}
            try { & cmd /c rmdir /S /Q "target" } catch {}
        }
        # Final check: abort if target still exists
        if (Test-Path -LiteralPath 'target') {
            Write-Host "Failed to remove 'target' after multiple attempts. Aborting build to avoid Maven errors." -ForegroundColor Red
            exit 1
        }
    }
}

Write-Host "Building and starting app (this may take a moment)..." -ForegroundColor Cyan
& mvn -DskipTests clean package cargo:run
