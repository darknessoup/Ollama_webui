@echo off
setlocal enabledelayedexpansion

for /f "delims=#" %%A in ('"prompt #$E# & for %%A in (1) do rem"') do set "ESC=%%A"

powershell -NoProfile -Command "New-ItemProperty -Path 'HKCU:\Console' -Name VirtualTerminalLevel -Value 1 -Force | Out-Null" 2>nul

echo Choose an installation option:
echo !ESC![93m[1] Full Installation^(Ollama + Open WebUI^)!ESC![0m
echo !ESC![93m[2] Reinstall Open WebUI Only!ESC![0m
set /p installChoice="!ESC![96mEnter your choice ^(1 or 2^): !ESC![0m"

if "%installChoice%"=="2" (
    goto :InstallOpenWebUI
)

echo !ESC![91mWARNING: This installation requires at least 5GB of free space.!ESC![0m
set /p userChoice="!ESC![96mDo you wish to continue? ^(Y/N^): !ESC![0m"
if /i "%userChoice%" NEQ "y" (
    echo !ESC![91mExiting installation.!ESC![0m
    exit /b 0
)

echo !ESC![93mChecking Python version...!ESC![0m
python --version 2>nul | findstr "3\.11" >nul
if %ERRORLEVEL% NEQ 0 (
    echo !ESC![91mPython 3.11 or newer is not installed.!ESC![0m
    set /p userChoice="!ESC![96mWould you like to install Python? ^(Y/N^): !ESC![0m"
    if /i "%userChoice%" NEQ "Y" (
        echo !ESC![93mSkipping installation.!ESC![0m
        goto :CheckOllama
    )
    goto :InstallPython
)

echo !ESC![92mPython 3.11 or newer is already installed.!ESC![0m
goto :CheckOllama

:InstallPython
echo !ESC![92mDownloading Python 3.11.5...!ESC![0m
set "python_installer=https://www.python.org/ftp/python/3.11.5/python-3.11.5-amd64.exe"
set "python_installer_path=%TEMP%\python_installer.exe"
powershell -Command "Invoke-WebRequest -Uri %python_installer% -OutFile %python_installer_path%"
start /wait %python_installer_path% /quiet InstallAllUsers=1 PrependPath=1
python --version
if %ERRORLEVEL% NEQ 0 (
    echo !ESC![91mPython installation failed.!ESC![0m
    exit /b 1
)
echo !ESC![93mCreating virtual environment...!ESC![0m
set "venv_dir=%~dp0python_venv"
python -m venv "%venv_dir%"
goto :CheckOllama

:CheckOllama
echo !ESC![93mChecking if Ollama is installed...!ESC![0m
where ollama >nul 2>nul
if %ERRORLEVEL% EQU 0 (
    echo !ESC![92mOllama is already installed. Skipping download...!ESC![0m
    goto :InstallOpenWebUI
)

echo !ESC![91mOllama is not installed. Proceeding...!ESC![0m
set "script_dir=%~dp0"
if not "%script_dir:~-1%"=="\" set "script_dir=%script_dir%\"
set "ollama_installer_path=%script_dir%OllamaSetup.exe"
set "ollama_installer=https://ollama.com/download/OllamaSetup.exe"
powershell -Command "Invoke-WebRequest -Uri %ollama_installer% -OutFile %ollama_installer_path%"
if exist "%ollama_installer_path%" (
    echo !ESC![92mOllama installer downloaded successfully!ESC![0m
    echo !ESC![93mWait while installer launches...!ESC![0m
    start /wait %ollama_installer_path%
) else (
    echo !ESC![91mError: Ollama installer download failed.!ESC![0m
    exit /b 1
)
echo !ESC![93mPulling Llama 3.2 model...!ESC![0m
ollama pull llama3.2

:InstallOpenWebUI
echo !ESC![93mChecking if Open WebUI is already installed...!ESC![0m
set "venv_dir=%~dp0python_venv"

if not exist "%venv_dir%\Scripts" (
    echo !ESC![93mCreating virtual environment...!ESC![0m
    python -m venv "%venv_dir%"
    if %ERRORLEVEL% NEQ 0 (
        echo !ESC![91mError: Failed to create virtual environment.!ESC![0m
        pause
        exit /b 1
    )
)

call "%venv_dir%\Scripts\activate.bat"
if %ERRORLEVEL% NEQ 0 (
    echo !ESC![91mError: Failed to activate virtual environment.!ESC![0m
    pause
    exit /b 1
)

pip show open-webui >nul 2>&1
if %ERRORLEVEL% == 0 (
    echo !ESC![92mOpen WebUI is already installed.!ESC![0m
    call "%venv_dir%\Scripts\deactivate.bat"
    set "removeWebUI="
    set /p removeWebUI="!ESC![96mDo you want to re-install? ^(y/n^): !ESC![0m"
    if /i "!removeWebUI!"=="y" (
        set "removeConfirm="
        set /p removeConfirm="!ESC![91mAre you really sure? ^(y/n^): !ESC![0m"
        if /i "!removeConfirm!"=="y" (
            call "%venv_dir%\Scripts\activate.bat"
            pip uninstall -y open-webui
            pip install open-webui
            echo !ESC![92mOpen WebUI has been reinstalled.!ESC![0m
        ) else (
            echo !ESC![93mReinstallation cancelled.!ESC![0m
        )
    ) else (
        echo !ESC![93mKeeping existing installation.!ESC![0m
    )
) else (
    echo !ESC![91mOpen WebUI is not installed. Installing...!ESC![0m
    pip install open-webui
    echo !ESC![92mInstallation complete!!ESC![0m
)

call "%venv_dir%\Scripts\deactivate.bat" 2>nul

set /p runWebServe="!ESC![96mRun Open WebUI now? ^(y/n^): !ESC![0m"
if /i "%runWebServe%"=="y" (
    call "%~dp0Open Webui.bat"
) else (
    echo !ESC![93mYou can run it later with: Open Webui.bat!ESC![0m
    pause
)