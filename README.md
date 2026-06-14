# LinuxOfflineScribe 🎤📜

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Platform](https://img.shields.io/badge/Platform-Linux-FCC624?logo=linux&logoColor=black)](https://www.linux.org/)
[![Language](https://img.shields.io/badge/Language-Python-3776AB?logo=python&logoColor=white)](https://www.python.org/)
[![Mode](https://img.shields.io/badge/Mode-100%25%20Offline-success)](https://github.com/Eugene-Kar/LinuxOfflineScribe)
[![Display Server](https://img.shields.io/badge/Display-X11%20%7C%20Wayland-blue)](https://github.com/Eugene-Kar/LinuxOfflineScribe)
[![RAM Usage](https://img.shields.io/badge/RAM-%3C50MB-brightgreen)](https://github.com/Eugene-Kar/LinuxOfflineScribe)
[![Speech Engine](https://img.shields.io/badge/Engine-Vosk-orange)](https://alphacephei.com/vosk/)
[![uv](https://img.shields.io/endpoint?url=https://raw.githubusercontent.com/astral-sh/uv/main/assets/badge/v0.json)](https://github.com/astral-sh/uv)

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

## 📂 Project Structure

This repository contains the following core files:

* **[dictate.py](dictate.py)**: The Python speech recognition engine. It loads the local Vosk model, hooks into your system's default microphone input, and copies/pastes the transcribed text to your active window in real-time. It automatically handles both X11 and Wayland display servers.
* **[toggle_dictation.sh](toggle_dictation.sh)**: A shell script that manages the background process. It launches or stops the dictation daemon and handles system notifications when starting/stopping.
* **[install.sh](install.sh)**: The automated installation script that checks dependencies, installs the Vosk speech model, and sets execution permissions.

---

## 🎯 How to Use It

1. Click inside **any** text area (Browser, Terminal, Text Editor, Discord).
2. Press `Option + H` (or `Alt + H`). You will see a desktop notification saying **"Dictation started"**.
3. Speak normally. Your words will seamlessly paste into the text box in real-time.
4. Press `Option + H` again to stop. A notification will confirm **"Dictation stopped"**.

## ⚖️ License

MIT License. Feel free to modify, hack, and share!

