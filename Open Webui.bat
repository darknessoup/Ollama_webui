@echo off

:: Check if we can run inside admin
 NET SESSION >nul 2>&1
 if %ERRORLEVEL% NEQ 0 (
     echo Requesting Administrator Privileges...
     powershell -Command "Start-Process cmd -ArgumentList '/c \"%~f0\"' -Verb runAs"
     exit /b
 )
 
:: Check if ollama is installed by checking if the command is available
where ollama >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo Error: ollama command not found. Please ensure that ollama is installed.
    pause
    exit /b 1
)

:: Start Ollama in a separate CMD window with a user message
start "Ollama Server (Closing this will stop Ollama)" cmd /k ^
    "echo Ollama Server is running... & echo. & echo === WARNING: Closing this window will stop Ollama === & ollama serve >nul 2>&1"

localhost:8080 in a web browser
echo Opening localhost:8080 in your default web browser...
start "" http://localhost:8080

start "Running Open-webui. Close this window to end server" cmd /k ^ (
	set "venv_dir=%~dp0python_venv"
	python -m venv "%venv_dir%"
	call "%venv_dir%\Scripts\activate"
	call open-webui serve
)



