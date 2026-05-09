# ⚕ Hermes Agent on Android

[![License: Apache 2.0](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](LICENSE)
[![Platform: Android](https://img.shields.io/badge/Platform-Android-green.svg)](https://github.com/leecoin06-commits/hermes-agent-android)
[![Termux](https://img.shields.io/badge/Termux-Required-brightgreen)](https://termux.dev/)

**Run the [Hermes Agent](https://github.com/NousResearch/hermes-agent) — a self-improving AI agent by [Nous Research](https://nousresearch.com) — directly on your Android phone via Termux.**

> Also available in: [العربية](README.ar.md)

---

## 📱 What is this?

This repository provides everything you need to install and run **Hermes Agent** on an Android phone using Termux. It includes a custom installer script, Android-specific patches, and step-by-step guides in both English and Arabic.

Hermes Agent is a self-improving AI agent that:
- Learns from experience and creates its own skills
- Works with any LLM (OpenAI, Anthropic, OpenRouter, NVIDIA NIM, local Ollama, etc.)
- Connects to Telegram, Discord, Slack, WhatsApp, Signal
- Runs scheduled automations (cron)
- Has long-term memory and cross-session recall

Now it runs on your phone. Not tied to a laptop or VPS.

---

## ⚡ Quick Install (One Command)

Make sure you have [Termux](https://f-droid.org/packages/com.termux/) installed from F-Droid, then run:

```bash
curl -fsSL https://raw.githubusercontent.com/leecoin06-commits/hermes-agent-android/main/install-android.sh | bash
```

This single command will:
1. ✅ Install all required system packages
2. ✅ Clone Hermes Agent
3. ✅ Create a Python virtual environment
4. ✅ Apply Android-specific patches
5. ✅ Compile and install all dependencies
6. ✅ Make `hermes` available on your Termux PATH

⚠️ **The installation takes 10–30 minutes** because several packages (pydantic-core, cryptography, uvloop) are compiled from Rust/C source on your phone's ARM processor.

---

## 📋 Requirements

| Requirement | Notes |
|-------------|-------|
| **Termux** | Install from [F-Droid](https://f-droid.org/packages/com.termux/) (NOT Google Play — that version is outdated) |
| **Android 7+** | Should work on Android 7 or newer |
| **~3 GB free storage** | For the cloned repo + venv + compiled packages |
| **Internet connection** | For cloning and package downloads |
| **4 GB+ RAM** | Recommended for smooth compilation |

---

## 🚀 After Installation

### 1. Initial Setup

```bash
hermes setup
```

This interactive wizard will help you configure:
- Your LLM provider and API keys
- Default model
- Tool preferences

### 2. Choose a Model

```bash
hermes model
```

Select from:
- **Nous Portal** — Free access to Hermes models, no API key needed
- **OpenRouter** — 200+ models, pay-as-you-go
- **OpenAI** / **Anthropic** — Your own API keys
- **Local Ollama** — Run models locally on your phone (requires Ollama installed separately)

### 3. Start Chatting (CLI)

```bash
hermes
```

This opens the full-featured terminal UI with:
- Multiline editing
- Slash-command autocomplete
- Streaming tool output
- Conversation history

### 4. Set Up Telegram Gateway

```bash
hermes gateway setup
```

Configure your Telegram bot token (from [@BotFather](https://t.me/BotFather)), then:

```bash
hermes gateway run
```

⚠️ **If you also run OpenClaw or another agent**, use a separate Telegram bot token to avoid conflicts.

---

## 🛠 Manual Installation (Step by Step)

If the one-liner doesn't work for you, follow these steps:

### Step 1: Install Termux & System Packages

```bash
pkg update
pkg install -y git python clang rust make pkg-config libffi openssl nodejs ripgrep ca-certificates curl
pkg install -y python-psutil
```

### Step 2: Clone Hermes Agent

```bash
mkdir -p ~/.hermes
git clone --recurse-submodules https://github.com/NousResearch/hermes-agent.git ~/.hermes/hermes-agent
cd ~/.hermes/hermes-agent
```

### Step 3: Create Virtual Environment

```bash
python -m venv venv
source venv/bin/activate
pip install --upgrade pip setuptools wheel
pip install maturin
```

### Step 4: Link System psutil

```bash
VENV_SITE=$(python -c "import site; print(site.getsitepackages()[0])")
echo "/data/data/com.termux/files/usr/lib/python3.13/site-packages" > "$VENV_SITE/system-site.pth"
```

### Step 5: Patch pyproject.toml

```bash
sed -i 's/"psutil>=5.9.0,<8",/# "psutil>=5.9.0,<8", # Termux provides python-psutil/' pyproject.toml
```

### Step 6: Install Hermes

```bash
export ANDROID_API_LEVEL="$(getprop ro.build.version.sdk)"
pip install -e '.[termux-all]' -c constraints-termux.txt
```

### Step 7: Make `hermes` Available

```bash
ln -sf ~/.hermes/hermes-agent/venv/bin/hermes $PREFIX/bin/hermes
```

### Step 8: Verify

```bash
hermes version
hermes doctor
```

---

## 📁 Repository Structure

```
hermes-agent-android/
├── README.md                  ← English guide (you are here)
├── README.ar.md               ← Arabic guide (الدليل العربي)
├── install-android.sh         ← One-command installer
├── patches/
│   ├── README.md              ← Patch documentation
│   └── psutil-android.patch   ← psutil dependency patch
├── docs/
│   ├── troubleshooting.md     ← Common issues and fixes
│   └── telegram-setup.md      ← Telegram bot configuration guide
└── assets/
    └── banner.png             ← Repository banner
```

---

## 🐛 Known Issues & Workarounds

### ffmpeg Linking Error

```
CANNOT LINK EXECUTABLE "ffmpeg": cannot locate symbol "x265_api_get_215"
```

**Impact:** TTS/voice message conversion may not work. The core agent, CLI, and Telegram messaging all work fine.

**Fix (if needed):**
```bash
pkg upgrade
# If still broken, remove and reinstall:
dpkg --remove --force-depends ffmpeg
pkg install ffmpeg
```

### Compilation Time

The first install takes 10–30 minutes because `pydantic-core` (Rust), `cryptography` (C/Rust), `uvloop` (Cython), and other compiled packages are built from source on your phone's ARM CPU.

Subsequent runs reuse cached wheels and are much faster.

### Termux Background Processes

Android may suspend Termux background processes. For persistent gateway operation:

- Use Termux's wake lock: `termux-wake-lock`
- Or keep Termux in split-screen / picture-in-picture mode
- Or use Termux:Boot to auto-start on phone reboot

### Browser Tools

The browser automation tool (Playwright-based) is skipped in the Android installer. Browser tooling on Android is experimental.

### Voice Transcription

Local `faster-whisper` transcription is unavailable (ctranslate2 doesn't publish Android wheels). Use cloud transcription instead:
- Groq Whisper (set `GROQ_API_KEY`)
- OpenAI Whisper (set `VOICE_TOOLS_OPENAI_KEY`)

---

## 🔄 Coexisting with OpenClaw

You can run both Hermes Agent and **OpenClaw** on the same phone. The key is using different Telegram bot tokens:

| Agent | Bot | How |
|-------|-----|-----|
| **Hermes Agent** | Bot #1 | `hermes gateway setup` → use bot token from @BotFather |
| **OpenClaw** | Bot #2 | Configure in OpenClaw config → use a different bot token |

With separate tokens, both agents run simultaneously without conflicts.

---

## 📚 Additional Resources

- [Hermes Agent Official Docs](https://hermes-agent.nousresearch.com/docs/)
- [Hermes Agent GitHub](https://github.com/NousResearch/hermes-agent)
- [Nous Research](https://nousresearch.com)
- [Termux Official Site](https://termux.dev/)
- [F-Droid Termux](https://f-droid.org/packages/com.termux/)

---

## 🤝 Contributing

Found an issue on Android? Have a fix for a device-specific problem? Contributions welcome!

1. Fork the repo
2. Create a feature branch
3. Submit a PR with a clear description

---

## 📝 License

This repository is licensed under the Apache 2.0 License. Hermes Agent itself is also Apache 2.0 (see [license](https://github.com/NousResearch/hermes-agent/blob/main/LICENSE)).

---

**Made with ☕ by the Android agent community** — because AI agents shouldn't need a laptop.
