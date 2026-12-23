@echo off
cd /d "%~dp0"
node -e "fetch('http://127.0.0.1:47831/').then(r=>process.exit(r.ok?0:1)).catch(()=>process.exit(1))"
if not errorlevel 1 (
  start "" http://127.0.0.1:47831/
  exit /b
)
node server.mjs open
if errorlevel 1 pause
