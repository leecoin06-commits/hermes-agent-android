# Android Compatibility Patches for Hermes Agent

This directory contains patches needed to run Hermes Agent on Android / Termux.

## Why patches are needed

Hermes Agent is designed primarily for Linux/macOS desktops and servers. On Android:

1. **psutil** — The Python `psutil` package rejects Android platforms in its build system. Termux provides `python-psutil` as a native package. We patch `pyproject.toml` to skip the PyPI psutil dependency and use the Termux system package instead (linked into the venv via a `.pth` file).

2. **ffmpeg** — Optional TTS/voice dependency. May have symbol linking issues with libx265 on some Android versions. Non-critical (core agent works without it).

3. **System libsodium** — Termux provides `libsodium`, avoiding the need to compile it from source during PyNaCl installation (significant time save).

## Files

| File | Purpose |
|------|---------|
| `psutil-android.patch` | Comments out psutil from pyproject.toml dependencies |

## How to apply

The `install-android.sh` script handles everything automatically. For manual installation:

```bash
# 1. Install Termux psutil
pkg install python-psutil

# 2. Apply patch to pyproject.toml
cp pyproject.toml pyproject.toml.bak
sed -i 's/"psutil>=5.9.0,<8",/# "psutil>=5.9.0,<8", # Termux provides python-psutil/' pyproject.toml

# 3. Link system psutil into venv
echo "/data/data/com.termux/files/usr/lib/python3.13/site-packages" > venv/lib/python3.13/site-packages/system-site.pth
```
