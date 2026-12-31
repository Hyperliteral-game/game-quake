setlocal
cd /d "%~dp0"

set "FTEQCC=fteqcc64.exe"
if exist "%~dp0%FTEQCC%" set "FTEQCC=%~dp0%FTEQCC%"

for %%I in ("%~dp0..\..\id1") do set "OUT_DIR=%%~fI"

echo Building server (progs.dat)...
"%FTEQCC%" -srcfile progs.src
if errorlevel 1 goto :fail

echo Building client (csprogs.dat)...
"%FTEQCC%" -DCSQC -srcfile csprogs.src
if errorlevel 1 goto :fail

if not exist "%OUT_DIR%" mkdir "%OUT_DIR%"
if errorlevel 1 goto :fail

echo Copying progs.dat and csprogs.dat to "%OUT_DIR%"...
copy /y "progs.dat" "%OUT_DIR%\"
if errorlevel 1 goto :fail

copy /y "csprogs.dat" "%OUT_DIR%\"
if errorlevel 1 goto :fail