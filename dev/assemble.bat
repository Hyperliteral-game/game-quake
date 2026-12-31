@echo off
setlocal
cls

pushd "%~dp0code"
call build.bat
if errorlevel 1 (
    popd
    echo Assemble failed during code build.
    exit /b 1
)
popd

pushd "%~dp0models"
call export_models.bat
if errorlevel 1 (
    popd
    echo Assemble failed during model export.
    exit /b 1
)
popd

echo Assembled Game
exit /b 0