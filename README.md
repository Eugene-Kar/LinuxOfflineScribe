# LinuxOfflineScribe 🎤📜

An ultra-lightweight, 100% offline, global voice dictation system for Linux. Inspired by Windows Dictation (`Win + H`), but engineered to run flawlessly on resource-constrained hardware and completely immune to custom keyboard layout bugs (like Dvorak).

Unlike modern AI speech-to-text engines that require heavy transformer models or modern AVX2 CPU instructions, **LinuxOfflineScribe** uses a highly-optimized, low-overhead Kaldi engine. It streams audio directly from your hardware mic, translates it locally in real-time, and injects it into your active window via the system clipboard.

## ✨ Features

- **Zero Cloud, 100% Private:** Your voice data never leaves your machine. No internet required.
- **Ultra-low Footprint:** Uses less than 50MB of RAM—perfect for older dual-core Intel/AMD CPUs.
- **Layout Agnostic:** Uses an intelligent clipboard-paste mechanism. Works natively on **Dvorak**, Colemak, Azerty, or Qwerty without scrambling text.
- **Global Hotkey:** Toggle dictation on/off instantly using a simple keyboard shortcut (`Option + H` / `Alt + H`).
- **Modern Python Management:** Powered by `uv` for lightning-fast, zero-config dependency isolated runtime.

---

## 🖥️ System Requirements

Because **LinuxOfflineScribe** bypasses heavy neural network transformers in favor of a highly optimized Kaldi engine, its hardware requirements are incredibly low:

* **Operating System:** Any Linux distribution running **X11** or **Wayland** (Ubuntu, Debian, Fedora, Arch, Mint, etc.).
* **Processor:** Any 64-bit Intel or AMD CPU (Even legacy dual-core processors work without issue; **no AVX2 instructions required**).
* **Memory:** Minimum **256 MB** of free RAM (The lightweight language model takes up less than 50 MB in memory).
* **Disk Space:** ~100 MB total (for the scripts and the compressed language model).
* **Audio:** Any internal or external microphone recognized by ALSA/PulseAudio/PipeWire.

---

## 🛠️ Architecture


```

[ Microphone ] ──(Audio Stream)──> [ LinuxOfflineScribe Engine ]
│
(Local Translation)
│
▼
[ Active Window ] <──(Shift+Insert / Ctrl+V)── [ System Clipboard (xclip / wl-copy) ]

```

---

## 🚀 Installation & Setup

### Option A: Automated Installer (Recommended)
You can clone the repository and run the setup script which will automatically detect your display server (X11 or Wayland), install system packages, verify `uv` installation, and download/extract the lightweight speech model:

```bash
git clone https://github.com/Eugene-Kar/LinuxOfflineScribe.git
cd LinuxOfflineScribe
./install.sh
```

### Option B: Manual Installation
<details>
<summary>Click to view manual installation steps</summary>

#### 1. Install System Dependencies
Your system needs a few core command-line tools to handle audio streaming, clipboard operations, and window interactions. Install them based on your display server (X11 or Wayland):

**For X11 Users (e.g., Mint, classic Ubuntu/Debian):**
```bash
sudo apt update
sudo apt install libportaudio2 xdotool xclip
```

**For Wayland Users (e.g., modern Ubuntu, Fedora, Debian):**
```bash
sudo apt update
sudo apt install libportaudio2 wtype wl-clipboard
```

Make sure you have `uv` installed for managing Python. If you don't have it yet, grab it via:
```bash
curl -LsSf https://astral.sh/uv/install.sh | sh
```

#### 2. Download the Language Model
Download and extract the lightweight English Vosk model (approx. 40MB) directly inside the repository directory:

```bash
wget https://alphacephei.com/vosk/models/vosk-model-small-en-us-0.15.zip
unzip vosk-model-small-en-us-0.15.zip
mv vosk-model-small-en-us-0.15 model
rm vosk-model-small-en-us-0.15.zip
```

#### 3. Make Scripts Executable
Ensure the scripts have execution permissions:

```bash
chmod +x dictate.py toggle_dictation.sh
```
</details>

---

## ⌨️ Global Hotkey Configuration

To make this feel like native Windows Dictation, bind the toggle script to a system-wide hotkey (e.g., `Option + H` or `Alt + H`).

1. Open your Desktop Environment's settings (XFCE, GNOME, KDE, MATE, etc.) and navigate to **Keyboard -> Shortcuts -> Custom Shortcuts**.
2. Add a new custom shortcut:
* **Name:** LinuxOfflineScribe Toggle
* **Command:** `/absolute/path/to/cloned/repo/toggle_dictation.sh`

3. Bind it to your preferred keys (e.g., `Alt + H`).

---

## 🛠️ Code Reference (Optional)

