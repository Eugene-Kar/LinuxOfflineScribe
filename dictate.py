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
