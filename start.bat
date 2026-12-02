@echo off
cd /d "%~dp0"
if not exist node_modules (
  echo Installing the packages - this is needed only once...
  call npm install
  if errorlevel 1 (
    echo Installation failed. Check that Node.js is installed from nodejs.org and try again.
    pause
    exit /b 1
  )
)
echo Starting Community Hunger Mapping System...
echo Open http://localhost:5000 in your browser. Press Ctrl+C here to stop.
start "" http://localhost:5000
call npm start
