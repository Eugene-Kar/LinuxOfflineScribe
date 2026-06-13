#!/bin/bash
set -e

echo "🎤 Setting up LinuxOfflineScribe..."

# 1. Detect OS and package manager (Debian/Ubuntu-based assumed for apt)
if command -v apt-get &> /dev/null; then
    echo "Installing system dependencies..."
    # Check display server
    IS_WAYLAND=false
    if [ "$XDG_SESSION_TYPE" = "wayland" ] || [ -n "$WAYLAND_DISPLAY" ]; then
        IS_WAYLAND=true
    fi
    
    if [ "$IS_WAYLAND" = true ]; then
        echo "Wayland session detected. Installing wtype, wl-clipboard, and libportaudio2..."
        sudo apt-get update && sudo apt-get install -y libportaudio2 wtype wl-clipboard unzip wget
    else
        echo "X11 session detected. Installing xdotool, xclip, and libportaudio2..."
        sudo apt-get update && sudo apt-get install -y libportaudio2 xdotool xclip unzip wget
    fi
else
    echo "⚠️ Non-Debian/Ubuntu system. Please ensure libportaudio2, zip/unzip, and display tools (xclip/xdotool or wl-clipboard/wtype) are installed manually."
fi

# 2. Check if uv is installed
if ! command -v uv &> /dev/null; then
    echo "Installing uv (Python manager)..."
    curl -LsSf https://astral.sh/uv/install.sh | sh
    # Source the environment so uv is immediately available in this subshell
    source "$HOME/.local/bin/env" || true
fi

# 3. Setup model
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"
cd "$SCRIPT_DIR"

if [ ! -d "model" ]; then
    echo "Downloading and unzipping lightweight English Vosk model..."
    wget https://alphacephei.com/vosk/models/vosk-model-small-en-us-0.15.zip -O model.zip
    unzip model.zip
    mv vosk-model-small-en-us-0.15 model
    rm model.zip
    echo "Vosk model successfully installed as 'model/'."
else
    echo "Vosk model already exists in 'model/'."
fi

# 4. Make scripts executable
chmod +x dictate.py toggle_dictation.sh

echo "🎉 LinuxOfflineScribe setup completed successfully!"
echo "Next step: Configure your system keyboard shortcut to point to:"
echo "   $SCRIPT_DIR/toggle_dictation.sh"
