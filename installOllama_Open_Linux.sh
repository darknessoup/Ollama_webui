#!/bin/bash

# Color output disabled for compatibility # No Color

echo "Choose an installation option:"
echo "[1] Full Installation (Ollama + Open WebUI)"
echo "[2] Reinstall Open WebUI Only"
read -p "Enter your choice (1 or 2): " installChoice

if [ "$installChoice" = "2" ]; then
    goto_InstallOpenWebUI=true
else
    goto_InstallOpenWebUI=false
fi

if [ "$goto_InstallOpenWebUI" = "true" ]; then
    goto_InstallOpenWebUI=false
else
    # Step 2: Inform about space requirements
    echo "WARNING: This installation requires at least 5GB of free space."
    read -p "Do you wish to continue with the installation of Ollama and Open WebUI? (Y/N): " userChoice
    if [[ ! "$userChoice" =~ ^[Yy]$ ]]; then
        echo "Exiting installation."
        exit 0
    fi

    # Step 2: Check if Python 3.11 or newer is installed
    echo "Checking Python version..."
    if ! python3 --version 2>/dev/null | grep -qE "3\.1[1-9]|3\.[2-9]"; then
        echo "Python 3.11 or newer is not installed."
        read -p "Would you like to install Python 3.11 from your package manager? (Y/N): " userChoice
        if [[ ! "$userChoice" =~ ^[Yy]$ ]]; then
            echo "Skipping Python installation."
            goto_InstallOpenWebUI=false
        else
            goto_InstallOpenWebUI=false
            goto_InstallPython=true
        fi
    else
        # If Python 3.11 or newer is found, skip the installation
        echo "Python 3.11 or newer is already installed."
        goto_InstallOpenWebUI=false
    fi
fi

# Install Python if needed
if [ "${goto_InstallPython}" = "true" ]; then
    echo "Installing Python 3.11 from package manager..."
    
    # Detect Linux distribution and install Python accordingly
    if command -v apt-get &> /dev/null; then
        sudo apt-get update
        sudo apt-get install -y python3.11 python3.11-venv python3-pip
    elif command -v yum &> /dev/null; then
        sudo yum install -y python3.11 python3-pip
    elif command -v dnf &> /dev/null; then
        sudo dnf install -y python3.11 python3-pip
    elif command -v pacman &> /dev/null; then
        sudo pacman -S python
    elif command -v zypper &> /dev/null; then
        sudo zypper install python311
    else
        echo "Could not detect package manager. Please install Python 3.11 manually."
        exit 1
    fi
    
    # Verify installation of Python 3.11+
    if ! python3 --version; then
        echo "Python installation failed."
        exit 1
    fi
    
    # Step 4: Create a virtual environment for Python 3.11 in the current directory
    echo "Creating virtual environment for Python 3.11 in the current directory..."
    script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    venv_dir="$script_dir/python_venv"
    python3 -m venv "$venv_dir"
fi

# Check Ollama
echo "Checking if Ollama is installed..."
if command -v ollama &> /dev/null; then
    echo "Ollama is already installed. Skipping download..."
else
    echo "Ollama is not installed. Proceeding with installation..."
    
    # Step 5: Install Ollama
    echo "Installing Ollama..."
    
    # Download and install Ollama
    if command -v curl &> /dev/null; then
        curl -fsSL https://ollama.ai/install.sh | sh
    elif command -v wget &> /dev/null; then
        wget -qO- https://ollama.ai/install.sh | sh
    else
        echo "Neither curl nor wget is available. Please install Ollama manually from https://ollama.ai"
        exit 1
    fi
    
    # Verify Ollama installation
    if ! command -v ollama &> /dev/null; then
        echo "Error: Ollama installation failed."
        exit 1
    fi
    
    # Step 7: Pull the Llama 3.2 model
    echo "Pulling Llama 3.2 model..."
    ollama pull llama3.2
fi

# Install Open WebUI
echo "Checking if Open WebUI is already installed..."
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
venv_dir="$script_dir/python_venv"

# Create virtual environment if it doesn't exist
if [ ! -d "$venv_dir" ]; then
    echo "Creating virtual environment..."
    python3 -m venv "$venv_dir"
fi

# Activate virtual environment and check for open-webui
source "$venv_dir/bin/activate"

if pip show open-webui &>/dev/null; then
    echo "Open WebUI is already installed."
    read -p "Do you want to re-install Open WebUI (This will wipe all user data)? (y/n): " removeWebUI
    if [[ "$removeWebUI" =~ ^[Yy]$ ]]; then
        read -p "Are you really sure? This will take time... (y/n): " removeConfirm
        if [[ "$removeConfirm" =~ ^[Yy]$ ]]; then
            pip uninstall -y open-webui
            pip install open-webui
            echo "Open WebUI has been reinstalled."
        else
            echo "Reinstallation cancelled."
        fi
    else
        echo "Keeping existing installation."
    fi
else
    echo "Open WebUI is not installed. Installing now..."
    pip install open-webui
    echo "Installation complete!"
fi

# Ask the user if they want to run Open WebUI
read -p "Do you want to run the Open WebUI server now? (y/n): " runWebServe
if [[ ! "$runWebServe" =~ ^[Yy]$ ]]; then
    echo "You can run Open WebUI later by executing Open_Webui.sh"
    exit 0
fi

# Run Open WebUI
bash "$script_dir/Open_Webui.sh"

