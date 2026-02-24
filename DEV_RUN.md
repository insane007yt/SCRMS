Developer run helper
====================

This project includes a PowerShell helper to simplify local development startup on Windows.

scripts/run-dev.ps1
- Usage:
  - From project root in PowerShell run:
    .\scripts\run-dev.ps1
  - To force a clean build and remove the `target` folder:
    .\scripts\run-dev.ps1 -Clean
  - To use a different port (default 8082):
    .\scripts\run-dev.ps1 -Port 8090

What it does:
- Tries to detect and kill any process listening on the chosen port.
- Optionally removes `target` when `-Clean` is passed.
- Runs `mvn -DskipTests clean package cargo:run` to build and start the app.

Troubleshooting:
- If the script cannot start the app, run the script without `-Clean` first to preserve previous artifacts.
- Check the Maven output for stack traces. If the failure looks like a port binding issue, run `netstat -ano | findstr :<port>` and kill the PID manually.
- On Windows, ensure you run PowerShell as Administrator if permission errors occur during `taskkill`.
