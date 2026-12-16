#!/bin/bash

# Color output disabled for compatibility # No Color

# Check if ollama is installed
if ! command -v ollama &> /dev/null; then
    echo "Error: ollama command not found. Please ensure that ollama is installed."
    exit 1
fi

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
venv_dir="$script_dir/python_venv"

# Check if running with appropriate permissions for Ollama
echo "Starting Ollama server..."

# Start Ollama in the background
ollama serve &
OLLAMA_PID=$!
echo "Ollama Server is running (PID: $OLLAMA_PID)"
echo "=== WARNING: Closing this terminal will stop Ollama ==="

# Give Ollama time to start
sleep 3

# Create virtual environment if it doesn't exist
if [ ! -d "$venv_dir" ]; then
    echo "Creating virtual environment..."
    python3 -m venv "$venv_dir"
fi

# Activate virtual environment and run Open WebUI
echo "Opening localhost:8080 in your default web browser..."
source "$venv_dir/bin/activate"

# Try to open the web browser
if command -v xdg-open &> /dev/null; then
    xdg-open "http://localhost:8080" &
elif command -v open &> /dev/null; then
    open "http://localhost:8080" &
elif command -v firefox &> /dev/null; then
    firefox "http://localhost:8080" &
else
    echo "Could not automatically open browser. Please visit http://localhost:8080 manually"
fi

# Run Open WebUI
echo "Running Open WebUI on localhost:8080"
open-webui serve

# Cleanup on exit
trap "kill $OLLAMA_PID 2>/dev/null; deactivate 2>/dev/null" EXIT

