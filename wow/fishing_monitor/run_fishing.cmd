@echo off
setlocal
where py >nul 2>&1
if not errorlevel 1 (
    py -3 "%~dp0run_fishing.py" %*
) else (
    python "%~dp0run_fishing.py" %*
)
exit /b %errorlevel%
