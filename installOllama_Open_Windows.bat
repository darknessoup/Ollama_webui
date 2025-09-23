@echo off
:: Enable ANSI support for colors in Windows 10+ (for CMD)
echo Choose an installation option:
echo [93m[1] Full Installation (Ollama + Open WebUI)[0m
echo [93m[2] Reinstall Open WebUI Only[0m
set /p installChoice="[96mEnter your choice (1 or 2): [0m"

if "%installChoice%"=="2" goto InstallOpenWebUI

:: Step 2: Inform about space requirements
echo [91mWARNING: This installation requires at least 5GB of free space.[0m
set /p userChoice="[96mDo you wish to continue with the installation of Ollama and Open WebUI? (Y/N): [0m"
if /i "%userChoice%" NEQ "y" (
    echo [91mExiting installation.[0m
    exit /b 0
)

:: Step 2: Check if Python 3.11 or newer is installed
echo [93mChecking Python version...[0m
python --version 2>nul | findstr /r "11" >nul
if %ERRORLEVEL% NEQ 0 (
    echo [91mPython 3.11 or newer is not installed.[0m
    set /p userChoice="[96mWould you like to install Python 3.11.5 in a virtual environment? (Y/N): [0m"
    if /i "%userChoice%" NEQ "Y" (
        echo [93mSkipping installation.[0m
        goto CheckOllama
    )
    goto InstallPython
)

:: If Python 3.11 or newer is found, skip the installation
echo [92mPython 3.11 or newer is already installed.[0m
goto CheckOllama

:InstallPython
:: Step 3: Install Python 3.11.5 in a Virtual Environment
echo [92mDownloading Python 3.11.5 for virtual environment use... This will take several minutes...[0m

:: Download Python 3.11.5 installer
set "python_installer=https://www.python.org/ftp/python/3.11.5/python-3.11.5-amd64.exe"
set "python_installer_path=%TEMP%\python_installer.exe"

:: Download Python installer
powershell -Command "Invoke-WebRequest -Uri %python_installer% -OutFile %python_installer_path%"

:: Run Python installer to install Python to the user directory
start /wait %python_installer_path% /quiet InstallAllUsers=1 PrependPath=1

:: Verify installation of Python 3.11.5
python --version
if %ERRORLEVEL% NEQ 0 (
    echo [91mPython installation failed.[0m
    exit /b 1
)

:: Step 4: Create a virtual environment for Python 3.11 in the current directory
echo [93mCreating virtual environment for Python 3.11 in the current directory...[0m
set "venv_dir=%~dp0python_venv"
python -m venv "%venv_dir%"

:: After the virtual environment is set up, proceed with the rest of the installation
goto CheckOllama

:CheckOllama
:: Step 4: Check if Ollama is already installed
echo [93mChecking if Ollama is installed...[0m
where ollama >nul 2>nul
if %ERRORLEVEL% EQU 0 (
    echo [92mOllama is already installed. Skipping download...[0m
) else (
    echo [91mOllama is not installed. Proceeding with installation...[0m
    goto InstallOllama
)

:: Skip downloading Ollama if already installed
::goto CreateShortcut
goto InstallOpenWebUI

:InstallOllama
:: Step 5: Get the script's current directory
set "script_dir=%~dp0"

:: Ensure the directory path ends with a backslash
if not "%script_dir:~-1%" == "\" set "script_dir=%script_dir%\"


:: Set the file name for the Ollama installer
set "ollama_installer_path=%script_dir%OllamaSetup.exe"

:: Download Ollama installer
set "ollama_installer=https://ollama.com/download/OllamaSetup.exe"
powershell -Command "Invoke-WebRequest -Uri %ollama_installer% -OutFile %ollama_installer_path%"

:: Check if the download was successful
if exist "%ollama_installer_path%" (
    echo [92mOllama installer downloaded successfully to %ollama_installer_path%[0m
    echo [93mWait while installer launches...[0m
) else (
    echo [91mError: Ollama installer download failed.[0m
    exit /b 1
)

:: Run Ollama installer and wait for completion
start /wait %ollama_installer_path%

:: Step 7: Pull the Llama 3.2 model
echo [93mPulling Llama 3.2 model...[0m
ollama pull llama3.2

:CreateShortcut
:: Creating Shortcut with Ollama Icon
echo [93mRunning script from: %~dp0[0m

:: Define correct paths
::set "TargetPath=%~dp0Open Webui.bat"
::set "ShortcutPath=%~dp0Open Local Webui - Shortcut.lnk"
::set "IconPath=%~dp0OllamaSetup.exe"
::
:::: Create shortcut with custom icon using PowerShell
::powershell -NoProfile -ExecutionPolicy Bypass -Command ^
::    "$Target = '%TargetPath%';" ^
::    "$Shortcut = '%ShortcutPath%';" ^
::    "$Icon = '%IconPath%';" ^
::    "$WScriptShell = New-Object -ComObject WScript.Shell;" ^
::    "$ShortcutObject = $WScriptShell.CreateShortcut($Shortcut);" ^
::    "$ShortcutObject.TargetPath = $Target;" ^
::    "$ShortcutObject.IconLocation = $Icon;" ^
::    "$ShortcutObject.Save();"

:: Verify shortcut creation
::if exist "%ShortcutPath%" (
::    echo [92m[SUCCESS] Shortcut created: %ShortcutPath%[0m
::) else (
::    echo [91m[ERROR] Shortcut was NOT created. Check for issues above.[0m
::)

:InstallOpenWebUI
echo [93mChecking if Open WebUI is already installed...[0m
:: Check if open-webui is installed using pip

set "venv_dir=%~dp0python_venv"
call "%venv_dir%\Scripts\activate"
pip show open-webui >nul 2>&1
if %errorlevel% == 0 (
	echo [92mOpen WebUI is already installed.[0m
	call "deactivate"
	set /p removeWebUI="[96mDo you want to re-install Open WebUI (This will wipe all user data)? (y/n):[0m"
	if /i "%removeWebUI%"=="y" (
		set /p removeConfirm="[91mAre you really sure? This will take time... (y/n): [0m"
		if /i "%removeConfirm%"=="y" (
			call "%venv_dir%\Scripts\activate"
			pip uninstall -y open-webui
			pip install open-webui
			echo [92mOpen WebUI has been reinstalled.[0m
		) else (
			echo [93mReinstallation cancelled.[0m
		)
	) else (
		echo [93mKeeping existing installation.[0m
	)
) else (
	echo [91mOpen WebUI is not installed. Installing now...[0m
	pip install open-webui
	echo [92mInstallation complete![0m
)



:: Ask the user if they want to run Open WebUI
set /p runWebServe="[96mDo you want to run the Open WebUI server now? (y/n): [0m"
if /i "%runWebServe%" NEQ "y" (
    echo [93mYou can run Open WebUI later by executing Open Webui.bat[0m
    echo [96mOr you can use the Open Local Webui - Shortcut[0m
    pause
    exit /b 0
)

call "%~dp0Open Webui.bat"
