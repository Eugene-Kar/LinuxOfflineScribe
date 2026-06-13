#!/bin/bash

# Determine directory of this script to keep paths relative and portable
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"
PIDFILE="/tmp/vosk_dictate.pid"
SCRIPT_PATH="$SCRIPT_DIR/dictate.py"

# Try to find uv in PATH or fallback to standard location in home directory
if command -v uv &> /dev/null; then
    UV_PATH="uv"
elif [ -f "$HOME/.local/bin/uv" ]; then
    UV_PATH="$HOME/.local/bin/uv"
else
    UV_PATH="uv" # fallback
fi

if [ -f "$PIDFILE" ]; then
    PID=$(cat "$PIDFILE")
    # Kill the process and any child processes (like the python script spawned by uv)
    pkill -P "$PID" 2>/dev/null
    kill "$PID" 2>/dev/null
    rm -f "$PIDFILE"
    
    # Check if notify-send is available before calling it
    if command -v notify-send &> /dev/null; then
        notify-send "Dictation" "Offline scribe stopped." -i audio-input-microphone
    fi
else
    cd "$SCRIPT_DIR" || exit 1
    
    # Launch dictation in the background
    $UV_PATH run "$SCRIPT_PATH" > /dev/null 2>&1 &
    echo $! > "$PIDFILE"
    
    if command -v notify-send &> /dev/null; then
        notify-send "Dictation" "Offline scribe started. Speak now..." -i audio-input-microphone
    fi
fi

