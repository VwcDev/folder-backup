@echo off
setlocal EnableExtensions

:: folder-backup.cmd <source> <destination> [mirror]
::
:: Copies <source> into <destination>\<folder name>, only what
:: changed since last time (robocopy). Safe to run every day.
::
::   folder-backup "C:\Users\me\Documents" "E:\Backup"
::   folder-backup "D:\Projects" "\\nas\backup" mirror
::
:: "mirror" also deletes files from the backup that you deleted
:: from the source - leave it off if you want a pure archive.

set "SRC=%~1"
set "DST=%~2"
if "%SRC%"=="" goto usage
if "%DST%"=="" goto usage
if not exist "%SRC%\" (
    echo source "%SRC%" not found
    exit /b 1
)

for %%f in ("%SRC%") do set "NAME=%%~nxf"
if "%NAME%"=="" set "NAME=drive_%SRC:~0,1%"
set "TARGET=%DST%\%NAME%"

set "MODE=/E"
if /i "%~3"=="mirror" set "MODE=/MIR"

if not exist "%DST%\_logs" mkdir "%DST%\_logs" 2>nul
for /f %%t in ('powershell -NoProfile -Command "Get-Date -Format yyyy-MM-dd_HH-mm"') do set "T=%%t"
set "LOG=%DST%\_logs\%NAME%_%T%.log"

echo backing up "%SRC%"
echo         to "%TARGET%"   ^(%MODE%^)
robocopy "%SRC%" "%TARGET%" %MODE% /Z /R:2 /W:5 /MT:16 /XJ /FFT /NP /NDL ^
    /XD "node_modules" ".git\objects" "$RECYCLE.BIN" "System Volume Information" ^
    /XF "Thumbs.db" "desktop.ini" "*.tmp" ^
    /LOG:"%LOG%" /TEE >nul
set "rc=%errorlevel%"

:: robocopy: 0-7 = ok, 8+ = something failed
if %rc% geq 8 (
    echo FAILED ^(robocopy %rc%^) - see %LOG%
    exit /b 1
)
for /f "tokens=3,4" %%a in ('findstr /r /c:"^ *Files : *[0-9]" "%LOG%"') do echo done - %%b of %%a files copied
echo log: %LOG%
exit /b 0

:usage
echo usage: %~n0 ^<source^> ^<destination^> [mirror]
exit /b 1
