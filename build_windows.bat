@echo off
setlocal
echo =======================================================
echo           SoundMaster Windows Executable Builder
echo =======================================================

set "PYTHON_CMD="
py -3 --version >nul 2>&1
if not errorlevel 1 set "PYTHON_CMD=py -3"

if not defined PYTHON_CMD (
    python --version >nul 2>&1
    if not errorlevel 1 set "PYTHON_CMD=python"
)

if not defined PYTHON_CMD (
    echo [ERROR] Python 3 was not found. Install Python 3 and ensure the Python Launcher or Python is available.
    pause
    exit /b 1
)

echo [1/3] Checking requirements and PyInstaller...
%PYTHON_CMD% -m pip install -r requirements.txt pyinstaller
if errorlevel 1 (
    echo [ERROR] Failed to install Python requirements.
    pause
    exit /b 1
)

echo [2/3] Generating application icons (ICO and ICNS)...
%PYTHON_CMD% generate_icon.py
if errorlevel 1 (
    echo [ERROR] Failed to generate application icons.
    pause
    exit /b 1
)
%PYTHON_CMD% -c "from PIL import Image; img = Image.open('soundmaster.png'); img.save('soundmaster.icns', format='ICNS')"
if errorlevel 1 (
    echo [ERROR] Failed to convert the application icon.
    pause
    exit /b 1
)

echo [3/3] Building standalone single-file SoundMaster.exe...
%PYTHON_CMD% -m PyInstaller --noconfirm --clean --onefile --console --name "SoundMaster" --icon "soundmaster.ico" main.py

echo.
echo =======================================================
if exist "dist\SoundMaster.exe" (
    echo [SUCCESS] SoundMaster.exe has been created in the 'dist' folder!
    echo To use it, simply copy 'dist\SoundMaster.exe' and 'config.json' into any folder.
) else (
    echo [ERROR] Build failed. Please check the logs above.
)
echo =======================================================
pause