The scripts are already included in the repository, but here is a reference of how they work under the hood.

### Dictation Engine (`dictate.py`)
This script uses PEP 723 inline metadata so `uv` automatically spins up an isolated virtual environment with the exact required libraries upon execution. It handles Vosk model initialization, mic input callbacks, session-agnostic clipboard copy, and system-agnostic paste emulation.

```python
#!/usr/bin/env -S uv run
# /// script
# dependencies = [
#     "vosk",
#     "sounddevice",
# ]
# ///

import os
import sys
import json
import queue
import sounddevice as sd
from vosk import Model, KaldiRecognizer
import subprocess

# 1. Load the model
model_path = "model"
if not os.path.exists(model_path):
    print(f"Error: Model directory '{model_path}' not found.", file=sys.stderr)
    print("Please download a Vosk model (e.g. from https://alphacephei.com/vosk/models),", file=sys.stderr)
    print("unpack it, and rename or symlink it to 'model' in the project directory.", file=sys.stderr)
    sys.exit(1)

model = Model(model_path)
q = queue.Queue()

# 2. Query hardware settings
device_info = sd.query_devices(kind='input')
device_sample_rate = int(device_info['default_samplerate'])

# 3. Initialize recognizer
rec = KaldiRecognizer(model, device_sample_rate)

print(f"🎤 Listening using hardware sample rate: {device_sample_rate}Hz...")

def copy_to_clipboard(text):
    is_wayland = os.environ.get("WAYLAND_DISPLAY") or os.environ.get("XDG_SESSION_TYPE") == "wayland"
    
    if is_wayland:
        try:
            subprocess.run(["wl-copy"], input=text.encode('utf-8'), check=True)
            return True
        except (subprocess.SubprocessError, FileNotFoundError):
            pass
            
    try:
        subprocess.run(["xclip", "-selection", "clipboard"], input=text.encode('utf-8'), check=True)
        return True
    except (subprocess.SubprocessError, FileNotFoundError):
        try:
            subprocess.run(["xsel", "-b"], input=text.encode('utf-8'), check=True)
            return True
        except (subprocess.SubprocessError, FileNotFoundError):
            pass
            
    if not is_wayland:
        try:
            subprocess.run(["wl-copy"], input=text.encode('utf-8'), check=True)
            return True
        except (subprocess.SubprocessError, FileNotFoundError):
            pass
            
    print("Error: Could not copy to clipboard. Install wl-clipboard, xclip, or xsel.", file=sys.stderr)
    return False

def simulate_paste():
    # Try using xdotool (for X11)
    try:
        subprocess.run(["xdotool", "key", "--clearmodifiers", "Shift+Insert"], check=True)
        return True
    except (subprocess.SubprocessError, FileNotFoundError):
        pass
        
    # Try using wtype (for Wayland)
    try:
        subprocess.run(["wtype", "-M", "shift", "Insert"], check=True)
        return True
    except (subprocess.SubprocessError, FileNotFoundError):
        try:
            subprocess.run(["wtype", "-M", "ctrl", "v"], check=True)
            return True
        except (subprocess.SubprocessError, FileNotFoundError):
            pass
            
    # Try using ydotool (for Wayland fallback)
    try:
        subprocess.run(["ydotool", "key", "42:1", "110:1", "110:0", "42:0"], check=True)
        return True
    except (subprocess.SubprocessError, FileNotFoundError):
        pass
        
    print("Warning: Could not auto-paste. Please press paste manually (Shift+Insert or Ctrl+V).", file=sys.stderr)
    return False

def callback(indata, frames, time, status):
    if status:
        print(status, file=sys.stderr)
    q.put(bytes(indata))

# 4. Open the audio stream
with sd.RawInputStream(samplerate=device_sample_rate, blocksize=4000, dtype='int16',
                        channels=1, callback=callback):
    while True:
        data = q.get()
        if rec.AcceptWaveform(data):
            result = json.loads(rec.Result())
            text = result.get("text", "")
            
            if text.strip():
                formatted_text = text + " "
                if copy_to_clipboard(formatted_text):
                    simulate_paste()
```

### Daemon Toggle Script (`toggle_dictation.sh`)
This script handles the background toggle logic (running it starts dictation, running it again stops it and cleans up the PID/process group). It automatically locates paths and your local `uv` executable dynamically.

```bash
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
```

---

## 🎯 How to Use It

1. Click inside **any** text area (Browser, Terminal, Text Editor, Discord).
2. Press `Option + H` (or `Alt + H`). You will see a desktop notification saying **"Dictation started"**.
3. Speak normally. Your words will seamlessly paste into the text box in real-time.
4. Press `Option + H` again to stop. A notification will confirm **"Dictation stopped"**.

## ⚖️ License

MIT License. Feel free to modify, hack, and share!

