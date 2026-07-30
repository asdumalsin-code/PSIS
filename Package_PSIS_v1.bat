@echo off
setlocal EnableExtensions

set "PROJECT_DIR=%~dp0"
set "PROJECT_DIR=%PROJECT_DIR:~0,-1%"
set "PYTHON=%PROJECT_DIR%\.venv\Scripts\python.exe"
set "APP_NAME=PSIS_v1"
set "BUILD_ROOT=%PROJECT_DIR%\build_package"
set "PYI_BUILD=%BUILD_ROOT%\pyinstaller_build"
set "PYI_DIST=%BUILD_ROOT%\pyinstaller_dist"
set "OUTPUT_ROOT=%PROJECT_DIR%\Application and Updates\Application"
set "PACKAGE_DIR=%OUTPUT_ROOT%\%APP_NAME%"
set "ZIP_PATH=%OUTPUT_ROOT%\%APP_NAME%.zip"

echo.
echo Property and Supply Inventory System - Package Builder
echo Project: "%PROJECT_DIR%"
echo Output : "%PACKAGE_DIR%"
echo.

if not exist "%PYTHON%" (
    echo ERROR: Python virtual environment was not found:
    echo "%PYTHON%"
    echo.
    echo Please create/restore .venv first, then run this file again.
    pause
    exit /b 1
)

if not exist "%PROJECT_DIR%\src\main.py" (
    echo ERROR: src\main.py was not found. Run this BAT from the project root.
    pause
    exit /b 1
)

echo Checking PyInstaller...
"%PYTHON%" -m PyInstaller --version >nul 2>nul
if errorlevel 1 (
    echo PyInstaller is not installed. Installing it into .venv...
    "%PYTHON%" -m pip install pyinstaller
    if errorlevel 1 (
        echo ERROR: PyInstaller installation failed.
        pause
        exit /b 1
    )
)

echo.
echo Cleaning previous package output...
if exist "%BUILD_ROOT%" rmdir /s /q "%BUILD_ROOT%"
if exist "%PACKAGE_DIR%" rmdir /s /q "%PACKAGE_DIR%"
if exist "%ZIP_PATH%" del /q "%ZIP_PATH%"
if not exist "%OUTPUT_ROOT%" mkdir "%OUTPUT_ROOT%"

echo.
echo Building executable with PyInstaller...
"%PYTHON%" -m PyInstaller ^
    --noconfirm ^
    --clean ^
    --onedir ^
    --windowed ^
    --name "%APP_NAME%" ^
    --icon "%PROJECT_DIR%\Assets\app_icon.ico" ^
    --paths "%PROJECT_DIR%" ^
    --distpath "%PYI_DIST%" ^
    --workpath "%PYI_BUILD%" ^
    --specpath "%BUILD_ROOT%" ^
    "%PROJECT_DIR%\src\main.py"
if errorlevel 1 (
    echo ERROR: PyInstaller build failed.
    pause
    exit /b 1
)

echo.
echo Assembling application folder...
xcopy "%PYI_DIST%\%APP_NAME%" "%PACKAGE_DIR%\" /E /I /Y >nul
if errorlevel 1 (
    echo ERROR: Failed to copy PyInstaller output.
    pause
    exit /b 1
)

echo Copying templates...
xcopy "%PROJECT_DIR%\Templates" "%PACKAGE_DIR%\Templates\" /E /I /Y >nul
if errorlevel 1 (
    echo ERROR: Failed to copy Templates.
    pause
    exit /b 1
)

echo Copying assets...
if not exist "%PACKAGE_DIR%\Assets" mkdir "%PACKAGE_DIR%\Assets"
if exist "%PROJECT_DIR%\Assets\app_icon.ico" copy /Y "%PROJECT_DIR%\Assets\app_icon.ico" "%PACKAGE_DIR%\Assets\app_icon.ico" >nul
if exist "%PROJECT_DIR%\Assets\app_icon.png" copy /Y "%PROJECT_DIR%\Assets\app_icon.png" "%PACKAGE_DIR%\Assets\app_icon.png" >nul
if exist "%PACKAGE_DIR%\Assets\logo.png" del /q "%PACKAGE_DIR%\Assets\logo.png"

echo Creating clean database...
"%PYTHON%" "%PROJECT_DIR%\tools\create_clean_package_db.py" "%PACKAGE_DIR%"
if errorlevel 1 (
    echo ERROR: Failed to create clean package database.
    pause
    exit /b 1
)

echo Creating empty working folders...
if not exist "%PACKAGE_DIR%\Generated" mkdir "%PACKAGE_DIR%\Generated"
if not exist "%PACKAGE_DIR%\Logs" mkdir "%PACKAGE_DIR%\Logs"
if not exist "%PACKAGE_DIR%\Backups" mkdir "%PACKAGE_DIR%\Backups"

echo Writing package note...
(
    echo PSIS_v1
    echo.
    echo Run PSIS_v1.exe to start the system.
    echo Generated forms and reports are saved in the Generated folder.
    echo Database backups are saved in the Backups folder unless changed by the user.
    echo This package starts with a clean database and no uploaded agency logo.
) > "%PACKAGE_DIR%\README_PACKAGE.txt"

echo.
echo Creating ZIP download file...
powershell -NoProfile -ExecutionPolicy Bypass -Command "Compress-Archive -Path '%PACKAGE_DIR%' -DestinationPath '%ZIP_PATH%' -Force"
if errorlevel 1 (
    echo ERROR: ZIP compression failed.
    pause
    exit /b 1
)

echo.
echo Package complete.
echo Folder: "%PACKAGE_DIR%"
echo ZIP   : "%ZIP_PATH%"
echo.
pause
exit /b 0
